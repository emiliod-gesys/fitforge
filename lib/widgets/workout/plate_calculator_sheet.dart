import 'package:flutter/material.dart';

import '../../core/theme/app_accent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/unit_converter.dart';
import '../../models/exercise.dart';

/// Dónde se cargan los discos. La barra olímpica tiene pesos fijos;
/// la Smith y la máquina de discos traen un peso inicial etiquetado.
enum PlateCarrier { barbell, machine }

abstract final class PlateCarrierResolver {
  static PlateCarrier? resolve({
    required String exerciseId,
    required String exerciseName,
    required Iterable<Exercise> catalog,
  }) {
    final exercise = _find(exerciseId, exerciseName, catalog);
    final name = _normalize(exercise?.name ?? exerciseName);
    final equipment = (exercise?.equipment ?? const <String>[])
        .map(_normalize)
        .toList();

    if (_isSmith(name, equipment)) return PlateCarrier.machine;
    if (_isBarbell(name, equipment)) return PlateCarrier.barbell;
    if (_isPlateMachine(name, equipment)) return PlateCarrier.machine;
    return null;
  }

  static Exercise? _find(
    String exerciseId,
    String exerciseName,
    Iterable<Exercise> catalog,
  ) {
    for (final exercise in catalog) {
      if (exercise.id == exerciseId) return exercise;
    }
    for (final exercise in catalog) {
      if (exercise.matchesName(exerciseName)) return exercise;
    }
    return null;
  }

  static bool _isSmith(String name, List<String> equipment) {
    return name.contains('smith') || equipment.any((item) => item.contains('smith'));
  }

  static bool _isBarbell(String name, List<String> equipment) {
    if (_gear(equipment, const ['mancuerna', 'dumbbell', 'kettlebell', 'polea', 'cable'])) {
      return false;
    }
    if (_gear(equipment, const ['barra', 'barbell', 'ez', 'trap bar', 'hex bar'])) {
      return true;
    }
    if (equipment.isNotEmpty) return false;
    return _has(name, const ['barra', 'barbell', 'ez bar']) &&
        !_has(name, const ['mancuerna', 'dumbbell', 'maquina', 'machine', 'polea', 'cable']);
  }

  static bool _isPlateMachine(String name, List<String> equipment) {
    if (_gear(equipment, const ['mancuerna', 'dumbbell', 'polea', 'cable', 'peso corporal', 'bodyweight'])) {
      return false;
    }
    final machine = _gear(equipment, const ['maquina', 'machine', 'trineo', 'sled']) ||
        _has(name, const ['maquina', 'machine', 'trineo', 'sled']);
    if (!machine) return false;
    return _has(name, const [
      'disco',
      'plate loaded',
      'hack',
      'prensa',
      'leg press',
      'trineo',
      'sled',
      't-bar',
      't bar',
      'landmine',
      'mina terrestre',
    ]);
  }

  static bool _gear(List<String> equipment, List<String> terms) {
    for (final item in equipment) {
      if (_has(item, terms)) return true;
    }
    return false;
  }

  static bool _has(String value, List<String> terms) {
    for (final term in terms) {
      if (value.contains(_normalize(term))) return true;
    }
    return false;
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n');
  }
}

class PlateBreakdown {
  final double barWeight;
  final List<double> platesPerSide;
  final double achievedTotal;
  final double remainder;

  const PlateBreakdown({
    required this.barWeight,
    required this.platesPerSide,
    required this.achievedTotal,
    required this.remainder,
  });

  static const _kgPlates = <double>[25, 20, 15, 10, 5, 2.5, 1.25];
  static const _lbPlates = <double>[45, 35, 25, 10, 5, 2.5];

  static PlateBreakdown compute({
    required double targetTotal,
    required double barWeight,
    required bool isLb,
  }) {
    if (targetTotal <= barWeight) {
      return PlateBreakdown(
        barWeight: barWeight,
        platesPerSide: const [],
        achievedTotal: barWeight,
        remainder: 0,
      );
    }
    final available = isLb ? _lbPlates : _kgPlates;
    var sideRemaining = (targetTotal - barWeight) / 2.0;
    final chosen = <double>[];

    for (final plate in available) {
      while (sideRemaining + 0.001 >= plate && chosen.length < 10) {
        chosen.add(plate);
        sideRemaining -= plate;
      }
    }
    final sideSum = chosen.fold<double>(0, (s, p) => s + p);
    final achieved = barWeight + sideSum * 2;
    return PlateBreakdown(
      barWeight: barWeight,
      platesPerSide: chosen,
      achievedTotal: achieved,
      remainder: (targetTotal - achieved).abs(),
    );
  }
}

/// Calculadora visual de discos por lado de la barra (kg y lb).
class PlateCalculatorSheet extends StatefulWidget {
  final double? initialWeightKg;
  final String unitSystem;
  final PlateCarrier carrier;

  const PlateCalculatorSheet({
    super.key,
    this.initialWeightKg,
    required this.unitSystem,
    this.carrier = PlateCarrier.barbell,
  });

  static Future<void> show(
    BuildContext context, {
    double? initialWeightKg,
    required String unitSystem,
    PlateCarrier carrier = PlateCarrier.barbell,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => PlateCalculatorSheet(
        initialWeightKg: initialWeightKg,
        unitSystem: unitSystem,
        carrier: carrier,
      ),
    );
  }

  @override
  State<PlateCalculatorSheet> createState() => _PlateCalculatorSheetState();
}

class _PlateCalculatorSheetState extends State<PlateCalculatorSheet> {
  late final TextEditingController _controller;
  late final TextEditingController _baseController;
  late bool _isLb;
  late double _barWeight;

  bool get _machine => widget.carrier == PlateCarrier.machine;

  @override
  void initState() {
    super.initState();
    _isLb = UnitConverter.isLb(widget.unitSystem);
    _barWeight = _machine ? 0 : (_isLb ? 45 : 20);
    final initialDisplay = widget.initialWeightKg != null && widget.initialWeightKg! > 0
        ? UnitConverter.kgToDisplay(widget.initialWeightKg!, widget.unitSystem)
        : (_machine ? 0.0 : (_isLb ? 135.0 : 60.0));
    _controller = TextEditingController(
      text: initialDisplay <= 0
          ? ''
          : (initialDisplay == initialDisplay.roundToDouble()
              ? initialDisplay.round().toString()
              : initialDisplay.toStringAsFixed(1)),
    );
    _baseController = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    _baseController.dispose();
    super.dispose();
  }

  Color _plateColor(double plate) {
    if (_isLb) {
      if (plate >= 45) return const Color(0xFF3B82F6);
      if (plate >= 35) return const Color(0xFFF59E0B);
      if (plate >= 25) return const Color(0xFF10B981);
      if (plate >= 10) return const Color(0xFFE5E7EB);
      return const Color(0xFF6B7280);
    }
    if (plate >= 25) return const Color(0xFFEF4444);
    if (plate >= 20) return const Color(0xFF3B82F6);
    if (plate >= 15) return const Color(0xFFF59E0B);
    if (plate >= 10) return const Color(0xFF10B981);
    if (plate >= 5) return const Color(0xFFE5E7EB);
    return const Color(0xFF9CA3AF);
  }

  String _fmt(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(2).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');

  @override
  Widget build(BuildContext context) {
    final isEn = Localizations.localeOf(context).languageCode == 'en';
    final accent = context.accentColor;
    final unit = _isLb ? 'lb' : 'kg';
    if (_machine) {
      _barWeight = double.tryParse(_baseController.text.replaceAll(',', '.')) ?? 0;
    }
    final target = double.tryParse(_controller.text.replaceAll(',', '.')) ?? _barWeight;
    final breakdown = PlateBreakdown.compute(
      targetTotal: target,
      barWeight: _barWeight,
      isLb: _isLb,
    );
    final barOptions = _isLb ? const <double>[45, 35, 25] : const <double>[20, 15, 10];

    final counts = <double, int>{};
    for (final p in breakdown.platesPerSide) {
      counts[p] = (counts[p] ?? 0) + 1;
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isEn ? 'Plate Calculator' : 'Calculadora de discos',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: isEn ? 'Total weight ($unit)' : 'Peso total ($unit)',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (_machine)
                Expanded(
                  child: TextField(
                    controller: _baseController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: isEn
                          ? 'Machine start ($unit)'
                          : 'Peso inicial de la máquina ($unit)',
                      helperText: isEn
                          ? 'The weight printed on the empty machine'
                          : 'El peso que marca vacía',
                      helperMaxLines: 2,
                    ),
                  ),
                )
              else
                Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEn ? 'Bar ($unit)' : 'Barra ($unit)',
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [
                      for (final b in barOptions)
                        ChoiceChip(
                          label: Text(_fmt(b)),
                          selected: _barWeight == b,
                          onSelected: (_) => setState(() => _barWeight = b),
                          selectedColor: accent.withValues(alpha: 0.24),
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            height: 92,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 46,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.slateLight,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Container(
                  width: 8,
                  height: 30,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 3),
                for (final plate in breakdown.platesPerSide)
                  Container(
                    width: 12,
                    height: (34 + (plate / (_isLb ? 45 : 25)) * 42).clamp(32.0, 76.0),
                    margin: const EdgeInsets.only(right: 3),
                    decoration: BoxDecoration(
                      color: _plateColor(plate),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                Container(
                  width: 24,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.slateLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            breakdown.platesPerSide.isEmpty
                ? (_machine
                    ? (isEn
                        ? 'Machine only (${_fmt(_barWeight)} $unit)'
                        : 'Solo el peso inicial (${_fmt(_barWeight)} $unit)')
                    : (isEn
                        ? 'Empty bar (${_fmt(_barWeight)} $unit)'
                        : 'Solo la barra (${_fmt(_barWeight)} $unit)'))
                : (_machine
                    ? (isEn ? 'On each side:' : 'En cada lado:')
                    : (isEn ? 'Each side of the bar:' : 'En cada lado de la barra:')),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          if (counts.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final entry in counts.entries)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: AppColors.cardElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _plateColor(entry.key).withValues(alpha: 0.7)),
                    ),
                    child: Text(
                      '${entry.value} × ${_fmt(entry.key)} $unit',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (breakdown.remainder > 0.05) ...[
            const SizedBox(height: 10),
            Text(
              isEn
                  ? 'Closest loadable total: ${_fmt(breakdown.achievedTotal)} $unit'
                  : 'Total cargable más cercano: ${_fmt(breakdown.achievedTotal)} $unit',
              style: TextStyle(color: accent, fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}
