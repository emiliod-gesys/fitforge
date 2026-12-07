import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/social_feed.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/feed_personal_record.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/profile.dart';
import '../../models/routine.dart';
import '../../providers/app_providers.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/social/feed_plan_gate.dart';
import '../../widgets/social/feed_post_card.dart';
import '../../widgets/social/feed_routine_attachment.dart';

/// Acceso directo con el que se abre el editor.
enum FeedComposerAction { photos, camera, routine, record }

class FeedComposerScreen extends ConsumerStatefulWidget {
  const FeedComposerScreen({super.key, this.initialRoutine, this.initialAction});

  final Routine? initialRoutine;
  final FeedComposerAction? initialAction;

  /// Abre el editor si el plan lo permite; si no, muestra los planes.
  /// Devuelve `true` si se publicó.
  static Future<bool> open(
    BuildContext context,
    WidgetRef ref, {
    Routine? routine,
    FeedComposerAction? action,
  }) async {
    final allowed = await FeedPlanGate.ensureCanPost(context, ref);
    if (!allowed || !context.mounted) return false;
    final published = await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FeedComposerScreen(initialRoutine: routine, initialAction: action),
      ),
    );
    return published ?? false;
  }

  @override
  ConsumerState<FeedComposerScreen> createState() => _FeedComposerScreenState();
}

class _FeedComposerScreenState extends ConsumerState<FeedComposerScreen> {
  static const _maxImageSide = 1600.0;
  static const _imageQuality = 85;

  final _controller = TextEditingController();
  final _picker = ImagePicker();
  final _photos = <XFile>[];
  Routine? _routine;
  PersonalRecord? _record;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _routine = widget.initialRoutine;
    final action = widget.initialAction;
    if (action != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _run(action);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _text => _controller.text.trim();

  int get _length => SocialFeed.postLength(_text);

  bool get _hasContent =>
      _text.isNotEmpty || _photos.isNotEmpty || _routine != null || _record != null;

  bool get _canPublish =>
      !_submitting && _hasContent && _length <= SocialFeed.maxPostLength;

  bool get _isDirty =>
      _text.isNotEmpty ||
      _photos.isNotEmpty ||
      _record != null ||
      _routine?.id != widget.initialRoutine?.id;

  void _run(FeedComposerAction action) {
    switch (action) {
      case FeedComposerAction.photos:
        _pickPhotos();
      case FeedComposerAction.camera:
        _takePhoto();
      case FeedComposerAction.routine:
        _pickRoutine();
      case FeedComposerAction.record:
        _pickRecord();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickPhotos() async {
    final l10n = context.l10n;
    final remaining = SocialFeed.maxPostPhotos - _photos.length;
    if (remaining <= 0) {
      _showMessage(l10n.feedComposePhotosLimit(SocialFeed.maxPostPhotos));
      return;
    }
    try {
      final List<XFile> picked;
      if (remaining >= 2) {
        picked = await _picker.pickMultiImage(
          limit: remaining,
          maxWidth: _maxImageSide,
          maxHeight: _maxImageSide,
          imageQuality: _imageQuality,
        );
      } else {
        final single = await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: _maxImageSide,
          maxHeight: _maxImageSide,
          imageQuality: _imageQuality,
        );
        picked = single == null ? const [] : [single];
      }
      if (!mounted || picked.isEmpty) return;
      // Algunos selectores de Android ignoran el límite.
      if (picked.length > remaining) {
        _showMessage(l10n.feedComposePhotosLimit(SocialFeed.maxPostPhotos));
      }
      setState(() => _photos.addAll(picked.take(remaining)));
    } on PlatformException catch (e) {
      if (mounted) _showMessage(l10n.errorGeneric(e.message ?? e.code));
    }
  }

  Future<void> _takePhoto() async {
    final l10n = context.l10n;
    if (_photos.length >= SocialFeed.maxPostPhotos) {
      _showMessage(l10n.feedComposePhotosLimit(SocialFeed.maxPostPhotos));
      return;
    }
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        maxWidth: _maxImageSide,
        maxHeight: _maxImageSide,
        imageQuality: _imageQuality,
      );
      if (photo == null || !mounted) return;
      setState(() => _photos.add(photo));
    } on PlatformException catch (e) {
      if (mounted) _showMessage(l10n.errorGeneric(e.message ?? e.code));
    }
  }

  Future<void> _pickRoutine() async {
    final l10n = context.l10n;
    List<Routine> routines;
    try {
      routines = await ref.read(routinesProvider.future);
    } catch (_) {
      routines = const [];
    }
    if (!mounted) return;
    if (routines.isEmpty) {
      _showMessage(l10n.feedComposeNoRoutines);
      return;
    }

    final selected = await _PickerSheet.show<Routine>(
      context,
      title: l10n.feedComposePickRoutine,
      itemCount: routines.length,
      itemBuilder: (ctx, i) {
        final routine = routines[i];
        return _PickerTile(
          icon: Icons.fitness_center_rounded,
          title: routine.name,
          subtitle: [
            l10n.shareStoryExerciseCount(routine.exercises.length),
            ...routine.targetMuscles.take(3),
          ].join(' · '),
          selected: routine.id == _routine?.id,
          onTap: () => Navigator.pop(ctx, routine),
        );
      },
    );
    if (selected != null && mounted) setState(() => _routine = selected);
  }

  Future<void> _pickRecord() async {
    final l10n = context.l10n;
    final unitSystem = ref.read(unitSystemProvider);
    List<PersonalRecord> records;
    try {
      records = await ref.read(personalRecordsProvider.future);
    } catch (_) {
      records = const [];
    }
    final attachable = ref.read(socialServiceProvider).personalRecordsForFeedAttach(records);
    if (!mounted) return;
    if (attachable.isEmpty) {
      _showMessage(l10n.feedComposeNoPrs);
      return;
    }

    final selected = await _PickerSheet.show<PersonalRecord>(
      context,
      title: l10n.feedComposePickPr,
      itemCount: attachable.length,
      itemBuilder: (ctx, i) {
        final record = attachable[i];
        return _PickerTile(
          icon: Icons.emoji_events_rounded,
          iconColor: AppColors.prHighlight,
          title: record.exerciseName,
          subtitle: FeedPersonalRecord.formatValue(record, unitSystem),
          selected: record.exerciseId == _record?.exerciseId &&
              record.recordType == _record?.recordType,
          onTap: () => Navigator.pop(ctx, record),
        );
      },
    );
    if (selected != null && mounted) setState(() => _record = selected);
  }

  Future<void> _publish() async {
    if (!_canPublish) return;
    final l10n = context.l10n;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      await ref.read(socialServiceProvider).createUserPost(
            text: _controller.text,
            images: [for (final photo in _photos) File(photo.path)],
            routine: _routine,
            personalRecord: _record,
          );
      ref.invalidate(socialFeedProvider);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop(true);
      messenger.showSnackBar(SnackBar(content: Text(l10n.feedComposePublished)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      _showMessage(switch (e) {
        StateError(message: 'text_too_long') => l10n.feedComposeTextTooLong,
        StateError(message: 'post_empty') => l10n.feedComposeEmptyRich,
        StateError(message: 'too_many_images') =>
          l10n.feedComposePhotosLimit(SocialFeed.maxPostPhotos),
        StateError(message: 'image_too_large') => l10n.feedComposeImageTooLarge,
        StateError(message: 'plan_required') => l10n.feedPlanRequired,
        _ => l10n.feedComposeFailed('$e'),
      });
    }
  }

  Future<bool> _confirmDiscard() async {
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.feedComposeDiscardTitle),
        content: Text(l10n.feedComposeDiscardBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.feedComposeKeepEditing),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.feedComposeDiscard, style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final profile = ref.watch(profileProvider).valueOrNull;
    final unitSystem = ref.watch(unitSystemProvider);
    final name = profile?.displayName ?? l10n.user;
    final routine = _routine;
    final record = _record;

    return PopScope(
      canPop: !_isDirty && !_submitting,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop || _submitting) return;
        final navigator = Navigator.of(context);
        if (await _confirmDiscard()) navigator.pop(false);
      },
      child: Scaffold(
        backgroundColor: AppColors.black,
        appBar: AppBar(
          backgroundColor: AppColors.black,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            tooltip: l10n.close,
            onPressed: _submitting ? null : () => Navigator.maybePop(context),
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(l10n.feedComposeTitle),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FilledButton(
                onPressed: _canPublish ? _publish : null,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(96, 40),
                  shape: const StadiumBorder(),
                ),
                child: _submitting
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      )
                    : Text(l10n.feedComposePublish),
              ),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  children: [
                    Row(
                      children: [
                        ProfileAvatar(
                          avatarUrl: profile?.avatarUrl,
                          radius: 22,
                          fallbackLetter: name,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Icon(Icons.group_rounded, size: 14, color: accent),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      l10n.feedComposeAudience,
                                      style: const TextStyle(
                                        color: AppColors.textMuted,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _controller,
                      enabled: !_submitting,
                      autofocus: widget.initialAction == null && widget.initialRoutine == null,
                      minLines: 3,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: [
                        LengthLimitingTextInputFormatter(SocialFeed.maxPostLength * 2),
                      ],
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(fontSize: 17, height: 1.4),
                      decoration: InputDecoration.collapsed(
                        hintText: l10n.feedComposeHintRich,
                        hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 17),
                      ),
                    ),
                    if (_photos.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _PhotoStrip(
                        photos: _photos,
                        enabled: !_submitting,
                        onRemove: (i) => setState(() => _photos.removeAt(i)),
                        onAdd: _photos.length < SocialFeed.maxPostPhotos ? _pickPhotos : null,
                      ),
                    ],
                    if (routine != null) ...[
                      const SizedBox(height: 16),
                      FeedRoutineAttachment(
                        routine: routine,
                        onOpen: () => FeedRoutineSheet.show(
                          context,
                          routine: routine,
                          authorName: name,
                          isOwn: true,
                        ),
                        onRemove: _submitting ? null : () => setState(() => _routine = null),
                      ),
                    ],
                    if (record != null) ...[
                      const SizedBox(height: 12),
                      FeedRecordChip(
                        record: record,
                        unitSystem: unitSystem,
                        onRemove: _submitting ? null : () => setState(() => _record = null),
                      ),
                    ],
                  ],
                ),
              ),
              _Toolbar(
                enabled: !_submitting,
                length: _length,
                photoCount: _photos.length,
                hasRoutine: routine != null,
                hasRecord: record != null,
                onPhotos: _pickPhotos,
                onCamera: _takePhoto,
                onRoutine: _pickRoutine,
                onRecord: _pickRecord,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoStrip extends StatelessWidget {
  const _PhotoStrip({
    required this.photos,
    required this.enabled,
    required this.onRemove,
    required this.onAdd,
  });

  final List<XFile> photos;
  final bool enabled;
  final ValueChanged<int> onRemove;
  final VoidCallback? onAdd;

  static const _height = 180.0;
  static const _width = _height * 4 / 5;

  @override
  Widget build(BuildContext context) {
    final accent = context.accentColor;
    if (photos.length == 1) {
      return _removable(
        context,
        index: 0,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).width * 5 / 4),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              File(photos.first.path),
              width: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: 1200,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length + (onAdd == null ? 0 : 1),
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          if (i == photos.length) {
            return Material(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                onTap: enabled ? onAdd : null,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: _width,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Icon(Icons.add_photo_alternate_outlined, color: accent, size: 28),
                ),
              ),
            );
          }
          return _removable(
            context,
            index: i,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.file(
                File(photos[i].path),
                width: _width,
                height: _height,
                fit: BoxFit.cover,
                cacheWidth: 600,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _removable(BuildContext context, {required int index, required Widget child}) {
    return Stack(
      children: [
        child,
        Positioned(
          top: 6,
          right: 6,
          child: Material(
            color: Colors.black.withValues(alpha: 0.6),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: enabled ? () => onRemove(index) : null,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.close_rounded,
                  size: 16,
                  color: Colors.white,
                  semanticLabel: context.l10n.feedComposeRemove,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({
    required this.enabled,
    required this.length,
    required this.photoCount,
    required this.hasRoutine,
    required this.hasRecord,
    required this.onPhotos,
    required this.onCamera,
    required this.onRoutine,
    required this.onRecord,
  });

  final bool enabled;
  final int length;
  final int photoCount;
  final bool hasRoutine;
  final bool hasRecord;
  final VoidCallback onPhotos;
  final VoidCallback onCamera;
  final VoidCallback onRoutine;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final canAddPhoto = enabled && photoCount < SocialFeed.maxPostPhotos;
    const max = SocialFeed.maxPostLength;
    final remaining = max - length;
    final counterColor = remaining < 0
        ? AppColors.error
        : remaining <= 20
            ? AppColors.warning
            : accent;

    Widget action(IconData icon, String label, VoidCallback? onTap, {bool active = false}) {
      return IconButton(
        tooltip: label,
        onPressed: onTap,
        icon: Icon(icon, color: onTap == null ? AppColors.textMuted : (active ? accent : null)),
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.black,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 4, 14, 4),
        child: Row(
          children: [
            action(
              Icons.photo_library_outlined,
              l10n.feedComposePhoto,
              canAddPhoto ? onPhotos : null,
              active: photoCount > 0,
            ),
            action(Icons.photo_camera_outlined, l10n.feedComposeCamera, canAddPhoto ? onCamera : null),
            action(
              Icons.fitness_center_rounded,
              l10n.feedComposeRoutine,
              enabled ? onRoutine : null,
              active: hasRoutine,
            ),
            action(
              Icons.emoji_events_outlined,
              l10n.feedComposePr,
              enabled ? onRecord : null,
              active: hasRecord,
            ),
            const Spacer(),
            if (length > 0) ...[
              if (remaining <= 50)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    '$remaining',
                    style: TextStyle(
                      color: counterColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  value: (length / max).clamp(0.0, 1.0),
                  strokeWidth: 2.5,
                  color: counterColor,
                  backgroundColor: AppColors.border,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Hoja con una lista para elegir rutina o récord.
abstract final class _PickerSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required int itemCount,
    required Widget Function(BuildContext context, int index) itemBuilder,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.7),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(top: 10),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
                  itemCount: itemCount,
                  itemBuilder: (context, index) => itemBuilder(ctx, index),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final accent = context.accentColor;
    final color = iconColor ?? accent;
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: color),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: AppColors.textMuted),
      ),
      trailing: selected ? Icon(Icons.check_circle_rounded, color: accent) : null,
    );
  }
}
