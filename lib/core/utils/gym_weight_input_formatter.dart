import 'package:flutter/services.dart';

/// Acepta pesos con hasta 2 decimales, en kg y en lb.
final class GymWeightInputFormatter extends TextInputFormatter {
  GymWeightInputFormatter({required this.unitSystem});

  /// El campo de la serie lo pasa al crear el formatter. Kg y lb usan la misma regla.
  // ignore: unused_field
  final String unitSystem;

  static final _allowed = RegExp(r'^\d*([.,]\d{0,2})?$');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.isEmpty || _allowed.hasMatch(text)) return newValue;
    return oldValue;
  }
}
