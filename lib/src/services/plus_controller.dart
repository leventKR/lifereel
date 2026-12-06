import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:lifereel/src/services/analytics.dart';
import 'package:lifereel/src/services/app_settings.dart';
import 'package:lifereel/src/services/paywall_placement.dart';
import 'package:lifereel/src/services/qa_plus.dart';
import 'package:lifereel/src/services/qa_prices.dart';
import 'package:lifereel/src/services/revenue_cat_config.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _plusMirrorKey = 'lifereel_plus_mirror';
const _plusDevOverrideKey = 'lifereel_plus_dev_override';

class PlusPlan {
  const PlusPlan({
    required this.id,
    required this.title,
    required this.priceString,
    required this.badge,
    required this.trialHint,
    this.trialDays = 0,
    this.package,
  });

  /// `yearly` | `monthly` | `lifetime`
  final String id;
  final String title;
  final String priceString;
  final String badge;
  final String trialHint;

  /// Free-trial length offered by the store for this plan; 0 when none.
  final int trialDays;
  final Package? package;
}

/// Launch plan: 7-day trial on yearly only. Real values come from the store;
/// this is what placeholder plans show when the store is unavailable.
const _placeholderYearlyTrialDays = 7;

const _planOrder = {'yearly': 0, 'monthly': 1, 'lifetime': 2};

class PlusController extends StateNotifier<bool> {
  // QA_PLUS builds start entitled: the provider is lazy, so it is often first
  // created by the onboarding paywall check and must not read "free" there.
  PlusController() : super(qaPlusEnabled) {
    Future<void>.microtask(_init);
  }

  bool _entitled = false;
  bool _debugLocked = true;
  Locale _locale = const Locale('en');
  List<PlusPlan> plans = _placeholderPlans(const Locale('en'));
  String? offeringsError;

  bool get debugLocked => _debugLocked;

  AppLocalizations get _l10n => lookupAppLocalizations(_locale);

  Future<void> _init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _locale = prefs.getString(localeKey) == 'tr'
          ? const Locale('tr')
          : const Locale('en');
      if (kDebugMode) {
        try {
          _debugLocked = prefs.getBool(_plusDevOverrideKey) ?? true;
        } catch (_) {}
      }
      _publish();
      if (!revenueCatKeyConfigured) {
        offeringsError = _l10n.errorStoreNotLinked;
        plans = _placeholderPlans(_locale);
        _publish();
        return;
      }
      await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.info);
      await Purchases.configure(PurchasesConfiguration(revenueCatApiKey));
      Purchases.addCustomerInfoUpdateListener(_onCustomerInfo);
      unawaited(_linkFirebase());
      final info = await Purchases.getCustomerInfo();
      await _applyInfo(info);
      await refreshOfferings();
      _publish();
    } catch (_) {
      offeringsError = _l10n.errorStoreUnavailable;
      plans = _placeholderPlans(_locale);
      _publish();
    }
  }

  void applyLocale(Locale locale) {
    final next = locale.languageCode == 'tr'
        ? const Locale('tr')
        : const Locale('en');
    if (_locale == next) return;
    _locale = next;
    final l10n = _l10n;
    if (offeringsError != null) {
      // Re-localize known store errors when language changes.
      offeringsError = l10n.errorStoreNotLinked;
    }
    plans = plans
        .map((p) => _plan(l10n, p.id, p.priceString, p.trialDays, p.package))
        .toList();
    _publish();
  }

  static PlusPlan _plan(
    AppLocalizations l10n,
    String id,
    String price,
    int trialDays, [
    Package? package,
  ]) {
    return PlusPlan(
      id: id,
      title: switch (id) {
        'yearly' => l10n.yearly,
        'lifetime' => l10n.plusPlanLifetime,
        _ => l10n.monthly,
      },
      priceString: price,
      badge: switch (id) {
        'yearly' => l10n.bestValue,
        'lifetime' => l10n.plusFoundingBadge,
        _ => '',
      },
      trialHint: _trialHint(l10n, id, price, trialDays),
      trialDays: trialDays,
      package: package,
    );
  }

  static String _trialHint(
    AppLocalizations l10n,
    String id,
    String price,
    int trialDays,
  ) {
    final hasPrice = price.isNotEmpty && price != '—';
    switch (id) {
      case 'lifetime':
        return l10n.plusLifetimeHint;
      case 'yearly':
        if (trialDays > 0) {
          return hasPrice
              ? l10n.plusTrialDaysThenYearly(trialDays, price)
              : l10n.plusTrialDaysYearlyNoPrice(trialDays);
        }
        return hasPrice ? l10n.plusYearlyNoTrial(price) : l10n.yearly;
      default:
        if (trialDays > 0 && hasPrice) {
          return l10n.plusTrialDaysThenMonthly(trialDays, price);
        }
        return hasPrice
            ? l10n.plusMonthlyNoTrial(price)
            : l10n.plusMonthlyNoPrice;
    }
  }

  /// Free-trial length in days from the store product (Play: free phase of
  /// the default offer; App Store: a zero-priced introductory offer).
  static int _trialDaysOf(StoreProduct product) {
    int toDays(PeriodUnit unit, int value) => switch (unit) {
      PeriodUnit.day => value,
      PeriodUnit.week => value * 7,
      PeriodUnit.month => value * 30,
      PeriodUnit.year => value * 365,
      PeriodUnit.unknown => 0,
    };
    final free = product.defaultOption?.freePhase?.billingPeriod;
    if (free != null) return toDays(free.unit, free.value);
    final intro = product.introductoryPrice;
    if (intro != null && intro.price == 0) {
      return toDays(intro.periodUnit, intro.periodNumberOfUnits);
    }
    return 0;
  }

  static List<PlusPlan> _placeholderPlans(Locale locale) {
    final l10n = lookupAppLocalizations(locale);
    return [
      // QA builds show reference prices; release builds show "—" until the
      // store answers.
      _plan(
        l10n,
        'yearly',
        qaPriceFor('yearly') ?? '—',
        _placeholderYearlyTrialDays,
      ),
      _plan(l10n, 'monthly', qaPriceFor('monthly') ?? '—', 0),
      _plan(l10n, 'lifetime', qaPriceFor('lifetime') ?? '—', 0),
    ];
  }

  Future<void> refreshOfferings() async {
    if (!revenueCatKeyConfigured) return;
    final l10n = _l10n;
    try {
      final offerings = await Purchases.getOfferings();
      final current = offerings.current;
      if (current == null || current.availablePackages.isEmpty) {
        offeringsError = l10n.errorStoreNotLinked;
        plans = _placeholderPlans(_locale);
        return;
      }
      offeringsError = null;
      await _syncPaywallPlacement(current);
      final built = <PlusPlan>[];
      for (final pkg in current.availablePackages) {
        final product = pkg.storeProduct;
        final id = product.identifier;
        final String planId;
        if (pkg.packageType == PackageType.lifetime ||
            id.startsWith(plusLifetimeProductId)) {
          planId = 'lifetime';
        } else if (pkg.packageType == PackageType.annual ||
            id.contains('year') ||
            id.startsWith(plusYearlyProductId)) {
          planId = 'yearly';
        } else if (pkg.packageType == PackageType.monthly ||
            id.contains('month') ||
            id.startsWith(plusMonthlyProductId)) {
          planId = 'monthly';
        } else {
          continue;
        }
        if (built.any((p) => p.id == planId)) continue;
        built.add(
          _plan(
            l10n,
            planId,
            product.priceString,
            planId == 'lifetime' ? 0 : _trialDaysOf(product),
            pkg,
          ),
        );
      }
      built.sort((a, b) => _planOrder[a.id]!.compareTo(_planOrder[b.id]!));
      plans = built.isEmpty ? _placeholderPlans(_locale) : built;
    } catch (_) {
      offeringsError = l10n.errorPackagesLoadFailed;
      plans = _placeholderPlans(_locale);
    }
  }

  /// Paywall A/B: the RevenueCat offering may pin the placement remotely;
  /// the resolved arm is stored as a subscriber attribute so conversion can be
  /// split by arm in RevenueCat.
  Future<void> _syncPaywallPlacement(Offering current) async {
    try {
      await cacheRemotePaywallPlacement(
        current.getMetadataString(paywallPlacementMetadataKey, ''),
      );
      final placement = await resolvePaywallPlacement();
      await Purchases.setAttributes({
        paywallPlacementMetadataKey: paywallPlacementId(placement),
      });
    } catch (_) {}
  }

  /// RevenueCat → Firebase integration: lets RevenueCat send trial, renewal
  /// and cancellation events to Analytics under the same app instance.
  Future<void> _linkFirebase() async {
    try {
      final id = await Analytics.appInstanceId();
      if (id != null) await Purchases.setFirebaseAppInstanceId(id);
    } catch (_) {}
  }

  Future<void> setDebugLocked(bool locked) async {
    if (!kDebugMode) return;
    _debugLocked = locked;
    _publish();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_plusDevOverrideKey, locked);
    } catch (_) {}
  }

  PlusPlan? planById(String planId) {
    for (final plan in plans) {
      if (plan.id == planId) return plan;
    }
    return null;
  }

  Future<String?> buy(String planId) async {
    final l10n = _l10n;
    final package = planById(planId)?.package;
    if (package == null || !revenueCatKeyConfigured) {
      return l10n.errorStoreNotLinked;
    }
    try {
      Analytics.log('purchase_start', {'plan': planId});
      final info = await Purchases.purchasePackage(package);
      await _applyInfo(info);
      _publish();
      if (!_entitled) return l10n.errorPurchaseFailed;
      Analytics.log('purchase_success', {'plan': planId});
      return null;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        Analytics.log('purchase_cancel', {'plan': planId});
        return null;
      }
      Analytics.log('purchase_error', {'plan': planId, 'code': code.name});
      return l10n.errorPurchaseFailed;
    } catch (_) {
      return l10n.errorPurchaseFailed;
    }
  }

  Future<String?> restore() async {
    final l10n = _l10n;
    if (!revenueCatKeyConfigured) {
      return l10n.errorStoreNotLinked;
    }
    try {
      final info = await Purchases.restorePurchases();
      await _applyInfo(info);
      _publish();
      if (_entitled) return null;
      return l10n.errorRestoreNotFound;
    } catch (_) {
      return l10n.errorRestoreFailed;
    }
  }

  void _onCustomerInfo(CustomerInfo info) {
    _applyInfo(info).then((_) => _publish());
  }

  Future<void> _applyInfo(CustomerInfo info) async {
    final active = info.entitlements.all[plusEntitlementId];
    _entitled = active?.isActive ?? false;
    Analytics.setUserProperty('plus', _entitled ? '1' : '0');
    try {
      final prefs = await SharedPreferences.getInstance();
      // Mirror only — never trusted alone on cold start.
      await prefs.setBool(_plusMirrorKey, _entitled);
    } catch (_) {}
  }

  void _publish() {
    state = _entitled || qaPlusEnabled || (kDebugMode && !_debugLocked);
  }

  @override
  void dispose() {
    if (revenueCatKeyConfigured) {
      Purchases.removeCustomerInfoUpdateListener(_onCustomerInfo);
    }
    super.dispose();
  }
}
