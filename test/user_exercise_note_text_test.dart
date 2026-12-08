import 'package:fitforge/core/utils/user_exercise_note_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('una nota vacía se borra', () {
    expect(UserExerciseNoteText.clean('   '), isNull);
    expect(UserExerciseNoteText.clean(null), isNull);
  });

  test('recorta espacios y respeta el límite', () {
    expect(UserExerciseNoteText.clean('  Asiento 4  '), 'Asiento 4');
    final long = 'a' * (UserExerciseNoteText.maxLength + 20);
    expect(
      UserExerciseNoteText.clean(long)!.length,
      UserExerciseNoteText.maxLength,
    );
  });
}
