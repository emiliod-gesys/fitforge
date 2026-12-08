/// Texto de la nota permanente de un ejercicio.
abstract final class UserExerciseNoteText {
  static const maxLength = 500;

  static String? clean(String? raw) {
    final trimmed = raw?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    if (trimmed.length <= maxLength) return trimmed;
    return trimmed.substring(0, maxLength);
  }
}
