import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  bool _unavailable = false;
  File? _shot;

  bool get _canSwitch => _front != null && _back != null;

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
    if (_capturing || _opening || !_canSwitch || _shot != null) return;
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

  Future<void> _capture() async {
    final controller = _controller;
    if (_capturing || controller == null || !controller.value.isInitialized) return;
    setState(() => _capturing = true);
    try {
      final shot = await controller.takePicture();
      final cropped = await compute(
        prepareWorkoutFinishPhoto,
        (await File(shot.path).readAsBytes(), _mirrorPreview),
      );
      final file = File('${shot.path}.jpg');
      await file.writeAsBytes(cropped, flush: true);
      try {
        await controller.pausePreview();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _shot = file;
        _capturing = false;
      });
    } catch (_) {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _retake() async {
    final shot = _shot;
    setState(() => _shot = null);
    try {
      await _controller?.resumePreview();
    } catch (_) {}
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
    if (_capturing) return;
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
      canPop: !_capturing && shot == null,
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
                              onPressed: _capturing ? null : _skip,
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
                                      capturing: _capturing,
                                      captureLabel: l10n.workoutFinishPhotoCapture,
                                      switchLabel: l10n.workoutFinishPhotoSwitchCamera,
                                      canSwitch: _canSwitch,
                                      onCapture: _capture,
                                      onSwitch: _toggleCamera,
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
    required this.capturing,
    required this.captureLabel,
    required this.switchLabel,
    required this.canSwitch,
    required this.onCapture,
    required this.onSwitch,
  });

  final bool capturing;
  final String captureLabel;
  final String switchLabel;
  final bool canSwitch;
  final VoidCallback onCapture;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: SizedBox.shrink()),
        Semantics(
          button: true,
          label: captureLabel,
          child: GestureDetector(
            onTap: capturing ? null : onCapture,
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
                  onPressed: capturing ? null : onSwitch,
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
