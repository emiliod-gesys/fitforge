import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/nutrition/barcode_product_review.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n_extensions.dart';
import '../../providers/app_providers.dart';
import '../../services/barcode_product_service.dart';
import '../../widgets/fitforge_app_bar.dart';

class BarcodeProductRegisterScreen extends ConsumerStatefulWidget {
  final String barcode;

  const BarcodeProductRegisterScreen({super.key, required this.barcode});

  static Future<bool> offer(BuildContext context, AppLocalizations l10n) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.foodBarcodeNotFound),
        content: Text(l10n.foodBarcodeRegisterOffer),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.foodBarcodeRegisterAction),
          ),
        ],
      ),
    ).then((value) => value ?? false);
  }

  @override
  ConsumerState<BarcodeProductRegisterScreen> createState() =>
      _BarcodeProductRegisterScreenState();
}

class _BarcodeProductRegisterScreenState
    extends ConsumerState<BarcodeProductRegisterScreen> {
  final _picker = ImagePicker();
  Uint8List? _nutrition;
  Uint8List? _front;
  bool _saving = false;

  @override
  void dispose() {
    _nutrition = null;
    _front = null;
    super.dispose();
  }

  Future<void> _takePhoto({required bool nutrition}) async {
    final image = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1280,
      maxHeight: 1280,
      imageQuality: 82,
    );
    if (image == null || !mounted) return;
    final bytes = await image.readAsBytes();
    if (!mounted) return;
    setState(() {
      if (nutrition) {
        _nutrition = bytes;
      } else {
        _front = bytes;
      }
    });
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final nutrition = _nutrition;
    final front = _front;
    if (nutrition == null || front == null) {
      _message(l10n.foodBarcodeRegisterMissing);
      return;
    }
    setState(() => _saving = true);
    try {
      final profile = await ref.read(profileProvider.future);
      final food = await ref.read(barcodeProductServiceProvider).register(
            barcode: widget.barcode,
            nutritionPhoto: nutrition,
            frontPhoto: front,
            profile: profile,
          );
      if (!mounted) return;
      Navigator.pop(context, food);
    } on BarcodeProductException catch (error) {
      if (mounted) _message(_rejectionText(l10n, error.rejection));
    } catch (error) {
      if (mounted) _message(_serverText(l10n, error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _rejectionText(AppLocalizations l10n, BarcodeProductRejection reason) {
    return switch (reason) {
      BarcodeProductRejection.obscene => l10n.foodBarcodeRegisterRejected,
      BarcodeProductRejection.nameMismatch =>
        l10n.foodBarcodeRegisterNameMismatch,
      BarcodeProductRejection.unreadableFront =>
        l10n.foodBarcodeRegisterFrontUnread,
      BarcodeProductRejection.unreadableLabel ||
      BarcodeProductRejection.invalidName =>
        l10n.foodBarcodeRegisterUnreadable,
    };
  }

  String _serverText(AppLocalizations l10n, Object error) {
    final raw = error is PostgrestException ? error.message : '$error';
    if (raw.contains('barcode_product_obscene')) {
      return l10n.foodBarcodeRegisterRejected;
    }
    if (raw.contains('barcode_product_name_mismatch')) {
      return l10n.foodBarcodeRegisterNameMismatch;
    }
    if (raw.contains('barcode_product_requires_plan')) {
      return l10n.featureGymratPlansOnly;
    }
    if (raw.contains('barcode_product_unreadable') ||
        raw.contains('barcode_product_invalid')) {
      return l10n.foodBarcodeRegisterUnreadable;
    }
    return l10n.foodBarcodeRegisterFailed;
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: FitForgeAppBar(title: l10n.foodBarcodeRegisterTitle),
      body: ListView(
        padding: AppTokens.pagePaddingWithBottomInset(context),
        children: [
          Text(
            l10n.foodBarcodeRegisterHint,
            style: const TextStyle(
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.barcode,
            style: TextStyle(
              color: context.accentColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          _PhotoTile(
            title: l10n.foodBarcodeRegisterNutrition,
            bytes: _nutrition,
            enabled: !_saving,
            onTake: () => _takePhoto(nutrition: true),
          ),
          const SizedBox(height: 12),
          _PhotoTile(
            title: l10n.foodBarcodeRegisterFront,
            bytes: _front,
            enabled: !_saving,
            onTake: () => _takePhoto(nutrition: false),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? Text(l10n.foodBarcodeRegisterReading)
                : Text(l10n.foodBarcodeRegisterAction),
          ),
        ],
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final String title;
  final Uint8List? bytes;
  final bool enabled;
  final VoidCallback onTake;

  const _PhotoTile({
    required this.title,
    required this.bytes,
    required this.enabled,
    required this.onTake,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (bytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(bytes!, height: 140, fit: BoxFit.cover),
            ),
          if (bytes != null) const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: enabled ? onTake : null,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(
              bytes == null
                  ? l10n.foodBarcodePhotoAction
                  : l10n.foodBarcodeRegisterRetake,
            ),
          ),
        ],
      ),
    );
  }
}
