import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/app_settings.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/channels_page.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';

class ChannelBar extends ConsumerWidget {
  const ChannelBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channels = ref.watch(channelsProvider).valueOrNull ?? const <Channel>[];
    final activeId = ref.watch(activeChannelIdProvider);
    final selectedId = activeId ?? (channels.isEmpty ? null : channels.first.id);
    final displayMode = ref.watch(appSettingsProvider).channelDisplayMode;
    final scale = MediaQuery.textScalerOf(context).scale(1.0);
    final barHeight = (42.0 * scale).clamp(42.0, 56.0);
    final pillHeight = (32.0 * scale).clamp(32.0, 44.0);

    return SizedBox(
      height: barHeight,
      child: Row(
        children: [
          // Sol Başta Sabit Ayar / Yönetim Butonu
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 10),
            child: Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ChannelsPage(),
                    ),
                  );
                },
                child: Container(
                  height: pillHeight,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.reel.surface,
                    borderRadius: BorderRadius.circular(pillHeight / 2),
                    border: Border.all(color: context.reel.border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        size: 15,
                        color: context.reel.accent,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        context.l10n.channelBarManage,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.reel.text,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Kanal Listesi (İsim veya Avatar Görünümü)
          Expanded(
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 16),
              itemCount: channels.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final channel = channels[index];
                final selected = channel.id == selectedId;
                final color = Color(channel.colorArgb);

                if (displayMode == ChannelDisplayMode.avatar) {
                  return Center(
                    child: _AvatarChannelPill(
                      channel: channel,
                      selected: selected,
                      color: color,
                      onTap: () {
                        ref.read(activeChannelIdProvider.notifier).state =
                            channel.id;
                      },
                    ),
                  );
                }

                // İsim Görünüm Modu (Alçaltılmış, zarif pill yüksekliği)
                final inkColor = channelInk(context, color);
                return Center(
                  child: SizedBox(
                    height: pillHeight,
                    child: GestureDetector(
                      onTap: () {
                        ref.read(activeChannelIdProvider.notifier).state =
                            channel.id;
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        padding: const EdgeInsets.symmetric(horizontal: 13),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? color : color.withValues(alpha: context.reel.brightness == Brightness.dark ? 0.12 : 0.08),
                          borderRadius: BorderRadius.circular(pillHeight / 2),
                          border: Border.all(
                            color: selected ? color : inkColor.withValues(alpha: 0.35),
                            width: selected ? 1.5 : 1.0,
                          ),
                        ),
                        child: Text(
                          channel.name,
                          style: TextStyle(
                            color: selected ? onChannel(color) : inkColor,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarChannelPill extends StatelessWidget {
  const _AvatarChannelPill({
    required this.channel,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final Channel channel;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = channel.avatarPath != null &&
        File(channel.avatarPath!).existsSync();
    final initial = channel.name.trim().isNotEmpty
        ? channel.name.trim()[0].toUpperCase()
        : '?';

    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: channel.name,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? color : color.withValues(alpha: 0.35),
              width: selected ? 2.2 : 1.2,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 6,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.all(2.0),
            child: ClipOval(
              child: hasAvatar
                  ? Image.file(
                      File(channel.avatarPath!),
                      width: 34,
                      height: 34,
                      fit: BoxFit.cover,
                      cacheWidth: 108,
                      cacheHeight: 108,
                    )
                  : Container(
                      color: color.withValues(alpha: selected ? 0.3 : 0.15),
                      alignment: Alignment.center,
                      child: Text(
                        initial,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: channelInk(context, color),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
