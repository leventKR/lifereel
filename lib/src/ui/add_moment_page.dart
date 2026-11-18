import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/services/clip_durations.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/friendly_error.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/micro_scrubber.dart';
import 'package:lifereel/src/ui/paywall_sheet.dart';
import 'package:lifereel/src/ui/tr_dates.dart';
import 'package:lifereel/src/ui/upright_video.dart';
import 'package:video_player/video_player.dart';

class AddMomentPage extends ConsumerStatefulWidget {
  const AddMomentPage({
    super.key,
    required this.day,
    required this.channelId,
  });

  final DateTime day;
  final int channelId;

  @override
  ConsumerState<AddMomentPage> createState() => _AddMomentPageState();
}

class _AddMomentPageState extends ConsumerState<AddMomentPage> {
  final ImagePicker _picker = ImagePicker();
  List<XFile> _photos = [];
  XFile? _video;
  VideoPlayerController? _videoController;
  int _startMs = 0;
  int _selectedPhotoIndex = 0;
  bool _busyPick = false;
  int _durationMs = ClipDurations.defaultMs;

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _resetMedia() {
    _videoController?.dispose();
    setState(() {
      _photos = [];
      _video = null;
      _videoController = null;
      _startMs = 0;
      _selectedPhotoIndex = 0;
    });
  }

  Future<void> _pickPhotoCamera() => _pickPhotos(ImageSource.camera, multi: false);

  Future<void> _pickPhotosGallery() => _pickPhotos(ImageSource.gallery, multi: true);

  Future<void> _pickPhotos(ImageSource source, {required bool multi}) async {
    setState(() => _busyPick = true);
    try {
      if (multi) {
        final files = await _picker.pickMultiImage(
          limit: 5,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 82,
        );
        if (files.isEmpty) return;
        setState(() {
          _photos = files.take(5).toList();
          _video = null;
          _selectedPhotoIndex = 0;
        });
        await _videoController?.dispose();
        _videoController = null;
      } else {
        final file = await _picker.pickImage(
          source: source,
          maxWidth: 1600,
          maxHeight: 1600,
          imageQuality: 82,
        );
        if (file == null) return;
        setState(() {
          _photos = [file];
          _video = null;
          _selectedPhotoIndex = 0;
        });
        await _videoController?.dispose();
        _videoController = null;
      }
    } catch (e) {
      if (!mounted) return;
      _toast(friendlyError(e, context.l10n));
    } finally {
      if (mounted) setState(() => _busyPick = false);
    }
  }

  Future<List<String>> _loadTimelineFrames() async {
    final video = _video;
    final controller = _videoController;
    if (video == null || controller == null) return const [];
    return ref.read(mediaStoreProvider).extractFrames(
          clipPath: video.path,
          durationMs: controller.value.duration.inMilliseconds,
        );
  }

  Future<void> _pickVideo(ImageSource source) async {
    setState(() => _busyPick = true);
    try {
      final file = await _picker.pickVideo(source: source);
      if (file == null) return;
      await _videoController?.dispose();
      final controller = VideoPlayerController.file(File(file.path));
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _video = file;
        _photos = [];
        _videoController = controller;
        _startMs = 0;
        _durationMs = ClipDurations.fitToVideo(
          _durationMs,
          controller.value.duration.inMilliseconds,
        );
      });
    } catch (e) {
      if (!mounted) return;
      _toast(friendlyError(e, context.l10n));
    } finally {
      if (mounted) setState(() => _busyPick = false);
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  bool get _videoLongEnough {
    final c = _videoController;
    if (c == null || !c.value.isInitialized) return false;
    return c.value.duration.inMilliseconds >= MicroScrubber.minWindowMs;
  }

  int? get _videoMs {
    final c = _videoController;
    if (c == null || !c.value.isInitialized) return null;
    return c.value.duration.inMilliseconds;
  }

  /// Longer clips are Plus. A free tap on a Plus option opens the paywall.
  Future<void> _selectDuration(int ms) async {
    if (ms == _durationMs) return;
    if (!ClipDurations.isFree(ms)) {
      final ok = await ensurePlus(
        context,
        ref,
        reason: context.l10n.plusReasonClipDuration,
      );
      if (!ok || !mounted) return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _durationMs = ms;
      final videoMs = _videoMs;
      if (videoMs != null) {
        _startMs = _startMs.clamp(0, (videoMs - ms).clamp(0, 1 << 30));
      }
    });
  }

  /// Plus may have lapsed since the option was picked; fall back to 1 s.
  int get _effectiveDurationMs =>
      ref.read(plusProvider) ? _durationMs : ClipDurations.defaultMs;

  Future<void> _save() async {
    final photos = _photos;
    final video = _video;
    if (photos.isEmpty && video == null) return;
    if (video != null && !_videoLongEnough) {
      _toast(context.l10n.addMomentVideoTooShort);
      return;
    }
    HapticFeedback.mediumImpact();
    final isPhoto = video == null;
    final paths = isPhoto ? photos.map((f) => f.path).toList() : [video.path];
    final startMs = isPhoto ? 0 : _startMs;
    final durationMs = _effectiveDurationMs;
    final day = widget.day;
    final channelId = widget.channelId;
    final ingest = ref.read(ingestProvider.notifier);
    final locale = Localizations.localeOf(context);
    Navigator.of(context).pop(true);
    await ingest.enqueue(
          channelId: channelId,
          day: day,
          isPhoto: isPhoto,
          sourcePaths: paths,
          startMs: startMs,
          locale: locale,
          durationMs: durationMs,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasVideo = _videoController != null;
    final hasPhotos = _photos.isNotEmpty;
    final hasMedia = hasVideo || hasPhotos;
    final canSave = hasPhotos || _videoLongEnough;
    final shortVideo = _video != null && !_videoLongEnough;

    return Scaffold(
      appBar: AppBar(
        // Short month and scale-down so the date never gets cut off on
        // small phones or at large font sizes.
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            formatDayShortYear(widget.day, Localizations.localeOf(context)),
            maxLines: 1,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        actions: [
          if (hasMedia)
            TextButton.icon(
              onPressed: _busyPick ? null : _resetMedia,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.replace),
            ),
        ],
      ),
      body: SafeArea(
        child: hasVideo
            ? _buildVideoEditor(canSave, shortVideo)
            : hasPhotos
                ? _buildPhotoEditor(canSave)
                : _buildPickerMenu(),
      ),
    );
  }

  /// 1. Aşama: Medya Seçim Ekranı (2x2 Kartlar)
  Widget _buildPickerMenu() {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        Text(
          l10n.addMomentPickTitle,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: context.reel.accent,
              ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.addMomentPickBody,
          style: TextStyle(color: context.reel.muted, height: 1.35),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            _SourceCard(
              icon: Icons.video_library_outlined,
              title: l10n.addMomentGalleryVideoTitle,
              subtitle: l10n.addMomentGalleryVideoSubtitle,
              onTap: _busyPick ? null : () => _pickVideo(ImageSource.gallery),
            ),
            const SizedBox(width: 12),
            _SourceCard(
              icon: Icons.photo_library_outlined,
              title: l10n.addMomentGalleryPhotoTitle,
              subtitle: l10n.addMomentGalleryPhotoSubtitle,
              onTap: _busyPick ? null : _pickPhotosGallery,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _SourceCard(
              icon: Icons.videocam_outlined,
              title: l10n.addMomentCameraVideoTitle,
              subtitle: l10n.addMomentCameraVideoSubtitle,
              onTap: _busyPick ? null : () => _pickVideo(ImageSource.camera),
            ),
            const SizedBox(width: 12),
            _SourceCard(
              icon: Icons.photo_camera_outlined,
              title: l10n.addMomentCameraPhotoTitle,
              subtitle: l10n.addMomentCameraPhotoSubtitle,
              onTap: _busyPick ? null : _pickPhotoCamera,
            ),
          ],
        ),
        if (_busyPick) ...[
          const SizedBox(height: 20),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }

  /// 2. Aşama (Video): Sıfır Kaydırmalı (Zero-Scroll) Kırpma Editörü
  Widget _buildVideoEditor(bool canSave, bool shortVideo) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dikey Video: Ekranın kalan boşluğuna göre otomatik orantılanır (asla taşmaz!)
          Expanded(
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: UprightVideo(controller: _videoController!),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Scrubber Kontrolleri (Zaman çizgisi, süre etiketi, oynat butonu)
          _DurationPicker(
            selectedMs: _durationMs,
            isPlus: ref.watch(plusProvider),
            maxMs: _videoMs,
            onSelect: _selectDuration,
          ),
          const SizedBox(height: 10),
          MicroScrubber(
            controller: _videoController!,
            startMs: _startMs,
            onStartMs: (ms) => setState(() => _startMs = ms),
            includeVideo: false,
            windowMs: _durationMs,
            loadFrames: _loadTimelineFrames,
          ),
          const SizedBox(height: 10),
          if (shortVideo)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                l10n.addMomentVideoTooShort,
                textAlign: TextAlign.center,
                style: TextStyle(color: context.reel.accent),
              ),
            ),
          // Kaydet Butonu (Her zaman ekranda sabit!)
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: canSave ? _save : null,
            child: Text(l10n.addMomentSaveSingle),
          ),
        ],
      ),
    );
  }

  /// 2. Aşama (Fotoğraf): Fotoğraf Önizleme ve Sıralama
  Widget _buildPhotoEditor(bool canSave) {
    final l10n = context.l10n;
    final previewIndex = _selectedPhotoIndex.clamp(0, _photos.length - 1);
    final currentPreview = _photos[previewIndex];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(currentPreview.path),
                  fit: BoxFit.contain,
                  cacheWidth: 1440,
                  semanticLabel: l10n.addMomentPhotoSemantics(
                    previewIndex + 1,
                    _photos.length,
                  ),
                  errorBuilder: (context, error, stackTrace) => Center(
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: context.reel.muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _photoStrip(),
          const SizedBox(height: 12),
          _DurationPicker(
            selectedMs: _durationMs,
            isPlus: ref.watch(plusProvider),
            onSelect: _selectDuration,
          ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: canSave ? _save : null,
            child: Text(l10n.addMomentSaveMultiple),
          ),
        ],
      ),
    );
  }

  Widget _photoStrip() {
    final l10n = context.l10n;
    final previewIndex = _selectedPhotoIndex.clamp(0, _photos.length - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.addMomentPhotoCountShared(
                  _photos.length,
                  ClipDurations.label(_durationMs),
                ),
                style: TextStyle(color: context.reel.accent, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              l10n.addMomentReorderPhotos,
              style: TextStyle(color: context.reel.muted, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 94,
          child: ReorderableListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _photos.length,
            // ignore: deprecated_member_use
            onReorder: (oldIndex, newIndex) {
              setState(() {
                if (newIndex > oldIndex) newIndex--;
                final item = _photos.removeAt(oldIndex);
                _photos.insert(newIndex, item);
                _selectedPhotoIndex = newIndex;
              });
            },
            itemBuilder: (context, i) {
              final isSelected = i == previewIndex;
              return Semantics(
                key: ValueKey(_photos[i].path),
                button: true,
                selected: isSelected,
                label: l10n.addMomentPhotoSemantics(i + 1, _photos.length),
                child: GestureDetector(
                onTap: () => setState(() => _selectedPhotoIndex = i),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: isSelected ? context.reel.accent : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.file(
                          File(_photos[i].path),
                          width: 68,
                          height: 90,
                          fit: BoxFit.cover,
                          cacheWidth: 240,
                          errorBuilder: (context, error, stackTrace) =>
                              SizedBox(
                            width: 68,
                            height: 90,
                            child: Icon(
                              Icons.broken_image_outlined,
                              size: 18,
                              color: context.reel.muted,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: IconButton(
                          icon: const Icon(Icons.close, size: 14),
                          tooltip: context.l10n.photoRemoveTooltip,
                          color: Colors.white,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(20, 20),
                          ),
                          onPressed: () {
                            setState(() {
                              _photos.removeAt(i);
                              if (_selectedPhotoIndex >= _photos.length) {
                                _selectedPhotoIndex = (_photos.length - 1).clamp(0, 5);
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Clip length chips: 1 s free, 1.2 / 1.5 / 2 / 2.5 s with Plus.
/// Options longer than the video ([maxMs]) are disabled.
class _DurationPicker extends StatelessWidget {
  const _DurationPicker({
    required this.selectedMs,
    required this.isPlus,
    required this.onSelect,
    this.maxMs,
  });

  final int selectedMs;
  final bool isPlus;
  final int? maxMs;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reel = context.reel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text(
              l10n.addMomentDurationLabel,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            const SizedBox(width: 12),
            if (!isPlus)
              // Wraps to a second line instead of truncating on small
              // phones and large font scales.
              Expanded(
                child: Text(
                  l10n.addMomentDurationPlusHint,
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  style: TextStyle(color: reel.muted, fontSize: 11),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final ms in ClipDurations.optionsMs)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    key: ValueKey('clip-duration-$ms'),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(l10n.addMomentDurationSeconds(ClipDurations.label(ms))),
                        if (!isPlus && !ClipDurations.isFree(ms)) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.lock_outline, size: 13, color: reel.muted),
                        ],
                      ],
                    ),
                    selected: ms == selectedMs,
                    // Explicit label colour: the default selected label is
                    // dark-on-dark in the dark theme.
                    labelStyle: TextStyle(
                      color: reel.text,
                      fontWeight:
                          ms == selectedMs ? FontWeight.w700 : FontWeight.w500,
                    ),
                    selectedColor: reel.accent.withValues(alpha: 0.22),
                    side: BorderSide(color: ms == selectedMs ? reel.accent : reel.border),
                    showCheckmark: false,
                    onSelected: maxMs != null && ms > maxMs!
                        ? null
                        : (_) => onSelect(ms),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SourceCard extends StatelessWidget {
  const _SourceCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: context.reel.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
            child: Column(
              children: [
                Icon(icon, color: context.reel.accent, size: 30),
                const SizedBox(height: 8),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.reel.muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
