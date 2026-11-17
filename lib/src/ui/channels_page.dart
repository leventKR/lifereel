import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lifereel/src/data/app_database.dart';
import 'package:lifereel/src/providers.dart';
import 'package:lifereel/src/theme/lifereel_theme.dart';
import 'package:lifereel/src/ui/friendly_error.dart';
import 'package:lifereel/src/ui/l10n_ext.dart';
import 'package:lifereel/src/ui/paywall_sheet.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ChannelsPage extends ConsumerStatefulWidget {
  const ChannelsPage({super.key});

  @override
  ConsumerState<ChannelsPage> createState() => _ChannelsPageState();
}

class _ChannelsPageState extends ConsumerState<ChannelsPage> {
  Future<void> _openCreateChannel(int existingCount) async {
    if (existingCount >= 1 &&
        !await ensurePlus(context, ref, reason: context.l10n.plusReasonNewChannel)) {
      return;
    }
    if (!mounted) return;

    final result = await showModalBottomSheet<
        ({String name, int color, String? avatarPath})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.reel.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _ChannelFormSheet(
        title: context.l10n.channelsCreateTitle,
        initialColor: LifeReelColors.channelPalette[
            existingCount % LifeReelColors.channelPalette.length],
        submitLabel: context.l10n.add,
      ),
    );

    if (result == null || !mounted) return;

    final id = await ref.read(databaseProvider).createChannel(
          name: result.name,
          colorArgb: result.color,
          avatarPath: result.avatarPath,
        );
    ref.read(activeChannelIdProvider.notifier).state = id;
  }

  Future<void> _openEditChannel(Channel channel) async {
    // Tıklanan kanalı aynı zamanda aktif kanal yap
    ref.read(activeChannelIdProvider.notifier).state = channel.id;

    final result = await showModalBottomSheet<
        ({String name, int color, String? avatarPath})>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.reel.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _ChannelFormSheet(
        title: context.l10n.channelsEditTitle,
        initialName: channel.name,
        initialColor: channel.colorArgb,
        initialAvatarPath: channel.avatarPath,
        submitLabel: context.l10n.save,
      ),
    );

    if (result == null || !mounted) return;

    // Eğer eski avatar resmi değiştirilmişse ve yenisiyle aynı değilse eskiyi temizle
    if (channel.avatarPath != null &&
        channel.avatarPath != result.avatarPath) {
      try {
        final oldFile = File(channel.avatarPath!);
        if (oldFile.existsSync()) oldFile.deleteSync();
      } catch (_) {}
    }

    await ref.read(databaseProvider).updateChannel(
          id: channel.id,
          name: result.name,
          colorArgb: result.color,
          avatarPath: Value(result.avatarPath),
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.channelsUpdateMessage(result.name))),
    );
  }

  Future<void> _confirmDelete(Channel channel, List<Channel> channels) async {
    if (channels.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.channelsDeleteMinOne)),
      );
      return;
    }

    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: context.reel.surface,
        title: Text(context.l10n.channelsDeleteConfirmTitle(channel.name)),
        content: Text(
          context.l10n.channelsDeleteConfirmBody,
          style: TextStyle(height: 1.35),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.reel.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );

    if (ok != true || !mounted) return;

    final removed = await ref.read(databaseProvider).deleteChannel(channel.id);
    if (!removed || !mounted) return;

    // Kanalın avatar dosyası varsa temizle
    if (channel.avatarPath != null) {
      try {
        final f = File(channel.avatarPath!);
        if (f.existsSync()) f.deleteSync();
      } catch (_) {}
    }

    final active = ref.read(activeChannelIdProvider);
    if (active == channel.id) {
      final next = channels.firstWhere((c) => c.id != channel.id);
      ref.read(activeChannelIdProvider.notifier).state = next.id;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.channelsDeletedMessage(channel.name))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final channelsAsync = ref.watch(channelsProvider);
    final activeId = ref.watch(activeChannelIdProvider);

    return Scaffold(
      backgroundColor: context.reel.bg,
      appBar: AppBar(
        title: Text(context.l10n.channelsManageTitle),
      ),
      body: channelsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(friendlyError(e, context.l10n))),
        data: (channels) {
          final selectedId =
              activeId ?? (channels.isEmpty ? null : channels.first.id);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              Text(
                context.l10n.channelsEditHint,
                style: TextStyle(color: context.reel.muted, height: 1.35),
              ),
              const SizedBox(height: 20),
              for (var i = 0; i < channels.length; i++) ...[
                _ChannelCard(
                  channel: channels[i],
                  isSelected: channels[i].id == selectedId,
                  isDefault: i == 0,
                  onTap: () => _openEditChannel(channels[i]),
                  onDelete: () => _confirmDelete(channels[i], channels),
                ),
                const SizedBox(height: 10),
              ],
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  side: BorderSide(color: context.reel.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _openCreateChannel(channels.length),
                icon: const Icon(Icons.add),
                label: Text(context.l10n.channelsCreateButton),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ChannelCard extends ConsumerWidget {
  const _ChannelCard({
    required this.channel,
    required this.isSelected,
    required this.isDefault,
    required this.onTap,
    required this.onDelete,
  });

  final Channel channel;
  final bool isSelected;
  final bool isDefault;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final color = Color(channel.colorArgb);
    final momentsAsync = ref.watch(momentsByDayProvider(channel.id));
    final count = momentsAsync.valueOrNull?.length ?? 0;
    final hasAvatar = channel.avatarPath != null &&
        File(channel.avatarPath!).existsSync();
    final initial = channel.name.trim().isNotEmpty
        ? channel.name.trim()[0].toUpperCase()
        : '?';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: context.reel.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : context.reel.border,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            // Avatar veya Baş Harf
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.22),
                border: Border.all(color: color, width: 1.2),
              ),
              child: ClipOval(
                child: hasAvatar
                    ? Image.file(
                        File(channel.avatarPath!),
                        width: 38,
                        height: 38,
                        fit: BoxFit.cover,
                        cacheWidth: 120,
                        cacheHeight: 120,
                      )
                    : Center(
                        child: Text(
                          initial,
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          channel.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: context.reel.text,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n.channelsActiveBadge,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.channelsMomentCount(count),
                    style: TextStyle(
                      fontSize: 13,
                      color: context.reel.muted,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: context.reel.muted,
              tooltip: l10n.channelsEditTooltip,
              onPressed: onTap,
            ),
            if (isDefault)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  l10n.channelsDefaultBadge,
                  style: TextStyle(fontSize: 12, color: context.reel.muted),
                ),
              )
            else
              IconButton(
                icon: const Icon(Icons.delete_outline, size: 20),
                color: context.reel.danger,
                tooltip: l10n.channelsDeleteTooltip,
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}

class _ChannelFormSheet extends StatefulWidget {
  const _ChannelFormSheet({
    required this.title,
    required this.initialColor,
    required this.submitLabel,
    this.initialName = '',
    this.initialAvatarPath,
  });

  final String title;
  final String initialName;
  final int initialColor;
  final String? initialAvatarPath;
  final String submitLabel;

  @override
  State<_ChannelFormSheet> createState() => _ChannelFormSheetState();
}

class _ChannelFormSheetState extends State<_ChannelFormSheet> {
  late final TextEditingController _nameController;
  late int _selectedColor;
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _selectedColor = widget.initialColor;
    _avatarPath = widget.initialAvatarPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final l10n = context.l10n;
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: context.reel.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.channelsAvatarPickGallery),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.channelsAvatarPickCamera),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            if (_avatarPath != null)
              ListTile(
                leading: Icon(Icons.delete_outline, color: context.reel.danger),
                title: Text(
                  l10n.channelsAvatarRemove,
                  style: TextStyle(color: context.reel.danger),
                ),
                onTap: () {
                  setState(() => _avatarPath = null);
                  Navigator.pop(ctx);
                },
              ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final picked = await picker.pickImage(
      source: source,
      maxWidth: 256,
      maxHeight: 256,
      imageQuality: 85,
    );
    if (picked == null) return;

    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(docs.path, 'channel_avatars'));
    if (!dir.existsSync()) dir.createSync(recursive: true);

    final ext = p.extension(picked.path).isEmpty ? '.jpg' : p.extension(picked.path);
    final targetPath = p.join(
      dir.path,
      'avatar_${DateTime.now().millisecondsSinceEpoch}$ext',
    );
    await File(picked.path).copy(targetPath);

    if (mounted) {
      setState(() => _avatarPath = targetPath);
    }
  }

  void _submit() {
    final text = _nameController.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop((
      name: text,
      color: _selectedColor,
      avatarPath: _avatarPath,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final color = Color(_selectedColor);
    final initial = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()[0].toUpperCase()
        : '?';

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.reel.muted.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              // Avatar Seçici
              Center(
                child: GestureDetector(
                  onTap: _pickAvatar,
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color.withValues(alpha: 0.2),
                          border: Border.all(color: color, width: 2),
                        ),
                        child: ClipOval(
                          child: _avatarPath != null && File(_avatarPath!).existsSync()
                              ? Image.file(
                                  File(_avatarPath!),
                                  width: 68,
                                  height: 68,
                                  fit: BoxFit.cover,
                                  cacheWidth: 216,
                                  cacheHeight: 216,
                                )
                              : Center(
                                  child: Text(
                                    initial,
                                    style: TextStyle(
                                      color: color,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 28,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                        ),
                        child: Icon(
                          Icons.camera_alt,
                          size: 14,
                          color: onChannel(color),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  l10n.channelsAvatarTapHint,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.reel.muted,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _nameController,
                autofocus: widget.initialName.isEmpty,
                textCapitalization: TextCapitalization.words,
                maxLength: 24,
                decoration: InputDecoration(
                  labelText: l10n.channelsNameLabel,
                  hintText: l10n.channelsNameHint,
                  counterText: '',
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 18),
              Text(
                l10n.channelsColorLabel,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.reel.muted,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final c in LifeReelColors.channelPalette)
                    GestureDetector(
                      onTap: () => setState(() => _selectedColor = c),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(c),
                          border: Border.all(
                            color: _selectedColor == c
                                ? context.reel.text
                                : Colors.transparent,
                            width: 2.4,
                          ),
                        ),
                        child: _selectedColor == c
                            ? Icon(Icons.check, size: 20, color: onChannel(Color(c)))
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      onPressed: _nameController.text.trim().isEmpty ? null : _submit,
                      child: Text(widget.submitLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
