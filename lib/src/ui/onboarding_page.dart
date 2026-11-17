import 'package:flutter/material.dart';
import 'package:lifereel/src/services/onboarding_prefs.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/calendar_page.dart';
import 'package:lifereel/src/ui/film_grain.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/paywall_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding({bool showOffer = true}) async {
    await markOnboardingSeen();
    if (!mounted) return;
    if (showOffer) {
      await Navigator.of(context).push<bool>(
        PageRouteBuilder<bool>(
          transitionDuration: const Duration(milliseconds: 320),
          reverseTransitionDuration: const Duration(milliseconds: 240),
          pageBuilder: (context, animation, secondary) {
            return FadeTransition(
              opacity: animation,
              child: const PaywallPage(fromOnboarding: true),
            );
          },
        ),
      );
      if (!mounted) return;
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (context, animation, secondary) {
          return FadeTransition(
            opacity: animation,
            child: const CalendarPage(),
          );
        },
      ),
    );
  }

  void _next() {
    if (_page >= 2) return;
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final last = _page == 2;
    return Scaffold(
      body: Stack(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  context.reel.scrimTop,
                  context.reel.bg,
                  context.reel.scrimBottom,
                ],
              ),
            ),
            child: SizedBox.expand(),
          ),
          const FilmGrain(opacity: 0.04),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      const _BrandSlide(),
                      const _DaySlide(),
                      const _MonthSlide(),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                  child: Column(
                    children: [
                      _Dots(active: _page, count: 3),
                      const SizedBox(height: 20),
                      if (!last) ...[
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _next,
                            child: Text(l10n.continueButton),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _finishOnboarding(showOffer: false),
                          child: Text(l10n.onboardingSkip),
                        ),
                      ] else
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: () => _finishOnboarding(showOffer: true),
                            child: Text(l10n.onboardingStartToday),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.active, required this.count});

  final int active;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: i == active ? 8 : 6,
            height: i == active ? 8 : 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i == active
                  ? context.reel.accent
                  : context.reel.muted.withValues(alpha: 0.45),
            ),
          ),
        ],
      ],
    );
  }
}

class _BrandSlide extends StatefulWidget {
  const _BrandSlide();

  @override
  State<_BrandSlide> createState() => _BrandSlideState();
}

class _BrandSlideState extends State<_BrandSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(fade);
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: _OnboardingVisual(
                  assetPath: 'assets/images/onboarding_1.jpg',
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.appTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontSize: 48,
                  fontWeight: FontWeight.w600,
                  color: context.reel.accent,
                  height: 1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.onboardingTagline,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Figtree',
                  fontSize: 16,
                  color: context.reel.muted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DaySlide extends StatefulWidget {
  const _DaySlide();

  @override
  State<_DaySlide> createState() => _DaySlideState();
}

class _DaySlideState extends State<_DaySlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(fade);
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: _OnboardingVisual(
                  assetPath: 'assets/images/onboarding_2.jpg',
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.onboardingDayTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: context.reel.text,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.onboardingDayBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Figtree',
                  fontSize: 15,
                  color: context.reel.muted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthSlide extends StatefulWidget {
  const _MonthSlide();

  @override
  State<_MonthSlide> createState() => _MonthSlideState();
}

class _MonthSlideState extends State<_MonthSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(fade);
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Flexible(
                child: _OnboardingVisual(
                  assetPath: 'assets/images/onboarding_3.jpg',
                ),
              ),
              const SizedBox(height: 24),
              Text(
                l10n.onboardingMonthTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'CormorantGaramond',
                  fontSize: 32,
                  fontWeight: FontWeight.w600,
                  color: context.reel.text,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.onboardingMonthBody,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Figtree',
                  fontSize: 15,
                  color: context.reel.muted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.onboardingPlusTeaser,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Figtree',
                  fontSize: 13,
                  color: context.reel.muted,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingVisual extends StatelessWidget {
  const _OnboardingVisual({required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 310, maxWidth: 360),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: context.reel.border.withValues(alpha: 0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              assetPath,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.transparent,
                    Colors.transparent,
                    context.reel.bg.withValues(alpha: 0.45),
                  ],
                  stops: const [0.0, 0.2, 0.75, 1.0],
                ),
              ),
              child: const SizedBox.expand(),
            ),
          ],
        ),
      ),
    );
  }
}
