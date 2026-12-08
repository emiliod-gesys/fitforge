import 'unit_converter.dart';

/// Pesos redondeados a incrementos reales de gimnasio (mancuernas, discos, máquinas).
abstract final class GymWeight {
  /// Incremento mínimo en libras durante entrenos (enteros; el usuario no usa decimales).
  static const lbIncrement = 1.0;

  /// Incremento mínimo en kilogramos (0.5 kg en mancuernas; 2.5 kg en barra).
  static const kgIncrement = 0.5;

  /// Texto del peso guardado. Conserva hasta 2 decimales; no redondea a la placa.
  static String formatDisplay(double kg, String unitSystem) {
    if (kg <= 0) return '0';

    final display = UnitConverter.kgToDisplay(kg, unitSystem);
    final rounded = (display * 100).round() / 100;
    var text = rounded.toStringAsFixed(2);
    text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    final parts = text.split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
    if (parts.length == 1) return whole;
    return '$whole.${parts[1]}';
  }

  /// Convierte lo que escribió el usuario a kg, ajustado al incremento del gimnasio.
  static double displayToSnappedKg(double display, String unitSystem) {
    if (UnitConverter.isLb(unitSystem)) {
      final lb = display.round();
      return UnitConverter.displayToKg(lb.toDouble(), unitSystem);
    }
    return snapKg(UnitConverter.displayToKg(display, unitSystem), unitSystem);
  }

  /// Redondea un peso en kg al incremento de gimnasio según el sistema del usuario.
  static double snapKg(double kg, String unitSystem) {
    if (kg <= 0) return kg;

    if (UnitConverter.isLb(unitSystem)) {
      final lb = UnitConverter.kgToDisplay(kg, unitSystem);
      final snappedLb = (lb / lbIncrement).round() * lbIncrement;
      return UnitConverter.displayToKg(snappedLb, unitSystem);
    }

    return (kg / kgIncrement).round() * kgIncrement;
  }

  static double? snapKgOrNull(double? kg, String unitSystem) {
    if (kg == null) return null;
    return snapKg(kg, unitSystem);
  }
}
