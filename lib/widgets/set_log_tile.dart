import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/exercise_load.dart';
import '../core/utils/gym_weight.dart';
import '../core/utils/gym_weight_input_formatter.dart';
import '../core/utils/rir_weight_adjustment.dart';
import '../core/utils/unit_converter.dart';
import '../l10n/l10n_extensions.dart';
import '../models/exercise_logging.dart';
import '../models/workout.dart';
import '../core/theme/app_accent.dart';

class SetLogTile extends StatefulWidget {
  final WorkoutSet set;
  final String unitSystem;
  final String exerciseName;
  final bool? perArmWeight;
  final bool? weightOptional;
  final ExerciseLoadMode? loadMode;
  final bool useLegLabel;
  final double? bodyWeightKg;
  final bool isLast;
  final bool isSaving;
  final bool requestFocus;
  final void Function(WorkoutSet set) onChanged;
  final ValueChanged<WorkoutSetType>? onSetTypeChanged;
  final VoidCallback? onDelete;
  final VoidCallback? onFocusHandled;
  final void Function(String message)? onValidationError;
  final Key? setTypeAnchorKey;

  const SetLogTile({
    super.key,
    required this.set,
    required this.unitSystem,
    required this.exerciseName,
    this.perArmWeight,
    this.weightOptional,
    this.loadMode,
    this.useLegLabel = false,
    this.bodyWeightKg,
    this.isLast = true,
    this.isSaving = false,
    this.requestFocus = false,
    required this.onChanged,
    this.onSetTypeChanged,
    this.onDelete,
    this.onFocusHandled,
    this.onValidationError,
    this.setTypeAnchorKey,
  });

  @override
  State<SetLogTile> createState() => _SetLogTileState();
}

class _SetLogTileState extends State<SetLogTile> {
  late TextEditingController _weightController;
  late TextEditingController _repsController;
  late TextEditingController _distanceController;
  late FocusNode _weightFocusNode;
  late String _lastUnitSystem;
  bool _editing = false;

  bool get _fieldsEnabled => !widget.set.completed || _editing;

  bool get _weightIsOptional =>
      widget.weightOptional == true ||
      widget.loadMode == ExerciseLoadMode.bodyweight ||
      widget.loadMode == ExerciseLoadMode.assistedBodyweight ||
      ExerciseLoad.isAssistedExercise(
        widget.exerciseName,
        loadMode: widget.loadMode,
      );

  bool get _isLoadedDistance => widget.loadMode == ExerciseLoadMode.loadedDistance;

  @override
  void initState() {
    super.initState();
    _lastUnitSystem = widget.unitSystem;
    _weightFocusNode = FocusNode();
    _repsController = TextEditingController(text: widget.set.reps.toString());
    _distanceController = TextEditingController(
      text: widget.set.distanceMeters != null && widget.set.distanceMeters! > 0
          ? widget.set.distanceMeters!.round().toString()
          : '',
    );
    _weightController = TextEditingController();
    _syncWeightField();
    _maybeRequestFocus();
  }

  void _maybeRequestFocus() {
    if (!widget.requestFocus || widget.set.completed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.set.completed) return;
      _weightFocusNode.requestFocus();
      widget.onFocusHandled?.call();
    });
  }

  void _syncWeightField() {
    if (widget.set.weight != null) {
      _weightController.text =
          GymWeight.formatDisplay(widget.set.weight!, widget.unitSystem);
    } else if (_weightController.text.isEmpty) {
      _weightController.text = '';
    }
  }

  @override
  void didUpdateWidget(SetLogTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.unitSystem != widget.unitSystem) {
      final parsed = double.tryParse(_weightController.text.replaceAll(',', '.'));
      if (parsed != null && _fieldsEnabled) {
        final kg = UnitConverter.displayToKg(parsed, _lastUnitSystem);
        _weightController.text = GymWeight.formatDisplay(kg, widget.unitSystem);
      } else {
        _syncWeightField();
      }
      _lastUnitSystem = widget.unitSystem;
    } else if (oldWidget.set.weight != widget.set.weight ||
        oldWidget.set.completed != widget.set.completed) {
      if (!_editing) _syncWeightField();
      if (widget.set.completed) _editing = false;
    }
    if (oldWidget.set.reps != widget.set.reps && !_editing && !_isLoadedDistance) {
      _repsController.text = widget.set.reps.toString();
    }
    if ((oldWidget.set.distanceMeters != widget.set.distanceMeters ||
            oldWidget.set.completed != widget.set.completed) &&
        !_editing &&
        _isLoadedDistance) {
      _distanceController.text = widget.set.distanceMeters != null &&
              widget.set.distanceMeters! > 0
          ? widget.set.distanceMeters!.round().toString()
          : '';
    }
    if (widget.requestFocus && !oldWidget.requestFocus) {
      _maybeRequestFocus();
    }
  }

  @override
  void dispose() {
    _weightFocusNode.dispose();
    _weightController.dispose();
    _repsController.dispose();
    _distanceController.dispose();
    super.dispose();
  }

  double? _parsedWeightKg() {
    final parsed = double.tryParse(_weightController.text.replaceAll(',', '.'));
    if (parsed == null) return null;
    if (_weightIsOptional) {
      if (parsed < 0) return null;
      if (parsed == 0) return 0;
    } else if (parsed <= 0) {
      return null;
    }
    return GymWeight.displayToSnappedKg(parsed, widget.unitSystem);
  }

  double? _parsedDistanceMeters() {
    final parsed = double.tryParse(_distanceController.text.replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) return null;
    return parsed;
  }

  WorkoutSet _buildSet({bool? completed}) {
    if (_isLoadedDistance) {
      return widget.set.copyWith(
        weight: _parsedWeightKg() ?? (_weightIsOptional ? 0.0 : null),
        distanceMeters: _parsedDistanceMeters(),
        reps: 0,
        completed: completed ?? widget.set.completed,
      );
    }
    return widget.set.copyWith(
      weight: _parsedWeightKg() ?? (_weightIsOptional ? 0.0 : null),
      reps: int.tryParse(_repsController.text) ?? widget.set.reps,
      completed: completed ?? widget.set.completed,
    );
  }

  bool _validateForComplete() {
    final l10n = context.l10n;
    if (!_weightIsOptional && _parsedWeightKg() == null) {
      widget.onValidationError?.call(l10n.weightRequired);
      return false;
    }
    if (_isLoadedDistance) {
      if (_parsedDistanceMeters() == null) {
        widget.onValidationError?.call(l10n.distanceRequired);
        return false;
      }
      return true;
    }
    final reps = int.tryParse(_repsController.text);
    if (reps == null || reps <= 0) {
      widget.onValidationError?.call(l10n.repsRequired);
      return false;
    }
    return true;
  }

  void _submit({bool markCompleted = true}) {
    if (markCompleted && !_validateForComplete()) return;
    final kg = _parsedWeightKg();
    if (kg != null) {
      _weightController.text = GymWeight.formatDisplay(kg, widget.unitSystem);
    }
    widget.onChanged(_buildSet(completed: markCompleted ? true : widget.set.completed));
    setState(() => _editing = false);
  }

  InputDecoration _fieldDecoration({
    required String label,
    bool emphasize = false,
  }) {
    return InputDecoration(
      labelText: label,
      isDense: true,
      filled: true,
      fillColor: emphasize
          ? AppColors.cardElevated
          : (_fieldsEnabled ? AppColors.card : AppColors.card.withValues(alpha: 0.6)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: emphasize ? context.accentColor.withValues(alpha: 0.6) : AppColors.border,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: context.accentColor, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
      ),
    );
  }

  Widget _buildTile(BuildContext context) {
    final l10n = context.l10n;
    final unitLabel = UnitConverter.massLabel(widget.unitSystem);
    final weightLabel = ExerciseLoad.weightLabel(
      unitLabel,
      widget.exerciseName,
      perArmWeight: widget.perArmWeight,
      weightOptional: _weightIsOptional,
      loadMode: widget.loadMode,
      additionalSuffix: l10n.weightAdditionalSuffix,
      perArmSuffix: l10n.weightPerArmSuffix,
      perLegSuffix: l10n.weightPerLegSuffix,
      useLegLabel: widget.useLegLabel,
    );
    final parsedKg = _parsedWeightKg();
    final effectiveKg = ExerciseLoad.effectiveWeightKg(
      widget.set.copyWith(weight: parsedKg),
      exerciseName: widget.exerciseName,
      loadMode: widget.loadMode,
      bodyWeightKg: widget.bodyWeightKg,
    );
    final showEffectiveLabel = effectiveKg != null &&
        effectiveKg > 0 &&
        (parsedKg == null || (effectiveKg - parsedKg).abs() > 0.01);
    final effectiveLabel = showEffectiveLabel
        ? l10n.effectiveWeightLabel(
            UnitConverter.formatGymMass(effectiveKg, widget.unitSystem),
          )
        : null;
    final reserveEffectiveSlot = widget.loadMode == ExerciseLoadMode.bodyweight ||
        _weightIsOptional;
    final isDone = widget.set.completed && !_editing;
    final isActive = _fieldsEnabled && !isDone;
    final rirLabel = widget.set.completed && widget.set.rir != null
        ? l10n.setRirCaption(RirWeightAdjustment.formatLabel(widget.set.rir!))
        : null;
    final setType = widget.set.setType;
    final typeColor = switch (setType) {
      WorkoutSetType.warmup => AppColors.warning,
      WorkoutSetType.dropset => const Color(0xFF9B6DFF),
      WorkoutSetType.failure => AppColors.error,
      WorkoutSetType.normal => context.accentColor,
    };
    final typeBadgeText = switch (setType) {
      WorkoutSetType.warmup => 'W',
      WorkoutSetType.dropset => 'D',
      WorkoutSetType.failure => 'F',
      WorkoutSetType.normal => '${widget.set.setNumber}',
    };

    return Opacity(
      opacity: isDone ? 0.72 : 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 36,
              child: Column(
                children: [
                  GestureDetector(
                    key: widget.setTypeAnchorKey,
                    onTap: (!isDone && widget.onSetTypeChanged != null)
                        ? () => widget.onSetTypeChanged!(setType.next())
                        : null,
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone
                            ? typeColor.withValues(alpha: 0.2)
                            : setType != WorkoutSetType.normal
                                ? typeColor.withValues(alpha: 0.16)
                                : (isActive
                                    ? AppColors.cardElevated
                                    : AppColors.card),
                        border: Border.all(
                          color: setType != WorkoutSetType.normal
                              ? typeColor
                              : (isDone || isActive
                                  ? context.accentColor
                                  : AppColors.border),
                          width: isActive || setType != WorkoutSetType.normal
                              ? 2
                              : 1,
                        ),
                      ),
                      child: isDone && setType == WorkoutSetType.normal
                          ? Icon(Icons.check, size: 16, color: context.accentColor)
                          : Text(
                              typeBadgeText,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: setType != WorkoutSetType.normal
                                    ? typeColor
                                    : (isActive
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted),
                              ),
                            ),
                    ),
                  ),
                  if (!widget.isLast)
                    Container(
                      width: 2,
                      height: rirLabel != null ? 72 : 56,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: AppColors.border,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextField(
                            controller: _weightController,
                            focusNode: _weightFocusNode,
                            enabled: _fieldsEnabled,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            textInputAction: TextInputAction.done,
                            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                            onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                            scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
                            inputFormatters: [
                              GymWeightInputFormatter(unitSystem: widget.unitSystem),
                            ],
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                            decoration: _fieldDecoration(
                              label: weightLabel,
                              emphasize: isActive,
                            ),
                          ),
                          if (reserveEffectiveSlot)
                            SizedBox(
                              height: 18,
                              child: effectiveLabel != null
                                  ? Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        effectiveLabel,
                                        style: const TextStyle(
                                          color: AppColors.textMuted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _isLoadedDistance
                          ? TextField(
                              controller: _distanceController,
                              enabled: _fieldsEnabled,
                              keyboardType:
                                  const TextInputType.numberWithOptions(decimal: true),
                              textInputAction: TextInputAction.done,
                              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                              onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              decoration: _fieldDecoration(
                                label: l10n.distanceMetersLabel,
                                emphasize: isActive,
                              ),
                            )
                          : TextField(
                              controller: _repsController,
                              enabled: _fieldsEnabled,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                              onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                              scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 160),
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              decoration: _fieldDecoration(
                                label: l10n.reps,
                                emphasize: isActive,
                              ),
                            ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 48,
                      child: isDone
                          ? IconButton(
                              tooltip: l10n.edit,
                              onPressed: () => setState(() => _editing = true),
                              icon: Icon(Icons.edit_outlined, size: 22),
                            )
                          : FilledButton(
                              onPressed: widget.isSaving ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: context.accentColor,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                minimumSize: const Size(72, 48),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: widget.isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : Text(l10n.done),
                            ),
                    ),
                  ],
                    ),
                    if (rirLabel != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, left: 2),
                        child: Text(
                          rirLabel,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tile = _buildTile(context);
    if (widget.onDelete == null) return tile;

    return Dismissible(
      key: ValueKey('dismiss-${widget.set.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 4),
        decoration: BoxDecoration(
          color: AppColors.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      onDismissed: (_) => widget.onDelete?.call(),
      child: tile,
    );
  }
}
