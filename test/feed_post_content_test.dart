import 'package:fitforge/core/constants/social_feed.dart';
import 'package:fitforge/models/feed_post_content.dart';
import 'package:fitforge/models/feed_reaction.dart';
import 'package:fitforge/models/social.dart';
import 'package:flutter_test/flutter_test.dart';

SocialNotification _notification({
  String type = 'user_post',
  String message = '',
  Map<String, dynamic>? metadata,
}) {
  return SocialNotification.fromJson({
    'id': 'n1',
    'actor_id': 'u1',
    'type': type,
    'message': message,
    'metadata': metadata,
    'created_at': '2026-12-07T12:00:00Z',
  });
}

void main() {
  group('FeedWorkoutStats', () {
    test('reads the numbers the server stores on workout posts', () {
      final stats = FeedWorkoutStats.fromMetadata({
        'mode': 'runner',
        'duration_minutes': 42,
        'calories': 380,
        'distance_m': 7200.5,
        'pace_sec_per_km': 350,
        'route_shape': [
          [0, 1000],
          [500, 0],
          [1000, 400],
        ],
      });

      expect(stats.mode, FeedWorkoutMode.runner);
      expect(stats.durationMinutes, 42);
      expect(stats.calories, 380);
      expect(stats.distanceMeters, 7200.5);
      expect(stats.paceSecPerKm, 350);
      expect(stats.routeShape, const [Offset(0, 1000), Offset(500, 0), Offset(1000, 400)]);
      expect(stats.hasRoute, isTrue);
    });

    test('older posts without stats fall back to an empty gym card', () {
      final stats = FeedWorkoutStats.fromMetadata({'workout_name': 'Pierna'});

      expect(stats.mode, FeedWorkoutMode.gym);
      expect(stats.durationMinutes, isNull);
      expect(stats.volumeKg, isNull);
      expect(stats.hasRoute, isFalse);
    });

    test('ignores zero values and malformed route points', () {
      final stats = FeedWorkoutStats.fromMetadata({
        'mode': 'hyrox',
        'duration_minutes': 0,
        'volume_kg': -5,
        'route_shape': [
          [10, 20],
          'bad',
          [30],
        ],
      });

      expect(stats.mode, FeedWorkoutMode.hyrox);
      expect(stats.durationMinutes, isNull);
      expect(stats.volumeKg, isNull);
      expect(stats.routeShape, const [Offset(10, 20)]);
      expect(stats.hasRoute, isFalse);
    });
  });

  group('FeedRoutineSnapshot', () {
    test('rebuilds the shared routine sorted by order', () {
      final item = _notification(metadata: {
        'text': '',
        'routine': {
          'id': 'r1',
          'name': ' Push A ',
          'description': 'Pecho y hombro',
          'target_muscles': ['Pecho', 'Hombro'],
          'exercises': [
            {
              'id': 'e2',
              'exercise_id': 'ohp',
              'exercise_name': 'Press militar',
              'order_index': 1,
              'target_sets': 3,
              'target_reps': 8,
            },
            {
              'id': 'e1',
              'exercise_id': 'bench',
              'exercise_name': 'Press banca',
              'order_index': 0,
              'target_sets': 4,
              'target_reps': 6,
            },
            {'exercise_name': 'sin id'},
          ],
        },
      });

      final routine = item.feedRoutine;
      expect(routine, isNotNull);
      expect(routine!.name, 'Push A');
      expect(routine.userId, 'u1');
      expect(routine.targetMuscles, ['Pecho', 'Hombro']);
      expect(routine.exercises.map((e) => e.exerciseId), ['bench', 'ohp']);
      expect(routine.exercises.first.targetSets, 4);
    });

    test('no routine when the name is missing', () {
      final item = _notification(metadata: {
        'routine': {'name': '  ', 'exercises': []},
      });
      expect(item.feedRoutine, isNull);
    });
  });

  group('feed post content', () {
    test('photos keep their order and include the legacy single path', () {
      final item = _notification(metadata: {
        'image_path': 'u1/a.jpg',
        'image_paths': ['u1/a.jpg', 'u1/b.jpg', 'u1/b.jpg', 'u1/c.jpg'],
      });
      expect(item.feedImagePaths, ['u1/a.jpg', 'u1/b.jpg', 'u1/c.jpg']);

      final legacy = _notification(metadata: {'image_path': 'u1/old.jpg'});
      expect(legacy.feedImagePaths, ['u1/old.jpg']);
    });

    test("a friend's copy without text does not show the push message as body", () {
      final item = _notification(
        message: 'Emilio publicó 2 fotos',
        metadata: {
          'text': '',
          'image_paths': ['u1/a.jpg', 'u1/b.jpg'],
        },
      );
      expect(item.feedPostText, isNull);
    });

    test('legacy posts without metadata text use the message', () {
      final item = _notification(message: 'Buen día de pierna', metadata: {});
      expect(item.feedPostText, 'Buen día de pierna');
    });

    test('post length counts code points like Postgres', () {
      expect(SocialFeed.postLength('hola'), 4);
      expect(SocialFeed.postLength('💪💪'), 2);
      expect(SocialFeed.maxPostLength, 500);
      expect(SocialFeed.maxPostPhotos, 4);
    });
  });

  group('FeedReactionSummary.toggled', () {
    const summary = FeedReactionSummary(counts: {'💪': 2, '🔥': 1}, myEmoji: '🔥');

    test('removes my reaction when tapping it again', () {
      final next = summary.toggled('🔥');
      expect(next.myEmoji, isNull);
      expect(next.counts, {'💪': 2});
      expect(next.total, 2);
    });

    test('moves my reaction to another emoji', () {
      final next = summary.toggled('💪');
      expect(next.myEmoji, '💪');
      expect(next.counts, {'💪': 3});
    });

    test('adds a first reaction', () {
      final next = FeedReactionSummary.empty.toggled('👏');
      expect(next.myEmoji, '👏');
      expect(next.counts, {'👏': 1});
      expect(next.total, 1);
    });
  });
}
