import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/subscription/plan_upgrade.dart';
import '../../core/subscription/routine_limit_gate.dart';
import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../l10n/l10n_extensions.dart';
import '../../models/routine.dart';
import '../../providers/app_providers.dart';

/// Pide borrar rutinas cuando las nuevas no caben en el plan del usuario.
///
/// Devuelve true si ya hay espacio para [incoming] rutinas.
abstract final class RoutineCleanupDialog {
  static Future<bool> ensureRoom(
    BuildContext context,
    WidgetRef ref, {
    required int incoming,
    int freeing = 0,
  }) async {
    ref.invalidate(routineLimitStatusProvider);
    final status = await ref.read(routineLimitStatusProvider.future);
    final needed = status.used - freeing + incoming - status.limit;
    if (needed <= 0) return true;
    if (!context.mounted) return false;

    final routines = await ref.read(routinesProvider.future);
    final deletable = routines
        .where((r) => !r.isHyroxSystem && !r.isRunnerSystem && (freeing == 0 || !r.isFromWeeklyPlan))
        .toList()
      ..sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
    if (deletable.length < needed || !context.mounted) return false;

    final profile = ref.read(profileProvider).valueOrNull;
    final result = await showDialog<_CleanupResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CleanupDialog(
        routines: deletable,
        incoming: incoming,
        used: status.used,
        limit: status.limit,
        needed: needed,
        canUpgrade: PlanUpgrade.canOfferStoreUpgrade(profile),
      ),
    );
    if (result == _CleanupResult.upgrade && context.mounted) {
      await PlanUpgrade.openPlan(context);
    }
    return result == _CleanupResult.deleted;
  }
}

enum _CleanupResult { cancelled, upgrade, deleted }

class _CleanupDialog extends ConsumerStatefulWidget {
  final List<Routine> routines;
  final int incoming;
  final int used;
  final int limit;
  final int needed;
  final bool canUpgrade;

  const _CleanupDialog({
    required this.routines,
    required this.incoming,
    required this.used,
    required this.limit,
    required this.needed,
    required this.canUpgrade,
  });

  @override
  ConsumerState<_CleanupDialog> createState() => _CleanupDialogState();
}

class _CleanupDialogState extends ConsumerState<_CleanupDialog> {
  final Set<String> _selected = {};
  bool _deleting = false;
  String? _error;

  Future<void> _delete() async {
    setState(() {
      _deleting = true;
      _error = null;
    });
    final service = ref.read(routineServiceProvider);
    Object? failure;
    try {
      for (final id in _selected.toList()) {
        await service.deleteRoutine(id);
        _selected.remove(id);
      }
    } catch (e) {
      failure = e;
    }
    if (!mounted) return;
    ref.invalidate(routinesProvider);
    ref.invalidate(routineLimitStatusProvider);
    ref.invalidate(friendFavoriteRoutinesProvider);
    if (failure == null) {
      Navigator.of(context).pop(_CleanupResult.deleted);
      return;
    }
    setState(() {
      _deleting = false;
      _error = context.l10n.errorGeneric('$failure');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final accent = context.accentColor;
    final enough = _selected.length >= widget.needed;

    return AlertDialog(
      title: Text(l10n.routineCleanupTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.routineCleanupBody(widget.incoming, widget.used, widget.limit, widget.needed),
              style: const TextStyle(height: 1.4),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.routineCleanupSelected(_selected.length, widget.needed),
              style: TextStyle(
                color: enough ? accent : AppColors.textMuted,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final routine in widget.routines)
                    CheckboxListTile(
                      value: _selected.contains(routine.id),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: AppColors.error,
                      title: Text(
                        l10n.routineDisplayName(routine),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        l10n.exercisesInRoutine(routine.exercises.length),
                        style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                      ),
                      onChanged: _deleting
                          ? null
                          : (checked) => setState(() {
                                if (checked ?? false) {
                                  _selected.add(routine.id);
                                } else {
                                  _selected.remove(routine.id);
                                }
                              }),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? l10n.routineCleanupWarning,
              style: TextStyle(
                color: _error != null ? AppColors.error : AppColors.textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _deleting ? null : () => Navigator.of(context).pop(_CleanupResult.cancelled),
          child: Text(l10n.cancel),
        ),
        if (widget.canUpgrade)
          TextButton(
            onPressed: _deleting ? null : () => Navigator.of(context).pop(_CleanupResult.upgrade),
            child: Text(l10n.subscriptionSeePlans),
          ),
        FilledButton(
          onPressed: enough && !_deleting ? _delete : null,
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          child: _deleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(l10n.routineCleanupConfirm(_selected.length)),
        ),
      ],
    );
  }
}
