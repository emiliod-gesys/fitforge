import '../../core/utils/user_exercise_note_text.dart';
import 'offline_json_file.dart';

/// Copia local de la nota permanente, por id de ejercicio.
class UserExerciseNoteStore {
  static const _fileName = 'user_exercise_notes.json';

  Future<String?> read(String userId, String exerciseId) async {
    if (userId.isEmpty || exerciseId.isEmpty) return null;
    final map = await _notesFor(userId);
    return UserExerciseNoteText.clean(map[exerciseId] as String?);
  }

  Future<void> write(String userId, String exerciseId, String? notes) async {
    if (userId.isEmpty || exerciseId.isEmpty) return;
    final all = await OfflineJsonFile.readMap(_fileName);
    final notesForUser = Map<String, dynamic>.from(
      all[userId] is Map ? all[userId] as Map : const {},
    );
    final cleaned = UserExerciseNoteText.clean(notes);
    if (cleaned == null) {
      notesForUser.remove(exerciseId);
    } else {
      notesForUser[exerciseId] = cleaned;
    }
    if (notesForUser.isEmpty) {
      all.remove(userId);
    } else {
      all[userId] = notesForUser;
    }
    await OfflineJsonFile.writeMap(_fileName, all);
  }

  Future<Map<String, dynamic>> _notesFor(String userId) async {
    final all = await OfflineJsonFile.readMap(_fileName);
    final raw = all[userId];
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    return {};
  }
}
