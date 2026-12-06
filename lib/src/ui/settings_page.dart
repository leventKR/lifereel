import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/poc_page.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/app_settings.dart';
import 'package:lifereel/src/services/daily_reminder.dart';
import 'package:lifereel/src/services/legal_links.dart';
import 'package:lifereel/src/services/review_prompt.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/friendly_error.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/onboarding_page.dart';
import 'package:lifereel/src/ui/paywall_sheet.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _seeding = false;
  String? _seedStatus;

  Future<void> _open(Uri uri) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.linkOpenFailed;
    if (!await openExternal(uri)) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Future<void> _seed() async {
    if (_seeding) return;
    final l10n = context.l10n;
    setState(() {
      _seeding = true;
      _seedStatus = l10n.seedStarting;
    });
    try {
      final msg = await ref.read(seedDemoProvider).seedSparseYear(
            locale: Localizations.localeOf(context),
            onProgress: (status) {
              if (mounted) setState(() => _seedStatus = status);
            },
          );
      if (!mounted) return;
      setState(() => _seedStatus = msg);
    } catch (e) {
      if (!mounted) return;
      setState(() => _seedStatus = friendlyError(e, l10n));
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reel = context.reel;
    final l10n = context.l10n;
    final settings = ref.watch(appSettingsProvider);
    final lang = settings.locale.languageCode;
    ref.watch(plusProvider);
    final locked = ref.read(plusProvider.notifier).debugLocked;
    final layoutHint = settings.layout == CalendarLayout.month
        ? l10n.settingsLayoutHintMonth
        : l10n.settingsLayoutHintYear;

    return Scaffold(
      backgroundColor: reel.bg,
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            l10n.settingsAppearance,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _SegmentedChoice(
            left: l10n.settingsLayoutMonth,
            right: l10n.settingsLayoutList,
            leftSelected: settings.layout == CalendarLayout.month,
            onLeft: () => ref
                .read(appSettingsProvider.notifier)
                .setLayout(CalendarLayout.month),
            onRight: () => ref
                .read(appSettingsProvider.notifier)
                .setLayout(CalendarLayout.year),
          ),
          const SizedBox(height: 8),
          Text(
            layoutHint,
            style: TextStyle(color: reel.muted, height: 1.35),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.settingsChannelView,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _SegmentedChoice(
            left: l10n.settingsChannelViewName,
            right: l10n.settingsChannelViewAvatar,
            leftSelected:
                settings.channelDisplayMode == ChannelDisplayMode.name,
            onLeft: () => ref
                .read(appSettingsProvider.notifier)
                .setChannelDisplayMode(ChannelDisplayMode.name),
            onRight: () => ref
                .read(appSettingsProvider.notifier)
                .setChannelDisplayMode(ChannelDisplayMode.avatar),
          ),
          const SizedBox(height: 8),
          Text(
            settings.channelDisplayMode == ChannelDisplayMode.name
                ? l10n.settingsChannelViewNameHint
                : l10n.settingsChannelViewAvatarHint,
            style: TextStyle(color: reel.muted, height: 1.35),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.settingsTheme,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _SegmentedChoice(
            left: l10n.settingsThemeDark,
            right: l10n.settingsThemeLight,
            leftSelected: settings.themeMode != ThemeMode.light,
            onLeft: () => ref
                .read(appSettingsProvider.notifier)
                .setThemeMode(ThemeMode.dark),
            onRight: () => ref
                .read(appSettingsProvider.notifier)
                .setThemeMode(ThemeMode.light),
          ),
          const SizedBox(height: 28),
          _ReminderRow(),
          const SizedBox(height: 28),
          Text(
            l10n.language,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _SegmentedChoice(
            left: l10n.english,
            right: l10n.turkish,
            leftSelected: settings.locale.languageCode != 'tr',
            onLeft: () => ref
                .read(appSettingsProvider.notifier)
                .setLocale(const Locale('en')),
            onRight: () => ref
                .read(appSettingsProvider.notifier)
                .setLocale(const Locale('tr')),
          ),
          const SizedBox(height: 28),
          Text(
            l10n.settingsSubscription,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _SettingsTile(
            title: ref.watch(plusProvider)
                ? l10n.settingsPlusActive
                : l10n.settingsUpgradeToPlus,
            trailing: Icon(Icons.chevron_right, color: reel.muted),
            onTap: () => showPaywall(
              context,
              ref,
              reason: l10n.plusReasonDiscoverBenefits,
            ),
          ),
          if (ref.watch(plusProvider))
            _SettingsTile(
              title: l10n.settingsManageSubscription,
              trailing: Icon(Icons.open_in_new, size: 18, color: reel.muted),
              onTap: () => _open(manageSubscriptionsUri),
            ),
          const SizedBox(height: 28),
          Text(
            l10n.settingsPrivacyTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(Icons.lock_outline, size: 18, color: reel.muted),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.settingsPrivacyBody,
                  style: TextStyle(color: reel.muted, height: 1.4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _SettingsTile(
            title: l10n.legalPrivacyPolicy,
            trailing: Icon(Icons.open_in_new, size: 18, color: reel.muted),
            onTap: () => _open(privacyPolicyUri(lang)),
          ),
          _SettingsTile(
            title: l10n.legalTermsOfUse,
            trailing: Icon(Icons.open_in_new, size: 18, color: reel.muted),
            onTap: () => _open(termsOfUseUri(lang)),
          ),
          _SettingsTile(
            title: l10n.settingsSupport,
            trailing: Icon(Icons.open_in_new, size: 18, color: reel.muted),
            onTap: () => _open(supportUri(lang)),
          ),
          if (canOpenStoreListing)
            _SettingsTile(
              title: l10n.settingsRateApp,
              trailing: Icon(Icons.star_outline, size: 18, color: reel.muted),
              onTap: openStoreListing,
            ),
          const SizedBox(height: 28),
          if (kDebugMode) ...[
            Text(
              l10n.settingsDeveloper,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            _SettingsTile(
              title: l10n.settingsShowOnboarding,
              trailing: Icon(Icons.chevron_right, color: reel.muted),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const OnboardingPage()),
                );
              },
            ),
            _SettingsTile(
              title: l10n.settingsAddDemoDays,
              trailing: _seeding
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: reel.accent,
                      ),
                    )
                  : Icon(Icons.chevron_right, color: reel.muted),
              onTap: _seeding ? null : _seed,
            ),
            _SettingsTile(
              title: l10n.settingsMotorPoc,
              trailing: Icon(Icons.chevron_right, color: reel.muted),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const PocPage()),
                );
              },
            ),
            _SettingsTile(
              title: locked
                  ? l10n.settingsUnlockPlus
                  : l10n.settingsLockFeatures,
              trailing: Icon(Icons.chevron_right, color: reel.muted),
              onTap: () async {
                await ref.read(plusProvider.notifier).setDebugLocked(!locked);
                if (mounted) setState(() {});
              },
            ),
            if (_seedStatus != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _seedStatus!,
                  style: TextStyle(color: reel.muted, fontSize: 12),
                ),
              ),
          ],
          const SizedBox(height: 36),
          Center(
            child: Text(
              l10n.versionLabel('1.0.0'),
              style: TextStyle(color: reel.muted.withValues(alpha: 0.6), fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentedChoice extends StatelessWidget {
  const _SegmentedChoice({
    required this.left,
    required this.right,
    required this.leftSelected,
    required this.onLeft,
    required this.onRight,
  });

  final String left;
  final String right;
  final bool leftSelected;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  @override
  Widget build(BuildContext context) {
    final reel = context.reel;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: reel.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: reel.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Segment(
              label: left,
              selected: leftSelected,
              onTap: onLeft,
              radius: const BorderRadius.horizontal(left: Radius.circular(13)),
            ),
          ),
          Expanded(
            child: _Segment(
              label: right,
              selected: !leftSelected,
              onTap: onRight,
              radius: const BorderRadius.horizontal(right: Radius.circular(13)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.radius,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final reel = context.reel;
    // Screen readers announce which option of the pair is active.
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? reel.accent : Colors.transparent,
          borderRadius: radius,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? reel.onAccent : reel.muted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  final String title;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final reel = context.reel;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: reel.text, fontSize: 16),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _ReminderRow extends ConsumerStatefulWidget {
  @override
  ConsumerState<_ReminderRow> createState() => _ReminderRowState();
}

class _ReminderRowState extends ConsumerState<_ReminderRow> {
  bool _denied = false;

  Future<void> _toggle(bool on) async {
    final ctrl = ref.read(reminderProvider.notifier);
    if (on) {
      final ok = await ctrl.enable();
      if (mounted) setState(() => _denied = !ok);
    } else {
      await ctrl.disable();
      if (mounted) setState(() => _denied = false);
    }
  }

  Future<void> _pickTime(TimeOfDay current) async {
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked != null) {
      await ref.read(reminderProvider.notifier).setTime(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reel = context.reel;
    final l10n = context.l10n;
    final reminder = ref.watch(reminderProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.settingsReminder,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Switch(value: reminder.enabled, onChanged: _toggle),
            ],
          ),
        ),
        if (reminder.enabled)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _pickTime(reminder.time),
              icon: const Icon(Icons.schedule, size: 18),
              label: Text(l10n.settingsReminderTime(reminder.time.format(context))),
            ),
          ),
        Text(
          _denied ? l10n.settingsReminderDenied : l10n.settingsReminderHint,
          style: TextStyle(color: reel.muted, height: 1.35),
        ),
      ],
    );
  }
}
