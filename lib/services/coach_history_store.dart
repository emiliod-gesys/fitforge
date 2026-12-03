import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/coach_message.dart';
import '../models/coach_routine_slot.dart';
import '../models/routine.dart';
import 'supabase_service.dart';

/// Persistencia local + sincronización ligera en Supabase del historial del Coach IA.
class CoachHistoryStore {
  static const _maxStoredMessages = 40;

  static String _prefsKey(String userId) => 'forgen_coach_history_v1_$userId';

  Future<List<CoachMessage>> load() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return const [];

    final local = await _loadLocal(userId);
    if (local.isNotEmpty) return local;

    try {
      final rows = await SupabaseService.client
          .from('coach_messages')
          .select('is_user, content, payload, created_at')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(_maxStoredMessages);

      final list = (rows as List)
          .reversed
          .map((raw) => _fromRemoteRow(Map<String, dynamic>.from(raw as Map)))
          .whereType<CoachMessage>()
          .toList();
      if (list.isNotEmpty) {
        await _saveLocal(userId, list);
      }
      return list;
    } catch (_) {
      return local;
    }
  }

  Future<void> saveAll(List<CoachMessage> messages) async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    final clean = messages
        .where((m) => !m.isError)
        .toList();
    final trimmed = clean.length > _maxStoredMessages
        ? clean.sublist(clean.length - _maxStoredMessages)
        : clean;
    await _saveLocal(userId, trimmed);
  }

  Future<void> appendRemote(CoachMessage message) async {
    if (message.isError) return;
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    try {
      await SupabaseService.client.from('coach_messages').insert({
        'user_id': userId,
        'is_user': message.isUser,
        'content': message.text,
        'payload': _encodeSlotsPayload(message),
      });
    } catch (_) {
      // Respaldo local ya guardado; nunca bloquea la UI.
    }
  }

  Future<void> clear() async {
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey(userId));
    try {
      await SupabaseService.client
          .from('coach_messages')
          .delete()
          .eq('user_id', userId);
    } catch (_) {}
  }

  Future<List<CoachMessage>> _loadLocal(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey(userId));
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .map((item) => item is Map
              ? _decodeMessage(Map<String, dynamic>.from(item))
              : null)
          .whereType<CoachMessage>()
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> _saveLocal(String userId, List<CoachMessage> messages) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(messages.map(_encodeMessage).toList());
    await prefs.setString(_prefsKey(userId), encoded);
  }

  Map<String, dynamic> _encodeMessage(CoachMessage m) => {
        'is_user': m.isUser,
        'text': m.text,
        'payload': _encodeSlotsPayload(m),
      };

  Map<String, dynamic>? _encodeSlotsPayload(CoachMessage m) {
    final slots = m.allRoutineSlots;
    if (slots.isEmpty) return null;
    return {
      'slots': slots
          .map(
            (slot) => {
              'is_saved': slot.isSaved,
              'is_discarded': slot.isDiscarded,
              'routine': _encodeRoutine(slot.routine),
            },
          )
          .toList(),
    };
  }

  Map<String, dynamic> _encodeRoutine(Routine r) => {
        'id': r.id,
        'user_id': r.userId,
        'name': r.name,
        'description': r.description,
        'target_muscles': r.targetMuscles,
        'created_at': r.createdAt.toIso8601String(),
        'updated_at': r.updatedAt.toIso8601String(),
        'is_ai_generated': r.isAiGenerated,
        'is_favorite': r.isFavorite,
        'exercises': r.exercises.map((e) => e.toJson()).toList(),
      };

  Routine _decodeRoutine(Map<String, dynamic> json) {
    final rawEx = json['exercises'];
    final exercises = <RoutineExercise>[];
    if (rawEx is List) {
      for (final item in rawEx) {
        if (item is Map) {
          exercises.add(RoutineExercise.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    return Routine.fromJson(
      {
        'id': json['id'] ?? '',
        'user_id': json['user_id'] ?? '',
        'name': json['name'] ?? '',
        'description': json['description'],
        'target_muscles': json['target_muscles'] ?? const <String>[],
        'created_at': json['created_at'] ?? DateTime.now().toIso8601String(),
        'updated_at': json['updated_at'] ?? DateTime.now().toIso8601String(),
        'is_ai_generated': json['is_ai_generated'] ?? true,
        'is_favorite': json['is_favorite'] ?? false,
      },
      exercises: exercises,
    );
  }

  CoachMessage? _decodeMessage(Map<String, dynamic> json) {
    final text = json['text'] as String?;
    final payload = json['payload'];
    final slots = _decodeSlots(payload);
    if ((text == null || text.isEmpty) && slots.isEmpty) return null;
    return CoachMessage(
      text: text,
      isUser: json['is_user'] as bool? ?? false,
      routineSlots: slots.isEmpty ? null : slots,
    );
  }

  CoachMessage? _fromRemoteRow(Map<String, dynamic> row) {
    final text = row['content'] as String?;
    final slots = _decodeSlots(row['payload']);
    if ((text == null || text.isEmpty) && slots.isEmpty) return null;
    return CoachMessage(
      text: text,
      isUser: row['is_user'] as bool? ?? false,
      routineSlots: slots.isEmpty ? null : slots,
    );
  }

  List<CoachRoutineSlot> _decodeSlots(dynamic payload) {
    if (payload is! Map) return const [];
    final rawSlots = payload['slots'];
    if (rawSlots is! List) return const [];
    final slots = <CoachRoutineSlot>[];
    for (final raw in rawSlots) {
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      final rJson = map['routine'];
      if (rJson is! Map) continue;
      slots.add(
        CoachRoutineSlot(
          routine: _decodeRoutine(Map<String, dynamic>.from(rJson)),
          isSaved: map['is_saved'] as bool? ?? false,
          isDiscarded: map['is_discarded'] as bool? ?? false,
        ),
      );
    }
    return slots;
  }
}
