import 'dart:async';
import 'package:flutter/material.dart';
import '../l10n/l10n_extensions.dart';
import '../services/local_notification_service.dart';
import '../services/notification_settings_store.dart';
import '../services/rest_sound_service.dart';
import '../core/theme/app_accent.dart';

/// Allows external controllers (e.g. watch companion) to adjust or skip rest.
class RestTimerController {
  _RestTimerState? _state;

  void adjust(int deltaSeconds) => _state?.adjustFromController(deltaSeconds);

  void skip() => _state?.skipFromController();
}

class RestTimer extends StatefulWidget {
  final int sessionId;
  final int seconds;
  final DateTime? endsAt;
  final int? totalSeconds;
  final VoidCallback onComplete;
  final VoidCallback onSkip;
  final RestTimerController? controller;
  final void Function(DateTime endsAt, int totalSeconds)? onClockStarted;

  const RestTimer({
    super.key,
    required this.sessionId,
    required this.seconds,
    this.endsAt,
    this.totalSeconds,
    required this.onComplete,
    required this.onSkip,
    this.controller,
    this.onClockStarted,
  });

  @override
  State<RestTimer> createState() => _RestTimerState();
}

class _RestTimerState extends State<RestTimer> with WidgetsBindingObserver {
  static int? _activeSessionId;

  late DateTime _endsAt;
  late int _total;
  late int _remaining;
  Timer? _timer;
  bool _finished = false;
  bool _cancelled = false;
  bool _dismissed = false;

  void _syncRestNotification() {
    if (_finished || _cancelled) return;
    final l10n = context.l10n;
    unawaited(() async {
      await LocalNotificationService.instance.scheduleRestEnd(
        id: widget.sessionId,
        endsAt: _endsAt,
        title: l10n.restTimerAlertTitle,
        body: l10n.restTimerActiveTitle,
      );
      if (_cancelled && !_finished) {
        await LocalNotificationService.instance.cancelRestEnd(widget.sessionId);
      }
    }());
  }

  void _cancelRestNotification() {
    unawaited(LocalNotificationService.instance.cancelRestEnd(widget.sessionId));
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _activeSessionId = widget.sessionId;
    _initClock();
    widget.controller?._state = this;
    if (widget.endsAt == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        widget.onClockStarted?.call(_endsAt, _total);
        _syncRestNotification();
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _syncRestNotification();
      });
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _syncFromClock());
  }

  @override
  void didUpdateWidget(RestTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._state = null;
      widget.controller?._state = this;
    }
    final sessionChanged = oldWidget.sessionId != widget.sessionId;
    final durationChanged = oldWidget.seconds != widget.seconds;
    final resumeChanged = oldWidget.endsAt != widget.endsAt;
    if (sessionChanged || (durationChanged && widget.endsAt == null) || resumeChanged) {
      _finished = false;
      _activeSessionId = widget.sessionId;
      _initClock();
      if (widget.endsAt == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          widget.onClockStarted?.call(_endsAt, _total);
          _syncRestNotification();
        });
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _syncRestNotification();
        });
      }
    }
  }

  void _initClock() {
    final resumeAt = widget.endsAt;
    final resumeTotal = widget.totalSeconds;
    if (resumeAt != null && resumeTotal != null && resumeTotal > 0) {
      _total = resumeTotal;
      _endsAt = resumeAt;
      final remainingMs = _endsAt.difference(DateTime.now()).inMilliseconds;
      _remaining = remainingMs <= 0
          ? 0
          : ((remainingMs + 999) ~/ 1000).clamp(1, _total);
      if (_remaining <= 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) unawaited(_complete());
        });
      }
      return;
    }
    _resetClock(widget.seconds);
  }

  void adjustFromController(int delta) => _adjust(delta);

  void skipFromController() => _skip();

  void _resetClock(int seconds) {
    _total = seconds;
    _endsAt = DateTime.now().add(Duration(seconds: seconds));
    _remaining = seconds;
  }

  @override
  void dispose() {
    _cancelled = true;
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    if (widget.controller?._state == this) {
      widget.controller?._state = null;
    }
    if (_activeSessionId == widget.sessionId) {
      _activeSessionId = null;
    }
    if (!_finished) {
      _cancelRestNotification();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      if (_finished || !_endsAt.isAfter(DateTime.now())) {
        unawaited(_complete());
      } else {
        unawaited(_syncFromClock());
      }
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _syncRestNotification();
    }
  }

  void _dismissParent({required bool skipped}) {
    if (_dismissed) return;
    _dismissed = true;
    if (skipped) {
      _cancelRestNotification();
      widget.onSkip();
    } else {
      widget.onComplete();
    }
  }

  Future<void> _syncFromClock() async {
    if (_finished || _cancelled || !mounted) return;

    final remainingMs = _endsAt.difference(DateTime.now()).inMilliseconds;
    if (remainingMs <= 0) {
      await _complete();
      return;
    }

    final remaining = ((remainingMs + 999) ~/ 1000).clamp(1, _total);
    if (remaining != _remaining) {
      setState(() => _remaining = remaining);
    }
  }

  Future<void> _complete() async {
    if (_dismissed) return;

    final firstCompletion = !_finished;
    if (firstCompletion) {
      _timer?.cancel();
      _finished = true;
      if (mounted) setState(() => _remaining = 0);
    }

    try {
      if (firstCompletion && mounted) {
        final inForeground =
            WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
        final l10n = context.l10n;
        final title = l10n.restTimerAlertTitle;
        final body = l10n.rest;

        if (!await NotificationSettingsStore.restEnabled()) {
          await LocalNotificationService.instance.cancelRestEnd(widget.sessionId);
        } else if (inForeground) {
          await LocalNotificationService.instance.showRestEnd(
            id: widget.sessionId,
            title: title,
            body: body,
            audible: false,
          );
          unawaited(RestSoundService.playRestCompleteAlert());
        } else {
          await LocalNotificationService.instance.showRestEnd(
            id: widget.sessionId,
            title: title,
            body: body,
          );
        }
      }
    } catch (_) {
      // Si falla la notificación, igual cerramos el timer en pantalla.
    } finally {
      _dismissParent(skipped: false);
    }
  }

  void _adjust(int delta) {
    if (_finished || _cancelled || !mounted) return;

    _endsAt = _endsAt.add(Duration(seconds: delta));
    final remainingMs = _endsAt.difference(DateTime.now()).inMilliseconds;

    if (remainingMs <= 0) {
      unawaited(_complete());
      return;
    }

    final remaining = ((remainingMs + 999) ~/ 1000).clamp(0, 600);
    if (remaining > _total) _total = remaining;
    setState(() => _remaining = remaining);
    _syncRestNotification();
  }

  void _skip() {
    if (_cancelled) return;
    if (!_finished) {
      _timer?.cancel();
      _finished = true;
      unawaited(RestSoundService.cancelBell());
    }
    _dismissParent(skipped: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final progress = _total > 0 ? _remaining / _total : 0.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: context.accentColor.withValues(alpha: 0.12),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: 4,
              backgroundColor: Colors.white12,
              color: context.accentColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.rest, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(l10n.restRemaining(_remaining)),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.minus15s,
            onPressed: () => _adjust(-15),
            icon: const Icon(Icons.remove_circle_outline),
          ),
          IconButton(
            tooltip: l10n.plus15s,
            onPressed: () => _adjust(15),
            icon: const Icon(Icons.add_circle_outline),
          ),
          TextButton(onPressed: _skip, child: Text(l10n.skip)),
        ],
      ),
    );
  }
}
