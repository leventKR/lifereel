import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';

class MusicPick {
  const MusicPick({required this.path, required this.label});

  final String path;
  final String label;
}

const musicBeds = <String>['none', 'memories', 'golden_hour', 'uplift'];

String? musicKeyFor({
  required String choice,
  String? pickedPath,
}) {
  switch (choice) {
    case 'memories':
      return 'bed:memories';
    case 'golden_hour':
      return 'bed:golden_hour';
    case 'uplift':
      return 'bed:uplift';
    case 'file':
      return pickedPath;
    default:
      return null;
  }
}

Future<MusicPick?> pickDeviceMusic() async {
  // iOS: FileType.audio opens the Music library, whose Apple Music (DRM)
  // tracks cannot be exported. Use the Files picker with audio extensions.
  final result = Platform.isIOS
      ? await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['mp3', 'm4a', 'aac', 'wav', 'aiff', 'caf'],
        )
      : await FilePicker.platform.pickFiles(type: FileType.audio);
  if (result == null || result.files.isEmpty) return null;
  final source = result.files.single.path;
  if (source == null) return null;
  final root = await getApplicationDocumentsDirectory();
  final dir = Directory(p.join(root.path, 'music_picks'));
  if (!dir.existsSync()) dir.createSync(recursive: true);
  final safeName = p.basename(source).replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
  final dest = File(
    p.join(dir.path, '${DateTime.now().millisecondsSinceEpoch}_$safeName'),
  );
  await File(source).copy(dest.path);
  return MusicPick(path: dest.path, label: p.basename(source));
}

/// Copies the bundled asset MP3 bed file to cache for preview/playback.
Future<File> _resolveBedFile(String id) async {
  final temp = await getTemporaryDirectory();
  final dir = Directory(p.join(temp.path, 'lifereel_music'));
  if (!dir.existsSync()) dir.createSync(recursive: true);
  final file = File(p.join(dir.path, '$id.mp3'));
  if (file.existsSync() && file.lengthSync() > 1000) return file;

  final byteData = await rootBundle.load('assets/audio/$id.mp3');
  await file.writeAsBytes(byteData.buffer.asUint8List(), flush: true);
  return file;
}

class MusicPicker extends StatefulWidget {
  const MusicPicker({
    super.key,
    required this.choice,
    required this.fileLabel,
    required this.enabled,
    required this.onChoice,
    required this.onPickFile,
    this.pickedPath,
    this.fileLocked = false,
  });

  final String choice;
  final String? fileLabel;
  final bool enabled;
  final ValueChanged<String> onChoice;
  final VoidCallback onPickFile;
  final String? pickedPath;

  /// Music from the device is a Plus feature; bundled soundtracks are free.
  final bool fileLocked;

  @override
  State<MusicPicker> createState() => _MusicPickerState();
}

class _MusicPickerState extends State<MusicPicker> {
  VideoPlayerController? _previewPlayer;
  String? _previewingId;
  bool _busyPreview = false;

  @override
  void dispose() {
    _previewPlayer?.dispose();
    super.dispose();
  }

  Future<void> _togglePreview(String id) async {
    if (_previewingId == id) {
      await _stopPreview();
      return;
    }
    await _stopPreview();
    if (id == 'none') return;

    setState(() {
      _busyPreview = true;
      _previewingId = id;
    });

    try {
      File? fileToPlay;
      if (id == 'file') {
        if (widget.pickedPath != null && File(widget.pickedPath!).existsSync()) {
          fileToPlay = File(widget.pickedPath!);
        }
      } else {
        fileToPlay = await _resolveBedFile(id);
      }

      if (fileToPlay == null || !fileToPlay.existsSync()) {
        setState(() => _previewingId = null);
        return;
      }

      final player = VideoPlayerController.file(fileToPlay);
      await player.initialize();
      await player.setLooping(true);
      await player.play();
      if (!mounted) {
        await player.dispose();
        return;
      }
      setState(() {
        _previewPlayer = player;
      });
    } catch (_) {
      if (mounted) setState(() => _previewingId = null);
    } finally {
      if (mounted) setState(() => _busyPreview = false);
    }
  }

  Future<void> _stopPreview() async {
    await _previewPlayer?.dispose();
    _previewPlayer = null;
    if (mounted) setState(() => _previewingId = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String labelFor(String id) => switch (id) {
      'none' => l10n.none,
      'memories' => l10n.musicOptionMemories,
      'golden_hour' => l10n.musicOptionGoldenHour,
      'uplift' => l10n.musicOptionUplift,
      _ => id,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.musicTitle, style: Theme.of(context).textTheme.titleMedium),
            if (_previewingId != null)
              GestureDetector(
                onTap: _stopPreview,
                child: Row(
                  children: [
                    Icon(Icons.volume_up, size: 16, color: context.reel.accent),
                    const SizedBox(width: 4),
                    Text(
                      l10n.musicPreviewingStop,
                      style: TextStyle(
                        fontSize: 12,
                        color: context.reel.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.musicHint,
          style: TextStyle(color: context.reel.muted, height: 1.35),
        ),
        const SizedBox(height: 12),
        SizedBox(
          // 48 dp: the preview segment inside each pill is a full-height
          // touch target, not just the small icon.
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: musicBeds.length + 1,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              if (index == musicBeds.length) {
                final selected = widget.choice == 'file';
                final isPlaying = _previewingId == 'file';
                final isBusy = _busyPreview && _previewingId == 'file';
                return _MusicPill(
                  label: selected
                      ? (widget.fileLabel ?? l10n.musicFromFile)
                      : l10n.musicFromFile,
                  selected: selected,
                  isPlaying: isPlaying,
                  isBusy: isBusy,
                  canPreview: widget.pickedPath != null,
                  plusBadge: widget.fileLocked ? l10n.musicPlusBadge : null,
                  previewLabel: l10n.musicPreviewTrack(
                    widget.fileLabel ?? l10n.musicFromFile,
                  ),
                  stopLabel: l10n.musicStopPreview,
                  onTap: widget.enabled ? widget.onPickFile : null,
                  onTogglePreview: widget.pickedPath != null
                      ? () => _togglePreview('file')
                      : null,
                );
              }
              final bed = musicBeds[index];
              final isPlaying = _previewingId == bed;
              final isBusy = _busyPreview && _previewingId == bed;
              final canPreview = bed != 'none';

              return _MusicPill(
                label: labelFor(bed),
                selected: widget.choice == bed,
                isPlaying: isPlaying,
                isBusy: isBusy,
                canPreview: canPreview,
                previewLabel: l10n.musicPreviewTrack(labelFor(bed)),
                stopLabel: l10n.musicStopPreview,
                onTap: widget.enabled ? () => widget.onChoice(bed) : null,
                onTogglePreview: canPreview ? () => _togglePreview(bed) : null,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MusicPill extends StatelessWidget {
  const _MusicPill({
    required this.label,
    required this.selected,
    required this.isPlaying,
    required this.isBusy,
    required this.canPreview,
    required this.onTap,
    required this.previewLabel,
    required this.stopLabel,
    this.onTogglePreview,
    this.plusBadge,
  });

  final String label;
  final String previewLabel;
  final String stopLabel;
  final String? plusBadge;
  final bool selected;
  final bool isPlaying;
  final bool isBusy;
  final bool canPreview;
  final VoidCallback? onTap;
  final VoidCallback? onTogglePreview;

  @override
  Widget build(BuildContext context) {
    final color = context.reel.accent;
    final onActive = context.reel.onAccent;
    final hasPreview = canPreview && onTogglePreview != null;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        // No vertical padding: the pill fills the 48 dp row so the preview
        // segment on the right is a full-height target (a shaky thumb on
        // the tiny icon used to select the song instead of previewing it).
        padding: EdgeInsets.only(left: 12, right: hasPreview ? 0 : 12),
        decoration: BoxDecoration(
          color: selected ? color : color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: color.withValues(alpha: selected ? 1 : 0.45),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? onActive : color,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            if (plusBadge != null) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.lock_outline,
                size: 13,
                color: selected ? onActive : color,
              ),
              const SizedBox(width: 2),
              Text(
                plusBadge!,
                style: TextStyle(
                  color: selected ? onActive : color,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
            if (hasPreview)
              Semantics(
                button: true,
                label: isPlaying ? stopLabel : previewLabel,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTogglePreview,
                  child: SizedBox(
                    width: 44,
                    child: Center(
                      child: Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected
                              ? onActive.withValues(alpha: 0.15)
                              : color.withValues(alpha: 0.2),
                        ),
                        child: isBusy
                            ? SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  color: selected ? onActive : color,
                                ),
                              )
                            : Icon(
                                isPlaying ? Icons.stop : Icons.play_arrow,
                                size: 18,
                                color: selected ? onActive : color,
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
