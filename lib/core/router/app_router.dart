import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/app_providers.dart';
import '../../core/utils/onboarding_routes.dart';
import '../../core/utils/profile_completeness.dart';
import '../../core/utils/online_only_routes.dart';
import '../../screens/onboarding/onboarding_screen.dart';
import '../../providers/password_recovery_provider.dart';
import '../../screens/ai/ai_coach_screen.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/reset_password_screen.dart';
import '../../screens/exercises/exercise_detail_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/profile/api_keys_screen.dart';
import '../../screens/profile/import_workout_csv_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/progress/bluegym_shorts_screen.dart';
import '../../screens/progress/progress_screen.dart';
import '../../screens/routines/routine_editor_screen.dart';
import '../../screens/routines/routine_list_screen.dart';
import '../../screens/routines/training_plan_screen.dart';
import '../../screens/social/friend_profile_screen.dart';
import '../../screens/social/feed_post_detail_screen.dart';
import '../../screens/social/social_screen.dart';
import '../../core/router/food_route_extra.dart';
import '../../screens/food/food_screen.dart';
import '../../screens/food/food_add_screen.dart';
import '../../screens/food/food_detail_screen.dart';
import '../../screens/food/meal_planner_screen.dart';
import '../../models/routine.dart';
import '../../models/workout_summary.dart';
import '../../models/food_entry.dart';
import '../../screens/training/training_hub_screen.dart';
import '../../screens/trainer/students_screen.dart';
import '../../screens/trainer/student_detail_screen.dart';
import '../../screens/workouts/active_workout_screen.dart';
import '../../screens/workouts/log_past_workout_screen.dart';
import '../../screens/workouts/workout_summary_screen.dart';
import '../../screens/workouts/workout_history_screen.dart';
import '../../widgets/profile_gate_listener.dart';
import '../../widgets/social_notification_listener.dart';

int _trainingHubInitialTab(GoRouterState state) {
  return state.uri.queryParameters['tab'] == 'routines' ? 1 : 0;
}

/// Notifica a GoRouter cuando cambian auth/perfil sin recrear la instancia del router.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(this._ref) {
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
    _ref.listen(profileProvider, (_, __) => notifyListeners());
    _ref.listen(passwordRecoveryPendingProvider, (_, __) => notifyListeners());
    _ref.listen(isOnlineProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}

final routerProvider = Provider<GoRouter>((ref) {
  ref.read(authRecoveryListenerProvider);
  final refresh = _RouterRefreshNotifier(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    refreshListenable: refresh,
    initialLocation: '/',
    redirect: (context, state) {
      final recoveryPending = ref.read(passwordRecoveryPendingProvider);
      final authState = ref.read(authStateProvider);
      final profileAsync = ref.read(profileProvider);
      final isResetRoute = state.matchedLocation == '/reset-password';
      final isOnboardingRoute = state.matchedLocation == '/onboarding';

      if (recoveryPending && !isResetRoute) return '/reset-password';
      if (!recoveryPending && isResetRoute) {
        final isLoggedIn = authState.valueOrNull?.session != null;
        return isLoggedIn ? '/' : '/login';
      }

      final isLoggedIn = authState.valueOrNull?.session != null;
      final isAuthRoute = state.matchedLocation == '/login' || isResetRoute;

      if (!isLoggedIn && !isAuthRoute) return '/login';

      if (isLoggedIn) {
        if (profileAsync.isLoading) return null;
        // Un fallo al leer el perfil no es una cuenta nueva. Mandarla al
        // onboarding pisaría objetivo, actividad y unidades ya guardadas.
        if (profileAsync.hasError) {
          if (state.matchedLocation == '/login') return '/';
          return null;
        }

        final online = ref.read(isOnlineProvider).valueOrNull ?? true;
        if (!online && isOnlineOnlyShellRoute(state.matchedLocation)) {
          return '/';
        }

        final profile = profileAsync.valueOrNull;
        final needsOnboarding = ProfileCompleteness.needsOnboarding(profile);

        if (needsOnboarding &&
            !isOnboardingRoute &&
            !OnboardingRoutes.allowsDuringOnboarding(state.matchedLocation) &&
            !isAuthRoute) {
          return '/onboarding';
        }
        if (!needsOnboarding && isOnboardingRoute) return '/';
        if (isLoggedIn && state.matchedLocation == '/login') {
          return needsOnboarding ? '/onboarding' : '/';
        }
      }

      if (state.uri.path == '/routines') return '/?tab=routines';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, __) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (_, __) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => SocialNotificationListener(
          child: ProfileGateListener(
            child: HomeScreen(child: child),
          ),
        ),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) {
              final tab = _trainingHubInitialTab(state);
              return NoTransitionPage(
                key: const ValueKey('train-hub'),
                child: TrainingHubScreen(initialTab: tab),
              );
            },
          ),
          GoRoute(
            path: '/ai-coach',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: AiCoachScreen()),
          ),
          GoRoute(
            path: '/food',
            pageBuilder: (_, __) => const NoTransitionPage(child: FoodScreen()),
          ),
          GoRoute(
            path: '/progress',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: ProgressScreen()),
          ),
          GoRoute(
            path: '/social',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: SocialScreen()),
          ),
          GoRoute(
            path: '/students',
            pageBuilder: (_, __) =>
                const NoTransitionPage(child: StudentsScreen()),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (_, state) => NoTransitionPage(
              child: ProfileScreen(
                initialSection: state.uri.queryParameters['section'],
              ),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/bluegym-shorts',
        builder: (_, __) => const BluegymShortsScreen(),
      ),
      GoRoute(
        path: '/social/friend/:id',
        builder: (_, state) =>
            FriendProfileScreen(friendId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/social/post/:postId',
        builder: (_, state) =>
            FeedPostDetailScreen(postId: state.pathParameters['postId']!),
      ),
      GoRoute(
        path: '/students/:id',
        builder: (_, state) =>
            StudentDetailScreen(studentId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/workout/active',
        builder: (_, __) => const ActiveWorkoutScreen(),
      ),
      GoRoute(
        path: '/workout/log-past',
        builder: (_, state) {
          final extra = state.extra;
          if (extra is! LogPastWorkoutArgs) {
            return const SizedBox.shrink();
          }
          return LogPastWorkoutScreen(args: extra);
        },
      ),
      GoRoute(
        path: '/workout/summary',
        builder: (_, state) {
          final extra = state.extra;
          final fromExtra = extra is WorkoutSummaryData ? extra : null;
          final fromPending = ref.read(pendingWorkoutSummaryProvider);
          final initial = fromExtra ?? fromPending;
          final sessionId = ref.read(workoutSummarySessionIdProvider);
          final hostKey =
              initial?.workout.id ?? sessionId ?? 'workout-summary-empty';
          return WorkoutSummaryHost(
            key: ValueKey('workout-summary-$hostKey'),
            initialSummary: initial,
          );
        },
      ),
      GoRoute(
        path: '/workouts/history',
        builder: (_, __) => const WorkoutHistoryScreen(),
      ),
      GoRoute(
        path: '/profile/import-csv',
        builder: (_, __) => const ImportWorkoutCsvScreen(),
      ),
      GoRoute(
        path: '/routines/new',
        builder: (_, state) {
          final extra = state.extra;
          final fromVoice = state.uri.queryParameters['voice'] == '1';
          final pending = ref.read(pendingVoiceRoutineProvider);
          final draft = extra is Routine ? extra : (fromVoice ? pending : null);
          return RoutineEditorScreen(
            key: draft == null
                ? null
                : ValueKey(
                    'routine-draft-${draft.exercises.map((item) => item.exerciseId).join('|')}',
                  ),
            onboardingMode: state.uri.queryParameters['onboarding'] == '1',
            draft: draft,
          );
        },
      ),
      GoRoute(
        path: '/routines/smart',
        builder: (_, __) => const SmartRoutinePage(),
      ),
      GoRoute(
        path: '/routines/plan',
        builder: (_, __) => const TrainingPlanScreen(),
      ),
      GoRoute(
        path: '/routines/:id/edit',
        builder: (_, state) =>
            RoutineEditorScreen(routineId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/students/:studentId/routines/new',
        builder: (_, state) =>
            RoutineEditorScreen(studentId: state.pathParameters['studentId']),
      ),
      GoRoute(
        path: '/students/:studentId/routines/:id/edit',
        builder: (_, state) => RoutineEditorScreen(
          studentId: state.pathParameters['studentId'],
          routineId: state.pathParameters['id'],
        ),
      ),
      GoRoute(
        path: '/exercises/:id',
        builder: (_, state) =>
            ExerciseDetailScreen(exerciseId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/api-keys',
        builder: (_, __) => const ApiKeysScreen(),
      ),
      GoRoute(
        path: '/food/planner',
        builder: (_, __) => const MealPlannerScreen(),
      ),
      GoRoute(
        path: '/food/add',
        builder: (_, state) {
          final extra = foodRouteExtraMap(state.extra);
          final stored = ref.read(foodAddRouteArgsProvider);
          final meal = extra?['meal'] as MealType? ?? stored?.mealType;
          final day = extra?['day'] as DateTime? ?? stored?.day;
          if (meal == null || day == null) {
            return const FoodRouteFallbackScreen();
          }
          return FoodAddScreen(
            mealType: meal,
            day: day,
            onboardingMode: extra?['onboarding'] as bool? ??
                stored?.onboardingMode ??
                false,
            initialMode:
                extra?['initialMode'] as FoodAddMode? ?? stored?.initialMode,
          );
        },
      ),
      GoRoute(
        path: '/food/detail',
        builder: (_, state) {
          final extra = foodRouteExtraMap(state.extra);
          final stored = ref.read(foodDetailRouteArgsProvider);
          final estimate =
              extra?['estimate'] as FoodNutritionEstimate? ?? stored?.estimate;
          final meal = extra?['meal'] as MealType? ?? stored?.mealType;
          final day = extra?['day'] as DateTime? ?? stored?.day;
          if (estimate == null || meal == null || day == null) {
            return const FoodRouteFallbackScreen();
          }
          return FoodDetailScreen(
            estimate: estimate,
            mealType: meal,
            day: day,
            source: extra?['source'] as FoodEntrySource? ??
                stored?.source ??
                FoodEntrySource.manual,
            originalQuery:
                extra?['originalQuery'] as String? ?? stored?.originalQuery,
            imageBytes:
                extra?['imageBytes'] as List<int>? ?? stored?.imageBytes,
            onboardingMode: extra?['onboarding'] as bool? ??
                stored?.onboardingMode ??
                false,
          );
        },
      ),
    ],
  );
});
