import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/utils/supabase_datetime.dart';
import '../core/utils/user_exercise_note_text.dart';

/// Nota permanente de un ejercicio para el usuario que inició sesión.
abstract final class UserExerciseNoteRemote {
  static Future<String?> fetch(
    SupabaseClient client, {
    required String userId,
    required String exerciseId,
  }) async {
    if (exerciseId.isEmpty) return null;
    final row = await client
        .from('user_exercise_notes')
        .select('notes')
        .eq('user_id', userId)
        .eq('exercise_id', exerciseId)
        .maybeSingle();
    return UserExerciseNoteText.clean(row?['notes'] as String?);
  }

  static Future<void> push(
    SupabaseClient client, {
    required String userId,
    required String exerciseId,
    required String? notes,
  }) async {
    if (exerciseId.isEmpty) return;
    final value = UserExerciseNoteText.clean(notes);
    if (value == null) {
      await client
          .from('user_exercise_notes')
          .delete()
          .eq('user_id', userId)
          .eq('exercise_id', exerciseId);
      return;
    }
    await client.from('user_exercise_notes').upsert({
      'user_id': userId,
      'exercise_id': exerciseId,
      'notes': value,
      'updated_at': SupabaseDateTime.nowUtc.toIso8601String(),
    });
  }
}
