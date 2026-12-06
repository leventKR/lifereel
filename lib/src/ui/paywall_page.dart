import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/legal_links.dart';
import 'package:lifereel/src/services/plus_controller.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/film_grain.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';

class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.reason, this.fromOnboarding = false});

  final String? reason;
  final bool fromOnboarding;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  )..forward();

  String _planId = 'yearly';
  String? _message;
  bool _busy = false;

  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _enter.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      await ref.read(plusProvider.notifier).refreshOfferings();
      if (!mounted) return;
      final plans = ref.read(plusProvider.notifier).plans;
      if (plans.isNotEmpty) {
        setState(() => _planId = plans.first.id);
      } else {
        setState(() {});
      }
    });
  }

  Future<void> _buy() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final error = await ref.read(plusProvider.notifier).buy(_planId);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = error;
    });
    if (error == null && ref.read(plusProvider)) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _restore() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final error = await ref.read(plusProvider.notifier).restore();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _message = error;
    });
    if (error == null && ref.read(plusProvider)) {
      Navigator.of(context).pop(true);
    }
  }

  void _dismiss() => Navigator.of(context).pop(false);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fade = CurvedAnimation(parent: _enter, curve: Curves.easeOut);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(fade);
    // The entitlement can arrive after the paywall opened (store still
    // loading on a reinstall). A subscriber must never be left on this
    // screen: close it as soon as Plus turns on. Buy/restore pop themselves.
    ref.listen<bool>(plusProvider, (was, isPlus) {
      if (isPlus && !(was ?? false) && !_busy && mounted) {
        Navigator.of(context).pop(true);
      }
    });
    ref.watch(plusProvider);
    final notifier = ref.watch(plusProvider.notifier);
    final plans = notifier.plans;
    final selected =
        notifier.planById(_planId) ?? (plans.isEmpty ? null : plans.first);
    final ctaPrice = selected?.priceString;
    final hasPrice = ctaPrice != null && ctaPrice != '—';
    final trialDays = selected?.trialDays ?? 0;
    final ctaLabel = trialDays > 0
        ? l10n.paywallCtaStartTrial(trialDays)
        : (hasPrice
              ? l10n.paywallRegularCtaWithPrice(ctaPrice)
              : l10n.paywallRegularCtaNoPrice);
    final isLifetime = selected?.id == 'lifetime';
    // Short phones (e.g. 360x640 dp) and large font scales must show the
    // plans without scrolling: tighten type and spacing, drop the hero line
    // and put the plans before the benefit list. Height is measured in
    // "text lines", so 1.3x-1.6x font on a normal phone counts as short.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final compact = MediaQuery.sizeOf(context).height / textScale < 720;
    final trustMain = isLifetime
        ? l10n.paywallTrustLifetime
        : trialDays > 0
        ? l10n.paywallTrustTrial(trialDays)
        : l10n.paywallTrustRenews;
    final manageLine = isLifetime
        ? null
        : Platform.isIOS
        ? l10n.paywallManageAppStore
        : l10n.paywallManageGooglePlay;
    // On short screens the "manage in Google Play" sentence moves from the
    // fixed footer into the scroll area: at 1.3x it took two footer lines
    // and pushed the Lifetime plan under the bottom fade.
    final trustLine = [
      trustMain,
      if (!compact && manageLine != null) manageLine,
    ].join(' ');
    final planTiles = [
      for (final plan in plans)
        _PlanTile(
          plan: plan,
          selected: plan.id == (selected?.id ?? _planId),
          compact: compact,
          onTap: _busy ? null : () => setState(() => _planId = plan.id),
        ),
    ];
    final benefits = [
      _PlusPoint(text: l10n.paywallBenefitWatermarkFree, compact: compact),
      _PlusPoint(text: l10n.paywallBenefitMusic, compact: compact),
      _PlusPoint(text: l10n.paywallBenefitYearly, compact: compact),
      _PlusPoint(text: l10n.paywallBenefitChannels, compact: compact),
    ];

    // The paywall background is always dark, in both themes.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: lifeReelOverlayStyle(Brightness.dark),
      child: Scaffold(
      body: Stack(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF141820), context.reel.bg, Color(0xFF07080B)],
              ),
            ),
            child: SizedBox.expand(),
          ),
          const FilmGrain(opacity: 0.04),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                // Tablets and unfolded foldables: keep a phone-width column.
                constraints: const BoxConstraints(maxWidth: 520),
                child: FadeTransition(
                  opacity: fade,
                  child: SlideTransition(
                    position: slide,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            onPressed: _busy ? null : _dismiss,
                            tooltip: l10n.closeTooltip,
                            icon: const Icon(Icons.close),
                            color: context.reel.muted,
                          ),
                        ),
                        Expanded(
                          child: _ScrollHint(
                            controller: _scroll,
                            fadeHeight: compact ? 24 : 40,
                            child: LayoutBuilder(
                            builder: (context, box) => SingleChildScrollView(
                              controller: _scroll,
                              padding: EdgeInsets.fromLTRB(
                                28,
                                compact ? 0 : 8,
                                28,
                                16,
                              ),
                              child: ConstrainedBox(
                                // Centre vertically when it fits (tall tablets).
                                constraints: BoxConstraints(
                                  minHeight:
                                      box.maxHeight - (compact ? 16 : 24),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (widget.reason != null) ...[
                                      Text(
                                        widget.reason!,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Figtree',
                                          fontSize: 13,
                                          color: context.reel.muted,
                                        ),
                                      ),
                                      SizedBox(height: compact ? 8 : 16),
                                    ],
                                    if (compact)
                                      // One title line on short screens so
                                      // all three plans fit above the fold.
                                      Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text: l10n.appTitle,
                                              style: TextStyle(
                                                color: context.reel.accent,
                                              ),
                                            ),
                                            const TextSpan(text: ' '),
                                            TextSpan(
                                              text: l10n.paywallTitlePlus,
                                              style: TextStyle(
                                                color: context.reel.text,
                                              ),
                                            ),
                                          ],
                                        ),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontSize: 32,
                                          fontWeight: FontWeight.w600,
                                          height: 1.1,
                                        ),
                                      )
                                    else ...[
                                      Text(
                                        l10n.appTitle,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontSize: 44,
                                          fontWeight: FontWeight.w600,
                                          color: context.reel.accent,
                                          height: 1,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        l10n.paywallTitlePlus,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'CormorantGaramond',
                                          fontSize: 36,
                                          fontWeight: FontWeight.w600,
                                          color: context.reel.text,
                                          height: 1.1,
                                        ),
                                      ),
                                    ],
                                    if (!compact) ...[
                                      const SizedBox(height: 18),
                                      Text(
                                        l10n.paywallHero,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontFamily: 'Figtree',
                                          fontSize: 16,
                                          color: context.reel.muted,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                    SizedBox(height: compact ? 12 : 20),
                                    if (compact) ...[
                                      ...planTiles,
                                      const SizedBox(height: 8),
                                      ...benefits,
                                    ] else ...[
                                      ...benefits,
                                      const SizedBox(height: 16),
                                      ...planTiles,
                                    ],
                                    SizedBox(height: compact ? 16 : 24),
                                    Divider(
                                      color: context.reel.border,
                                      height: 1,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      l10n.paywallFreeTitle,
                                      style: TextStyle(
                                        fontFamily: 'Figtree',
                                        fontSize: 13,
                                        color: context.reel.muted,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      l10n.paywallFreeBody,
                                      style: TextStyle(
                                        fontFamily: 'Figtree',
                                        fontSize: 15,
                                        color: context.reel.text,
                                        height: 1.35,
                                      ),
                                    ),
                                    if (compact && manageLine != null) ...[
                                      const SizedBox(height: 12),
                                      Text(
                                        manageLine,
                                        style: TextStyle(
                                          fontFamily: 'Figtree',
                                          fontSize: 12,
                                          color: context.reel.muted,
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                    if (_message != null) ...[
                                      const SizedBox(height: 16),
                                      Text(
                                        _message!,
                                        style: const TextStyle(
                                          color: Color(0xFFEB5757),
                                          height: 1.35,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            28,
                            compact ? 4 : 8,
                            28,
                            compact ? 12 : 24,
                          ),
                          child: Column(
                            children: [
                              // The price summary lives in the fixed footer so
                              // it is never pushed off-screen by a reason line
                              // or a large font.
                              if (selected != null &&
                                  selected.trialHint.isNotEmpty) ...[
                                Text(
                                  selected.trialHint,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'Figtree',
                                    fontSize: 13,
                                    color: context.reel.text,
                                  ),
                                ),
                                const SizedBox(height: 4),
                              ],
                              Text(
                                trustLine,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Figtree',
                                  fontSize: 12,
                                  color: context.reel.muted,
                                  height: 1.35,
                                ),
                              ),
                              SizedBox(height: compact ? 6 : 10),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: _busy ? null : _buy,
                                  child: Text(
                                    _busy ? l10n.processing : ctaLabel,
                                  ),
                                ),
                              ),
                              Wrap(
                                // On short screens both links share one row.
                                alignment: WrapAlignment.center,
                                spacing: compact ? 4 : 0,
                                direction: compact
                                    ? Axis.horizontal
                                    : Axis.vertical,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  TextButton(
                                    style: compact
                                        ? TextButton.styleFrom(
                                            visualDensity:
                                                VisualDensity.compact,
                                          )
                                        : null,
                                    onPressed: _busy ? null : _restore,
                                    child: Text(l10n.paywallRestorePurchase),
                                  ),
                                  TextButton(
                                    style: compact
                                        ? TextButton.styleFrom(
                                            visualDensity:
                                                VisualDensity.compact,
                                          )
                                        : null,
                                    onPressed: _busy ? null : _dismiss,
                                    child: Text(
                                      widget.fromOnboarding
                                          ? l10n.paywallContinueWatermarked
                                          : l10n.paywallContinueFree,
                                      // Secondary, but still readable
                                      // (muted alone is ~4.3:1 on light).
                                      style: TextStyle(
                                        color: Color.lerp(
                                          context.reel.muted,
                                          context.reel.text,
                                          0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              // Required next to auto-renewing purchases
                              // (App Store 3.1.2, Play subscriptions policy).
                              _LegalLinks(compact: compact),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}

/// "Terms of Use · Privacy Policy", small and muted under the actions.
class _LegalLinks extends StatelessWidget {
  const _LegalLinks({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final color = Color.lerp(context.reel.muted, context.reel.text, 0.35);
    final style = TextStyle(
      fontFamily: 'Figtree',
      fontSize: 12,
      color: color,
      decoration: TextDecoration.underline,
      decorationColor: color,
    );
    final buttonStyle = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      minimumSize: const Size(44, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

    Future<void> open(Uri uri) async {
      final messenger = ScaffoldMessenger.maybeOf(context);
      final failed = l10n.linkOpenFailed;
      if (!await openExternal(uri)) {
        messenger?.showSnackBar(SnackBar(content: Text(failed)));
      }
    }

    return Padding(
      padding: EdgeInsets.only(top: compact ? 0 : 2),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton(
            style: buttonStyle,
            onPressed: () => open(termsOfUseUri(lang)),
            child: Text(l10n.legalTermsOfUse, style: style),
          ),
          Text('·', style: TextStyle(color: color, fontSize: 12)),
          TextButton(
            style: buttonStyle,
            onPressed: () => open(privacyPolicyUri(lang)),
            child: Text(l10n.legalPrivacyPolicy, style: style),
          ),
        ],
      ),
    );
  }
}

/// Fades the bottom edge and shows a chevron while there is more content
/// below, so cut-off lines read as "scroll for more" instead of a bug.
class _ScrollHint extends StatefulWidget {
  const _ScrollHint({
    required this.controller,
    required this.child,
    this.fadeHeight = 40,
  });

  final ScrollController controller;
  final Widget child;
  final double fadeHeight;

  @override
  State<_ScrollHint> createState() => _ScrollHintState();
}

class _ScrollHintState extends State<_ScrollHint> {
  bool _more = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    widget.controller.removeListener(_update);
    super.dispose();
  }

  void _update() {
    if (!mounted || !widget.controller.hasClients) return;
    final pos = widget.controller.position;
    final more = pos.maxScrollExtent - pos.pixels > 8;
    if (more != _more) setState(() => _more = more);
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _update());
        return false;
      },
      child: Stack(
        children: [
          Positioned.fill(child: widget.child),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _more ? 1 : 0,
                duration: const Duration(milliseconds: 160),
                child: Container(
                  height: widget.fadeHeight,
                  alignment: Alignment.bottomCenter,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        context.reel.bg.withValues(alpha: 0),
                        context.reel.bg,
                      ],
                    ),
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    size: 20,
                    color: context.reel.muted,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.plan,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final PlusPlan plan;
  final bool selected;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = context.reel.accent;
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 8 : 10),
      child: Semantics(
        button: true,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: compact ? 10 : 14,
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected ? accent : context.reel.border,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              _PlanDot(selected: selected),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Wraps the badge under the title on narrow screens and
                    // large font scales instead of overflowing.
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        Text(
                          plan.title,
                          style: TextStyle(
                            fontFamily: 'Figtree',
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: context.reel.text,
                          ),
                        ),
                        if (plan.badge.isNotEmpty)
                          Text(
                            plan.badge,
                            style: TextStyle(
                              fontFamily: 'Figtree',
                              fontSize: 11,
                              color: accent,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                plan.priceString,
                style: TextStyle(
                  fontFamily: 'Figtree',
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: selected ? accent : context.reel.text,
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _PlusPoint extends StatelessWidget {
  const _PlusPoint({required this.text, this.compact = false});

  final String text;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: compact ? 4 : 8),
      child: Row(
        children: [
          Text(
            '✓',
            style: TextStyle(
              color: context.reel.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontFamily: 'Figtree',
                fontSize: compact ? 14 : 15,
                color: context.reel.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanDot extends StatelessWidget {
  const _PlanDot({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? context.reel.accent : context.reel.muted,
          width: 1.5,
        ),
      ),
      child: selected
          ? Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.reel.accent,
              ),
            )
          : null,
    );
  }
}
