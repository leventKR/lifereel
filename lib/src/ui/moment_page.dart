import 'dart:io';

import 'package:flutter/material.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/tr_dates.dart';
import 'package:lifereel/src/ui/upright_video.dart';
import 'package:video_player/video_player.dart';

class MomentPage extends StatefulWidget {
  const MomentPage({
    super.key,
    required this.moment,
    required this.channelColor,
    required this.onReplace,
    required this.onDelete,
  });

  final DayMoment moment;
  final Color channelColor;
  final VoidCallback onReplace;
  final Future<void> Function() onDelete;

  static String heroTag(int channelId, String dayId) => 'moment-$channelId-$dayId';

  @override
  State<MomentPage> createState() => _MomentPageState();
}

class _MomentPageState extends State<MomentPage> {
  VideoPlayerController? _controller;
  bool _failed = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    final file = File(widget.moment.clipPath);
    if (!file.existsSync()) {
      if (mounted) setState(() => _failed = true);
      return;
    }
    final controller = VideoPlayerController.file(file);
    try {
      await controller.initialize();
      await controller.setLooping(true);
      await controller.play();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _controller = controller);
    } catch (_) {
      await controller.dispose();
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  String _when(BuildContext context) =>
      formatDayId(widget.moment.dayId, Localizations.localeOf(context));

  Future<bool> _confirm({
    required String title,
    required String actionLabel,
    bool isDestructive = false,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.reel.surface,
        title: Text(title, style: TextStyle(color: context.reel.text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: isDestructive
                ? FilledButton.styleFrom(
                    backgroundColor: context.reel.danger,
                    foregroundColor: Colors.white,
                  )
                : null,
            onPressed: () => Navigator.pop(context, true),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _replace() async {
    final confirmed = await _confirm(
      title: context.l10n.momentReplaceTitle(_when(context)),
      actionLabel: context.l10n.replace,
    );
    if (!confirmed) {
      return;
    }
    if (!mounted) return;
    widget.onReplace();
  }

  Future<void> _delete() async {
    if (_busy) return;
    final confirmed = await _confirm(
      title: context.l10n.momentDeleteTitle(_when(context)),
      actionLabel: context.l10n.delete,
      isDestructive: true,
    );
    if (!confirmed) {
      return;
    }
    if (!mounted) return;
    setState(() => _busy = true);
    await widget.onDelete();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  void _toggle() {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.isPlaying) {
      controller.pause();
    } else {
      controller.play();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final thumb = File(widget.moment.thumbPath);
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: context.l10n.closeTooltip,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
                Expanded(
                  child: Text(
                    _when(context),
                    style: TextStyle(color: widget.channelColor),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: controller == null
                    ? Hero(
                        tag: MomentPage.heroTag(
                          widget.moment.channelId,
                          widget.moment.dayId,
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          child: AspectRatio(
                            aspectRatio: 9 / 16,
                            child: !_failed && thumb.existsSync()
                                ? Image.file(thumb, fit: BoxFit.cover)
                                : _failed
                                    ? ColoredBox(
                                        color: widget.channelColor
                                            .withValues(alpha: 0.3),
                                      )
                                    : const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                          ),
                        ),
                      )
                    : Semantics(
                        button: true,
                        label: controller.value.isPlaying
                            ? context.l10n.playerPause
                            : context.l10n.playerPlay,
                        child: GestureDetector(
                        onTap: _toggle,
                        child: Hero(
                          tag: MomentPage.heroTag(
                            widget.moment.channelId,
                            widget.moment.dayId,
                          ),
                          child: Material(
                            type: MaterialType.transparency,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                UprightVideo(controller: controller),
                                if (!controller.value.isPlaying)
                                  const Icon(
                                    Icons.play_arrow,
                                    size: 56,
                                    color: Colors.white70,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: _busy ? null : _replace,
                      child: Text(context.l10n.replace),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.reel.danger,
                        side: BorderSide(color: context.reel.danger.withValues(alpha: 0.5)),
                      ),
                      onPressed: _busy ? null : _delete,
                      child: Text(context.l10n.delete),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
