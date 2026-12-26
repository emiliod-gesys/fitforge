import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/center_aspect_crop.dart';
import '../../l10n/l10n_extensions.dart';

/// Foto al terminar un entreno. Devuelve el archivo o null si se omite.
class WorkoutFinishPhotoScreen extends StatefulWidget {
  const WorkoutFinishPhotoScreen({super.key});

  static Future<File?> show(BuildContext context) {
    return Navigator.of(context).push<File>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const WorkoutFinishPhotoScreen(),
      ),
    );
  }

  @override
  State<WorkoutFinishPhotoScreen> createState() => _WorkoutFinishPhotoScreenState();
}

class _WorkoutFinishPhotoScreenState extends State<WorkoutFinishPhotoScreen> {
  CameraController? _controller;
  CameraDescription? _front;
  CameraDescription? _back;
  CameraDescription? _active;
  int _mountGeneration = 0;
  bool _mirrorPreview = false;
  bool _opening = true;
  bool _capturing = false;
  bool _pickingGallery = false;
  bool _unavailable = false;
  File? _shot;
  final _picker = ImagePicker();

  bool get _canSwitch => _front != null && _back != null;
  bool get _busy => _capturing || _pickingGallery;

  @override
  void initState() {
    super.initState();
    _openCamera();
  }

  Future<void> _openCamera() async {
    try {
      final cameras = await availableCameras();
      for (final camera in cameras) {
        if (camera.lensDirection == CameraLensDirection.front && _front == null) {
          _front = camera;
        } else if (camera.lensDirection == CameraLensDirection.back && _back == null) {
          _back = camera;
        }
      }
      final initial = _front ?? _back ?? (cameras.isEmpty ? null : cameras.first);
      if (initial == null) {
        if (mounted) {
          setState(() {
            _opening = false;
            _unavailable = true;
          });
        }
        return;
      }
      await _mountCamera(initial);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _opening = false;
        _unavailable = true;
      });
    }
  }

  Future<void> _toggleCamera() async {
    if (_busy || _opening || !_canSwitch || _shot != null) return;
    final next = _active?.lensDirection == CameraLensDirection.front ? _back : _front;
    if (next == null) return;
    await _mountCamera(next);
  }

  Future<void> _mountCamera(CameraDescription description) async {
    final generation = ++_mountGeneration;
    final previous = _controller;
    _controller = null;
    if (mounted) setState(() => _opening = true);
    await previous?.dispose();
    if (!mounted || generation != _mountGeneration) return;

    // 1080p comes out 16:9, which is the story itself once held upright.
    CameraController? controller;
    for (final preset in const [
      ResolutionPreset.veryHigh,
      ResolutionPreset.high,
      ResolutionPreset.medium,
    ]) {
      final candidate = CameraController(
        description,
        preset,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      try {
        await candidate.initialize();
        controller = candidate;
        break;
      } catch (_) {
        await candidate.dispose();
      }
      if (!mounted || generation != _mountGeneration) return;
    }

    if (controller == null) {
      if (!mounted || generation != _mountGeneration) return;
      setState(() {
        _opening = false;
        _unavailable = true;
      });
      return;
    }

    try {
      await controller.lockCaptureOrientation(DeviceOrientation.portraitUp);
    } catch (_) {}
    final front = description.lensDirection == CameraLensDirection.front;
    // iOS lights the whole screen as a selfie flash while the mode stays on auto.
    if (front) {
      try {
        await controller.setFlashMode(FlashMode.off);
      } catch (_) {}
    }
    if (!mounted || generation != _mountGeneration) {
      await controller.dispose();
      return;
    }
    setState(() {
      _controller = controller;
      _active = description;
      _mirrorPreview = front;
      _opening = false;
      _unavailable = false;
    });
  }

  Future<File> _storeFinishPhoto(Uint8List bytes, {required bool mirror}) async {
    final cropped = await compute(
      prepareWorkoutFinishPhoto,
      (bytes, mirror),
    );
    final file = File(
      '${Directory.systemTemp.path}/forgen_finish_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await file.writeAsBytes(cropped, flush: true);
    return file;
  }

  Future<void> _pausePreview() async {
    try {
      await _controller?.pausePreview();
    } catch (_) {}
  }

  Future<void> _resumePreview() async {
    try {
      await _controller?.resumePreview();
    } catch (_) {}
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (_busy || controller == null || !controller.value.isInitialized) return;
    setState(() => _capturing = true);
    try {
      final shot = await controller.takePicture();
      final file = await _storeFinishPhoto(
        await File(shot.path).readAsBytes(),
        mirror: _mirrorPreview,
      );
      await _pausePreview();
      if (!mounted) return;
      setState(() {
        _shot = file;
        _capturing = false;
      });
    } catch (_) {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    if (_busy || _shot != null) return;
    setState(() => _pickingGallery = true);
    await _pausePreview();
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 92,
      );
      if (picked == null) {
        await _resumePreview();
        if (mounted) setState(() => _pickingGallery = false);
        return;
      }
      final file = await _storeFinishPhoto(
        await File(picked.path).readAsBytes(),
        mirror: false,
      );
      if (!mounted) return;
      setState(() {
        _shot = file;
        _pickingGallery = false;
      });
    } catch (_) {
      await _resumePreview();
      if (mounted) setState(() => _pickingGallery = false);
    }
  }

  Future<void> _retake() async {
    final shot = _shot;
    setState(() => _shot = null);
    await _resumePreview();
    try {
      await shot?.delete();
    } catch (_) {}
  }

  void _usePhoto() {
    final shot = _shot;
    if (shot == null) return;
    Navigator.of(context).pop(shot);
  }

  void _skip() {
    if (_busy) return;
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = _controller;
    final ready = controller != null && controller.value.isInitialized && !_unavailable;
    final shot = _shot;

    final Widget frame;
    if (shot != null) {
      frame = Image.file(shot, fit: BoxFit.cover, gaplessPlayback: true);
    } else if (_opening) {
      frame = const Center(child: CircularProgressIndicator(color: Colors.white));
    } else if (!ready) {
      frame = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.workoutFinishPhotoUnavailable,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, height: 1.4),
          ),
        ),
      );
    } else {
      frame = _CoverCameraPreview(controller: controller);
    }

    return PopScope(
      canPop: !_busy && shot == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _shot != null) _retake();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Center(
            child: AspectRatio(
              aspectRatio: workoutFinishPhotoAspectRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: AppColors.card),
                    frame,
                    if (shot == null)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: _EdgeShade(
                          top: true,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _busy ? null : _skip,
                              child: Text(
                                l10n.workoutFinishPhotoSkip,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _EdgeShade(
                        top: false,
                        child: SizedBox(
                          height: 120,
                          child: shot != null
                              ? _ReviewActions(
                                  retakeLabel: l10n.workoutFinishPhotoRetake,
                                  useLabel: l10n.workoutFinishPhotoUse,
                                  onRetake: _retake,
                                  onUse: _usePhoto,
                                )
                              : ready
                                  ? _ShutterRow(
                                      busy: _busy,
                                      capturing: _capturing,
                                      captureLabel: l10n.workoutFinishPhotoCapture,
                                      galleryLabel: l10n.workoutFinishPhotoGallery,
                                      switchLabel: l10n.workoutFinishPhotoSwitchCamera,
                                      canSwitch: _canSwitch,
                                      onCapture: _capture,
                                      onGallery: _pickFromGallery,
                                      onSwitch: _toggleCamera,
                                    )
                                  : !_opening
                                      ? _GalleryOnlyAction(
                                          busy: _busy,
                                          label: l10n.workoutFinishPhotoGallery,
                                          onGallery: _pickFromGallery,
                                        )
                                      : const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Llena el marco 9:16 con la cámara, recortando lo que sobra por igual a cada lado.
class _CoverCameraPreview extends StatelessWidget {
  const _CoverCameraPreview({required this.controller});

  final CameraController controller;

  double get _displayedAspect {
    final raw = controller.value.aspectRatio;
    if (raw <= 0) return 9 / 16;
    final orientation = controller.value.previewPauseOrientation ??
        controller.value.lockedCaptureOrientation ??
        controller.value.deviceOrientation;
    final landscape = orientation == DeviceOrientation.landscapeLeft ||
        orientation == DeviceOrientation.landscapeRight;
    return landscape ? raw : 1 / raw;
  }

  @override
  Widget build(BuildContext context) {
    final aspect = _displayedAspect;
    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: 1000 * aspect,
          height: 1000,
          child: CameraPreview(controller),
        ),
      ),
    );
  }
}

class _EdgeShade extends StatelessWidget {
  const _EdgeShade({required this.top, required this.child});

  final bool top;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: top ? Alignment.topCenter : Alignment.bottomCenter,
          end: top ? Alignment.bottomCenter : Alignment.topCenter,
          colors: const [Color(0x8C000000), Color(0x00000000)],
        ),
      ),
      child: child,
    );
  }
}

class _ShutterRow extends StatelessWidget {
  const _ShutterRow({
    required this.busy,
    required this.capturing,
    required this.captureLabel,
    required this.galleryLabel,
    required this.switchLabel,
    required this.canSwitch,
    required this.onCapture,
    required this.onGallery,
    required this.onSwitch,
  });

  final bool busy;
  final bool capturing;
  final String captureLabel;
  final String galleryLabel;
  final String switchLabel;
  final bool canSwitch;
  final VoidCallback onCapture;
  final VoidCallback onGallery;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: IconButton(
            onPressed: busy ? null : onGallery,
            tooltip: galleryLabel,
            icon: const Icon(
              Icons.photo_library_outlined,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
        Semantics(
          button: true,
          label: captureLabel,
          child: GestureDetector(
            onTap: busy ? null : onCapture,
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
              ),
              alignment: Alignment.center,
              child: capturing
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),
        ),
        Expanded(
          child: canSwitch
              ? IconButton(
                  onPressed: busy ? null : onSwitch,
                  tooltip: switchLabel,
                  icon: const Icon(
                    Icons.cameraswitch_outlined,
                    color: Colors.white,
                    size: 32,
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _GalleryOnlyAction extends StatelessWidget {
  const _GalleryOnlyAction({
    required this.busy,
    required this.label,
    required this.onGallery,
  });

  final bool busy;
  final String label;
  final VoidCallback onGallery;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FilledButton.icon(
        onPressed: busy ? null : onGallery,
        icon: busy
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.photo_library_outlined),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.cobalt,
          foregroundColor: Colors.white,
          minimumSize: const Size(220, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),
    );
  }
}

class _ReviewActions extends StatelessWidget {
  const _ReviewActions({
    required this.retakeLabel,
    required this.useLabel,
    required this.onRetake,
    required this.onUse,
  });

  final String retakeLabel;
  final String useLabel;
  final VoidCallback onRetake;
  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onRetake,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(retakeLabel),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white, width: 1.5),
                backgroundColor: const Color(0x33000000),
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton.icon(
              onPressed: onUse,
              icon: const Icon(Icons.check_rounded),
              label: Text(useLabel),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.cobalt,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
