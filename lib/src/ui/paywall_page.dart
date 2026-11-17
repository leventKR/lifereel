import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/src/providers.dart';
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

  @override
  void dispose() {
    _enter.dispose();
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
    ref.watch(plusProvider);
    final notifier = ref.watch(plusProvider.notifier);
    final plans = notifier.plans;
    final selected = notifier.planById(_planId) ??
        (plans.isEmpty ? null : plans.first);
    final ctaPrice = selected?.priceString;
    final hasPrice = ctaPrice != null && ctaPrice != '—';
    final ctaLabel = widget.fromOnboarding
        ? (hasPrice
            ? l10n.paywallOnboardingCtaWithPrice(ctaPrice)
            : l10n.paywallOnboardingCtaNoPrice)
        : (hasPrice
            ? l10n.paywallRegularCtaWithPrice(ctaPrice)
            : l10n.paywallRegularCtaNoPrice);

    return Scaffold(
      body: Stack(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF141820),
                  context.reel.bg,
                  Color(0xFF07080B),
                ],
              ),
            ),
            child: SizedBox.expand(),
          ),
          const FilmGrain(opacity: 0.04),
          SafeArea(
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
                        icon: const Icon(Icons.close),
                        color: context.reel.muted,
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(28, 8, 28, 16),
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
                            const SizedBox(height: 16),
                          ],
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
                          const SizedBox(height: 20),
                          _PlusPoint(text: l10n.paywallBenefitWatermarkFree),
                          _PlusPoint(text: l10n.paywallBenefitMusic),
                          _PlusPoint(text: l10n.paywallBenefitYearly),
                          _PlusPoint(text: l10n.paywallBenefitChannels),
                          const SizedBox(height: 16),
                          for (final plan in plans)
                            _PlanTile(
                              plan: plan,
                              selected: plan.id == (selected?.id ?? _planId),
                              onTap: _busy
                                  ? null
                                  : () => setState(() => _planId = plan.id),
                            ),
                          if (selected != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              selected.trialHint,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Figtree',
                                fontSize: 13,
                                color: context.reel.muted,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          Divider(color: context.reel.border, height: 1),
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
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: _busy ? null : _buy,
                              child: Text(_busy ? l10n.processing : ctaLabel),
                            ),
                          ),
                          TextButton(
                            onPressed: _busy ? null : _restore,
                            child: Text(l10n.paywallRestorePurchase),
                          ),
                          TextButton(
                            onPressed: _busy ? null : _dismiss,
                            child: Text(
                              widget.fromOnboarding
                                  ? l10n.paywallContinueWatermarked
                                  : l10n.paywallContinueFree,
                              style: TextStyle(
                                color: context.reel.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
  });

  final PlusPlan plan;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = context.reel.accent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                    Row(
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
                        if (plan.badge.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            plan.badge,
                            style: TextStyle(
                              fontFamily: 'Figtree',
                              fontSize: 11,
                              color: accent,
                            ),
                          ),
                        ],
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
    );
  }
}

class _PlusPoint extends StatelessWidget {
  const _PlusPoint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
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
          Text(
            text,
            style: TextStyle(
              fontFamily: 'Figtree',
              fontSize: 15,
              color: context.reel.text,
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
