import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/l10n/app_localizations.dart';
import 'package:lifereel/src/services/app_settings.dart';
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
    this.package,
  });

  /// `monthly` | `yearly`
  final String id;
  final String title;
  final String priceString;
  final String badge;
  final String trialHint;
  final Package? package;
}

class PlusController extends StateNotifier<bool> {
  PlusController() : super(false) {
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
      await Purchases.configure(
        PurchasesConfiguration(revenueCatApiKey),
      );
      Purchases.addCustomerInfoUpdateListener(_onCustomerInfo);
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
        .map(
          (p) => PlusPlan(
            id: p.id,
            title: p.id == 'yearly' ? l10n.yearly : l10n.monthly,
            priceString: p.priceString,
            badge: p.id == 'yearly' ? l10n.bestValue : '',
            trialHint: _trialHint(l10n, p.id, p.priceString),
            package: p.package,
          ),
        )
        .toList();
    _publish();
  }

  static String _trialHint(AppLocalizations l10n, String id, String price) {
    final hasPrice = price.isNotEmpty && price != '—';
    if (id == 'yearly') {
      return hasPrice
          ? l10n.plusTrialYearlyWithPrice(price)
          : l10n.plusTrialYearly;
    }
    return hasPrice
        ? l10n.plusTrialMonthlyWithPrice(price)
        : l10n.plusTrialMonthly;
  }

  static List<PlusPlan> _placeholderPlans(Locale locale) {
    final l10n = lookupAppLocalizations(locale);
    return [
      PlusPlan(
        id: 'yearly',
        title: l10n.yearly,
        priceString: '—',
        badge: l10n.bestValue,
        trialHint: l10n.plusTrialYearly,
      ),
      PlusPlan(
        id: 'monthly',
        title: l10n.monthly,
        priceString: '—',
        badge: '',
        trialHint: l10n.plusTrialMonthly,
      ),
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
      final built = <PlusPlan>[];
      for (final pkg in current.availablePackages) {
        final product = pkg.storeProduct;
        final id = product.identifier;
        final isYearly = pkg.packageType == PackageType.annual ||
            id.contains('year') ||
            id == plusYearlyProductId;
        final isMonthly = pkg.packageType == PackageType.monthly ||
            id.contains('month') ||
            id == plusMonthlyProductId;
        if (!isYearly && !isMonthly) continue;
        final planId = isYearly ? 'yearly' : 'monthly';
        built.add(
          PlusPlan(
            id: planId,
            title: isYearly ? l10n.yearly : l10n.monthly,
            priceString: product.priceString,
            badge: isYearly ? l10n.bestValue : '',
            trialHint: _trialHint(l10n, planId, product.priceString),
            package: pkg,
          ),
        );
      }
      built.sort((a, b) => a.id == 'yearly' ? -1 : 1);
      plans = built.isEmpty ? _placeholderPlans(_locale) : built;
    } catch (_) {
      offeringsError = l10n.errorPackagesLoadFailed;
      plans = _placeholderPlans(_locale);
    }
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
      final info = await Purchases.purchasePackage(package);
      await _applyInfo(info);
      _publish();
      if (!_entitled) return l10n.errorPurchaseFailed;
      return null;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return null;
      }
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
    try {
      final prefs = await SharedPreferences.getInstance();
      // Mirror only — never trusted alone on cold start.
      await prefs.setBool(_plusMirrorKey, _entitled);
    } catch (_) {}
  }

  void _publish() {
    state = _entitled || (kDebugMode && !_debugLocked);
  }

  @override
  void dispose() {
    if (revenueCatKeyConfigured) {
      Purchases.removeCustomerInfoUpdateListener(_onCustomerInfo);
    }
    super.dispose();
  }
}
