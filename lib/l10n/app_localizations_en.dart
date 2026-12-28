// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FORGEN';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get notDefined => 'Not set';

  @override
  String get user => 'User';

  @override
  String errorGeneric(String message) {
    return 'Error: $message';
  }

  @override
  String get enterValue => 'Enter value';

  @override
  String get years => 'years';

  @override
  String get loading => 'Loading…';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get apply => 'Apply';

  @override
  String get generate => 'Generate';

  @override
  String get close => 'Close';

  @override
  String get share => 'Share';

  @override
  String get view => 'View';

  @override
  String get active => 'Active';

  @override
  String get minutes => 'min';

  @override
  String minSuffix(int n) {
    return '$n min';
  }

  @override
  String get navWorkout => 'Workout';

  @override
  String get navTrain => 'Train';

  @override
  String get navRoutines => 'Routines';

  @override
  String get trainTabToday => 'Training';

  @override
  String get trainTabRoutines => 'Routines';

  @override
  String get navCoach => 'Coach';

  @override
  String get navFood => 'Food';

  @override
  String get navProgress => 'Progress';

  @override
  String get navSocial => 'Social';

  @override
  String get navStudents => 'Students';

  @override
  String get navProfile => 'Profile';

  @override
  String get coachAi => 'AI Coach';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileDedication =>
      'This app would never have existed without the motivation of my brothers Diego and Rodrigo, who inspired me to pursue a healthier lifestyle. LIGHT WEIGHT BABY!';

  @override
  String get personalData => 'Personal details';

  @override
  String get profileOnboardingTitle => 'Complete your profile';

  @override
  String get profileOnboardingSubtitle =>
      'We need this information to personalize training, nutrition, and progress.';

  @override
  String get profileOnboardingNickname => 'Name or nickname';

  @override
  String get profileOnboardingContinue => 'Continue';

  @override
  String get onboardingWelcomeTitle => 'Welcome to FORGEN';

  @override
  String get onboardingWelcomeSubtitle =>
      'Train, log meals, and track progress in one place.';

  @override
  String get onboardingWelcomeBulletTrain =>
      'Gym, Hyrox, and GPS running routines';

  @override
  String get onboardingWelcomeBulletFood =>
      'Food diary with a daily calorie budget';

  @override
  String get onboardingWelcomeBulletProgress =>
      'XP, records, and shareable progress';

  @override
  String get onboardingLanguageTitle => 'Choose your language';

  @override
  String get onboardingLanguageSubtitle =>
      'FORGEN will use this language. You can change it later in Profile.';

  @override
  String get fitnessGoalCalorieSurplus => 'Moderate surplus';

  @override
  String get fitnessGoalCalorieDeficit => 'Moderate deficit';

  @override
  String get fitnessGoalCalorieMaintenance => 'Maintenance calories';

  @override
  String get fitnessGoalCalorieStrength => 'Maintenance or surplus';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingAboutYouTitle => 'About you';

  @override
  String get onboardingAboutYouSubtitle =>
      'Pick your avatar and tell us the basics so we can personalize calories and progress.';

  @override
  String get onboardingBodyTitle => 'Your body';

  @override
  String get onboardingBodySubtitle =>
      'Height and weight power calorie burn estimates and your daily target.';

  @override
  String get onboardingGoalsTitle => 'Your goal';

  @override
  String get onboardingGoalsSubtitle =>
      'Set how you train and eat based on what you want to achieve.';

  @override
  String get onboardingModesTitle => 'How do you train?';

  @override
  String get onboardingModesSubtitle =>
      'Enable extra modes for running or Hyrox prep. You can change these anytime in Profile.';

  @override
  String get onboardingRoutineTitle => 'Your first routine';

  @override
  String get onboardingRoutineSubtitle =>
      'Open the real routine editor, name it, add exercises, and save.';

  @override
  String get onboardingRoutineOpenAction => 'Open routine editor';

  @override
  String get onboardingRoutineOpenHint =>
      'Same editor as Train → Routines. You need a name and at least one exercise before saving.';

  @override
  String get onboardingRoutineNameHint => 'My first routine';

  @override
  String get onboardingRoutineExercisesTitle => 'Exercises';

  @override
  String get onboardingRoutineExercisesHint =>
      'Search the catalog and pick one or more. You can fine-tune sets and reps later in the editor.';

  @override
  String get onboardingRoutineAddExercise => 'Add exercise';

  @override
  String get onboardingRoutineExerciseRequired =>
      'Add at least one exercise before creating the routine';

  @override
  String get onboardingRoutineCreateAction => 'Create routine';

  @override
  String get onboardingRoutineCreated =>
      'Routine created! Find it under Train → Routines.';

  @override
  String get onboardingRoutineNameRequired => 'Enter a name for the routine';

  @override
  String get onboardingFoodTitle => 'Quick food log';

  @override
  String get onboardingFoodSubtitle =>
      'Log a breakfast with Quick add (AI), then delete it in Food to learn the full flow.';

  @override
  String get onboardingFoodOpenAction => 'Log breakfast';

  @override
  String get onboardingFoodOpenDiary => 'Go to Food';

  @override
  String get onboardingFoodPracticeBanner =>
      'Onboarding step: swipe this entry to delete it and continue.';

  @override
  String get onboardingFoodExampleName =>
      '2 scrambled eggs with cheese and whole wheat toast';

  @override
  String get onboardingFoodRegisterAction => 'Log meal';

  @override
  String get onboardingFoodRegistered => 'Meal logged in today\'s diary.';

  @override
  String get onboardingFoodDeleteHint =>
      'Delete it to finish this step — that\'s the full flow.';

  @override
  String get onboardingFoodDeleted => 'Entry deleted. All set!';

  @override
  String get onboardingDoneTitle => 'You\'re all set!';

  @override
  String get onboardingDoneSubtitle =>
      'Your profile is ready. Start your first workout whenever you want.';

  @override
  String get onboardingDoneAction => 'Enter FORGEN';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingSkipModes => 'Skip extra modes';

  @override
  String get onboardingSelectGoal => 'Select a goal';

  @override
  String get onboardingSelectExperience => 'Select your level';

  @override
  String get onboardingSelectActivity => 'Select your daily activity level';

  @override
  String get onboardingActivityTitle => 'Daily activity';

  @override
  String get onboardingActivitySubtitle =>
      'How active are you outside the gym? This helps us estimate calories and nutrition targets.';

  @override
  String get weightUpdateTitle => 'Update your weight';

  @override
  String get weightUpdateMessage =>
      'It\'s been more than 15 days since your last weigh-in. Update your weight to keep your metrics accurate.';

  @override
  String get weightUpdateSave => 'Save weight';

  @override
  String get weightInvalid => 'Enter a valid weight';

  @override
  String get genderRequired => 'Select your gender';

  @override
  String get heightInvalid => 'Enter a valid height (50–280 cm)';

  @override
  String get ageInvalid => 'Enter a valid age (13–119 years)';

  @override
  String get displayName => 'Name';

  @override
  String get displayNameTitle => 'Your name';

  @override
  String get displayNameRequired => 'Enter a name';

  @override
  String get age => 'Age';

  @override
  String get gender => 'Gender';

  @override
  String get height => 'Height';

  @override
  String get preferredLanguage => 'Preferred language';

  @override
  String get unitSystem => 'Unit system';

  @override
  String get accentColor => 'Accent color';

  @override
  String get accentColorHint => 'Customize the app\'s main color';

  @override
  String get accentGold => 'Gold';

  @override
  String get accentOrange => 'Orange';

  @override
  String get accentCobalt => 'Blue';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentEmerald => 'Green';

  @override
  String get accentRose => 'Pink';

  @override
  String get accentCrimson => 'Crimson';

  @override
  String get accentCyan => 'Cyan';

  @override
  String get accentTeal => 'Teal';

  @override
  String get accentIndigo => 'Indigo';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentLime => 'Lime';

  @override
  String get kilograms => 'Kilograms';

  @override
  String get pounds => 'Pounds';

  @override
  String get bodyMetrics => 'Body metrics';

  @override
  String get trainingConfig => 'Training settings';

  @override
  String get personalTrainerMode => 'Personal trainer mode';

  @override
  String get personalTrainerModeSubtitle =>
      'Enables the Students tab to monitor clients';

  @override
  String get personalTrainerModeEnabled =>
      'Trainer mode enabled. Students tab is now available.';

  @override
  String get personalTrainerModeDisabled => 'Trainer mode disabled.';

  @override
  String personalTrainerModeFailed(String message) {
    return 'Could not change mode: $message';
  }

  @override
  String get trainerModeRequired =>
      'Enable personal trainer mode in Profile to use this section.';

  @override
  String get studentsScreenHint =>
      'Send a request to add friends as students. You\'ll only see their data once they accept.';

  @override
  String studentsCount(int count) {
    return 'Students ($count)';
  }

  @override
  String get studentsEmpty =>
      'No students yet. Send a request to your friends from the list below.';

  @override
  String get addStudentFromFriends => 'Add from friends';

  @override
  String get addStudentEmpty =>
      'No friends available. They must be accepted friends first.';

  @override
  String get addStudentAction => 'Add student';

  @override
  String get sendStudentRequestAction => 'Send request';

  @override
  String get studentAdded => 'Student added';

  @override
  String get studentRequestSent => 'Request sent. The student must accept it.';

  @override
  String get studentRequestCanceled => 'Request canceled';

  @override
  String get studentRequestsSentSection => 'Sent requests';

  @override
  String get studentRequestPendingLabel => 'Awaiting approval';

  @override
  String get trainerRequestAccepted =>
      'Request accepted. You now have a trainer.';

  @override
  String get trainerRequestDeclined => 'Request declined';

  @override
  String addStudentFailed(String message) {
    return 'Could not add: $message';
  }

  @override
  String get removeStudentTitle => 'Remove student';

  @override
  String removeStudentMessage(String name) {
    return 'Remove $name from your students?';
  }

  @override
  String get removeStudentAction => 'Remove student';

  @override
  String get studentDetailTitle => 'Student';

  @override
  String get studentNotFound => 'Student not found';

  @override
  String get studentRecoveryTitle => 'Muscle recovery';

  @override
  String get studentNutritionTitle => 'Today\'s nutrition';

  @override
  String studentNutritionTitleDate(String date) {
    return 'Nutrition for $date';
  }

  @override
  String get studentWorkoutsTitle => 'Recent workouts';

  @override
  String get studentWorkoutsEmpty =>
      'This student has not logged any completed workouts yet.';

  @override
  String get studentRoutinesTitle => 'Student routines';

  @override
  String get studentRoutinesEmpty => 'This student has no routines yet.';

  @override
  String get studentRoutineNew => 'New routine for student';

  @override
  String get studentRoutineSendMine => 'Send one of my routines';

  @override
  String get studentRoutineSendTitle => 'Send routine to student';

  @override
  String get studentRoutineSendHint =>
      'A copy is added to the student\'s routines. Yours stays as is.';

  @override
  String get studentRoutineSendEmpty =>
      'You don\'t have any saved routines to send yet.';

  @override
  String get studentRoutineSent => 'Routine sent to the student';

  @override
  String get studentRoutineEdit => 'Edit student routine';

  @override
  String get deleteRoutineTitle => 'Delete routine';

  @override
  String deleteRoutineMessage(String name) {
    return 'Delete routine \"$name\"?';
  }

  @override
  String get goal => 'Goal';

  @override
  String get experienceLevel => 'Experience level';

  @override
  String get activityLevel => 'Non-gym daily activity';

  @override
  String get activityLevelTitle => 'Daily activity besides gym';

  @override
  String get activityLevelHint =>
      'Exclude workouts and activities you log separately. If you set a step count in Calorie budget, it replaces this level.';

  @override
  String get nutritionYouthActivity => 'Total daily activity';

  @override
  String get nutritionYouthActivityHint =>
      'Include everyday movement, play, sports and workouts. Choose the level that best matches your usual week.';

  @override
  String get nutritionYouthNote =>
      'For ages 13–17 we estimate energy for growth and all daily activity. This is a guide, not a limit. Consult a pediatric nutrition professional for personalized guidance.';

  @override
  String get activitySedentary => 'Sedentary';

  @override
  String get activityModerate => 'Moderate';

  @override
  String get activityHigh => 'High';

  @override
  String get activitySedentaryDescription => 'Under 4,000 daily steps';

  @override
  String get activityModerateDescription => '4,000–10,000 daily steps';

  @override
  String get activityHighDescription => 'Over 10,000 daily steps';

  @override
  String get activityLevelFootnote =>
      'These are approximate activity levels to help guide your selection.';

  @override
  String get restTimerAlert => 'Rest timer alert';

  @override
  String get restTimerActiveTitle => 'Active rest';

  @override
  String get restTimerAlertTitle => 'Rest timer finished';

  @override
  String get restTimerAlertSound => 'Sound';

  @override
  String get restTimerAlertVibration => 'Vibration';

  @override
  String get restTimerAlertBoth => 'Sound + vibration';

  @override
  String get aiSection => 'Artificial intelligence';

  @override
  String get apiKeys => 'API Keys (OpenAI / Gemini)';

  @override
  String apiKeysConfigured(String provider) {
    return 'Configured ($provider)';
  }

  @override
  String get apiKeysNotConfigured => 'Not configured';

  @override
  String get advancedSettings => 'Advanced settings';

  @override
  String get advancedSettingsHint => 'Optional settings for experienced users';

  @override
  String get bringYourOwnAi => 'Connect your AI account';

  @override
  String get bringYourOwnAiSubtitle =>
      'Use your own OpenAI, Gemini, or Claude account';

  @override
  String get apiKeysNotAvailableOnPaidPlan =>
      'Your plan already includes AI — you don\'t need your own API key';

  @override
  String get featureGymratPlansOnly => 'Gymrat and Gymrat Pro users only';

  @override
  String get featureGymratProOnly => 'Gymrat Pro users only';

  @override
  String get subscriptionTierGymrat => 'Gymrat';

  @override
  String get subscriptionTierGymratPro => 'Gymrat Pro';

  @override
  String get hyroxMode => 'Hyrox mode';

  @override
  String get hyroxModeSubtitle =>
      'Adds 3 progressive routines (Prep → Build → Race). They don\'t count toward your routine limit.';

  @override
  String get hyroxModeEnabled => 'Hyrox mode on · 3 routines ready in Routines';

  @override
  String get hyroxModeDisabled => 'Hyrox mode off · Hyrox routines removed';

  @override
  String get hyroxRoutinePrepName => 'Hyrox 1 · Prep';

  @override
  String get hyroxRoutineBuildName => 'Hyrox 2 · Build';

  @override
  String get hyroxRoutineRaceName => 'Hyrox 3 · Race Day';

  @override
  String get hyroxRoutinePrepSubtitle =>
      'Hyrox fundamentals (~50% official distances). Focus on technique and pace.';

  @override
  String get hyroxRoutineBuildSubtitle =>
      'Intermediate volume (~75%). Build toward race-day loads and splits.';

  @override
  String get hyroxRoutineRaceSubtitle =>
      'Race Day simulation at full Open standards (100%). Time every phase.';

  @override
  String get runnerMode => 'Runner mode';

  @override
  String get runnerModeSubtitle =>
      'Adds Go for a run (GPS), Go for a walk (GPS), and Treadmill run. They don\'t count toward your routine limit.';

  @override
  String get runnerModeEnabled =>
      'Runner mode on · 3 routines ready in Routines';

  @override
  String get runnerModeDisabled => 'Runner mode off · runner routines removed';

  @override
  String get runnerSystemBadge => 'Runner';

  @override
  String get runnerSystemLocked =>
      'System runner routine · can\'t edit or delete';

  @override
  String get runnerStart => 'Start';

  @override
  String get runnerStartOutdoor => 'Go for a run';

  @override
  String get runnerStartOutdoorWalk => 'Go for a walk';

  @override
  String get runnerStartTreadmill => 'Treadmill run';

  @override
  String get runnerRoutineOutdoorSubtitle =>
      'Outdoor run with GPS, pace, splits, and elevation.';

  @override
  String get runnerRoutineOutdoorWalkSubtitle =>
      'Outdoor walk with GPS, pace, splits, and elevation.';

  @override
  String get runnerRoutineTreadmillSubtitle =>
      'Treadmill run with incline, distance, and pace.';

  @override
  String get runnerSurfaceTitle => 'Where will you run?';

  @override
  String get runnerSurfaceHint =>
      'This helps contextualize your session in history.';

  @override
  String get runnerWalkSurfaceTitle => 'Where will you walk?';

  @override
  String get runnerWalkSurfaceHint =>
      'This helps contextualize your session in history.';

  @override
  String get runnerSurfaceAsphalt => 'Road / street';

  @override
  String get runnerSurfaceAsphaltDesc => 'Pavement, sidewalks, or urban paths.';

  @override
  String get runnerSurfaceTrack => 'Track';

  @override
  String get runnerSurfaceTrackDesc =>
      'Athletics track or uniform synthetic surface.';

  @override
  String get runnerSurfaceTrail => 'Trail';

  @override
  String get runnerSurfaceTrailDesc => 'Dirt, mountain, or uneven terrain.';

  @override
  String get runnerAcquiringGps => 'Acquiring GPS signal…';

  @override
  String get runnerGpsDenied =>
      'Enable location and grant permissions to track your run.';

  @override
  String get runnerBackgroundLocationTitle => 'Background location';

  @override
  String get runnerBackgroundLocationBody =>
      'FORGEN collects location data to record the distance, pace, and route of your outdoor run or walk even when the app is closed or not in use.';

  @override
  String get runnerBackgroundLocationAccept => 'Allow';

  @override
  String get runnerBackgroundLocationDecline => 'Don\'t allow';

  @override
  String get runnerNoDistance =>
      'No distance recorded. Wait a few seconds with GPS on or move a bit more.';

  @override
  String get runnerTime => 'Time';

  @override
  String get runnerDistance => 'Distance';

  @override
  String get runnerPace => 'Pace';

  @override
  String get runnerPause => 'Pause';

  @override
  String get runnerResume => 'Resume';

  @override
  String get runnerFinish => 'Finish';

  @override
  String get runnerSplitsTitle => 'Km splits';

  @override
  String runnerSplitKm(int km) {
    return 'Km $km';
  }

  @override
  String get runnerInclineLabel => 'Treadmill incline';

  @override
  String get runnerInclineHelper => '0% if flat';

  @override
  String get runnerInclineRequired => 'Enter incline (0% is OK)';

  @override
  String get runnerTreadmillHint =>
      'Tap start when you\'re on the treadmill. When done, enter incline and distance.';

  @override
  String get runnerSummaryTitle => 'Run summary';

  @override
  String get runnerWalkSummaryTitle => 'Walk summary';

  @override
  String get runnerRouteTitle => 'Route';

  @override
  String get runnerAvgPace => 'Average pace';

  @override
  String get runnerElevationLabel => 'Elevation';

  @override
  String get runnerElevationGain => 'Total gained';

  @override
  String get runnerElevationLoss => 'Total lost';

  @override
  String get runnerElevationNet => 'Net';

  @override
  String get runnerAutoStartHint =>
      'Let\'s run! The stopwatch and metrics will start automatically when movement is detected.';

  @override
  String get runnerWalkAutoStartHint =>
      'Let\'s walk! The stopwatch and metrics will start automatically when movement is detected.';

  @override
  String get hyroxSystemBadge => 'Hyrox';

  @override
  String get hyroxSystemLocked =>
      'Hyrox system routine. Turn off Hyrox mode in Profile to remove it.';

  @override
  String hyroxPhaseTimer(int phase, int total) {
    return 'Phase $phase/$total';
  }

  @override
  String get hyroxPhaseSplit => 'Phase split';

  @override
  String hyroxTargetDistance(int meters) {
    return 'Target: $meters m';
  }

  @override
  String get hyroxStationDone => 'Done';

  @override
  String get hyroxStartRace => 'Start';

  @override
  String get hyroxReadyToStart =>
      'Press Start when you\'re ready. The global timer begins then.';

  @override
  String get hyroxStationCompleted => 'Completed';

  @override
  String get hyroxStationFixedHint =>
      'Fixed weight & distance (Hyrox standard)';

  @override
  String get hyroxSplitsSummaryTitle => 'Station splits';

  @override
  String get hyroxValidationRejected =>
      'This Hyrox does not count for rankings: we detected times or data beyond humanly plausible limits.';

  @override
  String get hyroxValidationSuspicious =>
      'This Hyrox was flagged for review due to unusual metrics.';

  @override
  String get workoutValidationRejected =>
      'This workout does not count for leaderboards: we detected metrics beyond humanly plausible limits.';

  @override
  String get workoutValidationSuspicious =>
      'This workout was flagged for review and will not count on leaderboards due to unusual metrics.';

  @override
  String get leaderboardMetricHyrox => 'Hyrox Race';

  @override
  String get aiCoachSubtitle => 'Personalized recommendations';

  @override
  String get proactiveAi => 'Proactive AI';

  @override
  String get proactiveAiDescription =>
      'Suggests weights, reps, and tips during workouts without you asking';

  @override
  String get proactiveAiSubtitleOff => 'AI only responds when you message it';

  @override
  String get proactiveAiSubtitleOn => 'Enabled';

  @override
  String get proactiveAiEnableTitle => 'Enable proactive AI?';

  @override
  String get proactiveAiEnableMessage =>
      'FORGEN may send workout suggestions when you start a session without you asking.';

  @override
  String get proactiveAiEnableConfirm => 'Enable';

  @override
  String get voiceAssistant => 'Voice assistant';

  @override
  String get voiceAssistantDescription =>
      'Floating button: tap it and tell Forgen what to do';

  @override
  String get voiceAssistantIntroTitle => 'What Forgen can do by voice (BETA)';

  @override
  String get voiceAssistantIntroBody =>
      'Tap the floating mic button. Forgen says \"Tell me\" and listens until you pause, or until you tap the button again. Drag it to move it.\n\n• Create a routine: \"make a shoulder and arm routine\".\n• During a workout, add an exercise: \"add a dumbbell biceps curl\".\n• With the exercise open, log a set: \"log 60 pounds and 12 reps\".\n• Warm-up, drop or failure sets: \"add drop sets, I did 8 reps with 150, 6 with 100 and 7 with 80\".\n• RIR on a normal set: \"log 80 kilos for 8 with RIR 2\".\n• Log food: \"I ate 200 grams of chicken\". If you don\'t say breakfast, lunch or dinner, Forgen picks it from the time.\n• Add or remove sets: \"add a set\" or \"remove the last set\".\n• Change the rest: \"rest 90 seconds\".\n• Ask how your food is going or what your record is.\n\nThe microphone only opens when you tap the button.';

  @override
  String get voiceAssistantIntroClose => 'Got it';

  @override
  String get aiCalculatingWorkoutSuggestions => 'Calculating AI suggestions…';

  @override
  String get aiWorkoutSuggestionsApplied =>
      'Sets suggested by AI based on your history and goal';

  @override
  String get fitnessGoalTitle => 'Fitness goal';

  @override
  String get fitnessGoalHint =>
      'Your goal shapes how AI programs workouts and your daily calorie target.';

  @override
  String get fitnessGoalTrainingLabel => 'Training';

  @override
  String get fitnessGoalDietLabel => 'Diet';

  @override
  String get goalHypertrophyTraining =>
      '3-5 working sets, 8-12 reps, progressive weight and volume. Compounds + isolation.';

  @override
  String get goalHypertrophyDiet =>
      'Slight calorie surplus (+8%), ~2 g protein per kg of body weight.';

  @override
  String get goalStrengthTraining =>
      '3-6 sets, 3-6 reps at heavy loads. Warm-up sets on compound lifts.';

  @override
  String get goalStrengthDiet =>
      'Choose maintenance (0%) or a surplus in Calorie budget. Starting value: +8%.';

  @override
  String get goalRecompositionTraining =>
      'Combine progressive strength work and muscle building with adequate recovery.';

  @override
  String get goalRecompositionDiet =>
      'Start at maintenance with protein adjusted for your weight and training.';

  @override
  String get goalFatLossTraining =>
      '2-4 sets, 12-20 reps, short rest. Prioritize volume and training density.';

  @override
  String get goalFatLossDiet =>
      'Start with a 15% deficit. Protein adjusts to your weight, body composition and training.';

  @override
  String get goalEnduranceTraining =>
      '2-3 sets, 15+ reps or cardio by time/distance. Lighter loads, more reps.';

  @override
  String get goalEnduranceDiet =>
      'Maintenance calories with more carbs according to training load.';

  @override
  String get goalMaintenanceTraining =>
      'Follow your recent history without aggressive progression.';

  @override
  String get goalMaintenanceDiet =>
      'Maintenance calories (TDEE), balanced macros (~1.6 g protein/kg).';

  @override
  String get fitnessGoalFootnote =>
      'Proactive AI and your calorie budget use this goal. You can change it anytime.';

  @override
  String get experienceTitle => 'Experience level';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderNonBinary => 'Non-binary';

  @override
  String get genderPreferNotSay => 'Prefer not to say';

  @override
  String get genderTitle => 'Gender';

  @override
  String get ageTitle => 'Age';

  @override
  String get heightTitle => 'Height';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get feet => 'Feet';

  @override
  String get inches => 'Inches';

  @override
  String get goalHypertrophy => 'Hypertrophy';

  @override
  String get goalStrength => 'Strength';

  @override
  String get goalFatLoss => 'Fat loss';

  @override
  String get goalRecomposition => 'Body recomposition';

  @override
  String get goalEndurance => 'Endurance';

  @override
  String get goalMaintenance => 'Maintenance';

  @override
  String get expBeginner => 'beginner';

  @override
  String get expIntermediate => 'intermediate';

  @override
  String get expAdvanced => 'advanced';

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressMyTrainerLabel => 'Your personal trainer';

  @override
  String get bluegymShortsSubtitle => 'A random short';

  @override
  String get bluegymShortsAnother => 'Another short';

  @override
  String get bluegymShortsLoadFailed => 'Couldn\'t load BlueGym shorts.';

  @override
  String get bluegymShortsRetry => 'Try again';

  @override
  String progressTotalXp(String total) {
    return '$total XP total';
  }

  @override
  String progressXpToNext(int remaining, int level) {
    return '$remaining XP to level $level';
  }

  @override
  String get progressStatsNewPrs => 'New PRs';

  @override
  String get progressStatsMonthlyWorkouts => 'Workouts this month';

  @override
  String get progressStatsMonthlyVolume => 'Volume this month';

  @override
  String get progressStatsMonthlyPrs => 'PRs this month';

  @override
  String progressStreakWeeks(int count) {
    return '$count wks';
  }

  @override
  String get progressRecentPrs => 'Recent PRs';

  @override
  String get progressAllRecords => 'All records';

  @override
  String get progressNewPrBadge => 'New';

  @override
  String get progressVolumeTrend => 'Volume trend';

  @override
  String get progressTrainingCalendarTitle => 'Consistency';

  @override
  String get progressTrainingRest => 'Rest';

  @override
  String get progressTrainingSession => 'Workout';

  @override
  String progressTrainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get progressTrainingEmpty =>
      'Finish a workout and that day lights up.';

  @override
  String progressVsLastMonth(String delta) {
    return '$delta vs last month';
  }

  @override
  String get progressSameAsLastMonth => 'Same as last month';

  @override
  String get progressExerciseCurveTitle => 'One exercise over time';

  @override
  String get progressExercisePickerTitle => 'Choose an exercise';

  @override
  String get progressExerciseCurveEmpty =>
      'Finish an exercise and its weight will show up here.';

  @override
  String get progressExerciseCurveNeedAnother =>
      'Log this exercise again to see the curve.';

  @override
  String progressExerciseCurveLatest(String detail) {
    return 'Last session: $detail';
  }

  @override
  String get progressBodyTitle => 'Body';

  @override
  String progressMilestoneNext(String target) {
    return 'Next: $target';
  }

  @override
  String playerLevelTitle(int level) {
    return 'Level $level';
  }

  @override
  String playerXpProgress(int current, int total) {
    return '$current / $total XP';
  }

  @override
  String get playerLevelMax => 'Max level reached';

  @override
  String get playerLevelTierMythic => 'Mythic';

  @override
  String get playerLevelTierImmortal => 'Immortal';

  @override
  String xpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String foodGoalXpEarned(int xp) {
    return '+$xp XP for reaching 90% of your calorie goal';
  }

  @override
  String get levelUp => 'Level up!';

  @override
  String get rankUp => 'New rank!';

  @override
  String shareRankUp(String rank, int level) {
    return '⭐ Promoted to $rank! (Level $level)';
  }

  @override
  String streakXpBonus(String multiplier) {
    return 'Streak bonus ×$multiplier';
  }

  @override
  String get workouts30d => 'Workouts (30 d)';

  @override
  String get volume30d => 'Volume (30 d)';

  @override
  String get progressLast7Days => 'Last 7 days';

  @override
  String get progressAllTime => 'All time';

  @override
  String get progressWorkoutsLabel => 'Workouts';

  @override
  String get progressVolumeLabel => 'Volume';

  @override
  String get progressCaloriesLabel => 'Calories';

  @override
  String get volumePerWorkout => 'Volume per day';

  @override
  String get last10Days => 'Last 10 days';

  @override
  String get completeWorkoutsForVolume =>
      'Complete workouts to see your volume';

  @override
  String get milestonesTitle => 'Milestones';

  @override
  String get milestonesSubtitle => 'Unlock badges as you hit cumulative goals';

  @override
  String get milestoneCategoryReps => 'Reps';

  @override
  String get milestoneCategoryVolume => 'Volume';

  @override
  String get milestoneCategoryDistance => 'Distance';

  @override
  String get milestoneCategoryCalories => 'Calories';

  @override
  String get milestoneCategoryWorkouts => 'Workouts';

  @override
  String milestoneTotal(String value) {
    return 'Total: $value';
  }

  @override
  String milestoneUnlockedCount(int unlocked, int total) {
    return '$unlocked/$total';
  }

  @override
  String milestoneNextTarget(String target) {
    return 'Next goal: $target';
  }

  @override
  String milestoneDetailRemaining(String remaining, String target) {
    return '$remaining to reach $target';
  }

  @override
  String get milestoneAllUnlocked => 'All badges unlocked!';

  @override
  String get milestoneTierBronze => 'Bronze';

  @override
  String get milestoneTierSilver => 'Silver';

  @override
  String get milestoneTierGold => 'Gold';

  @override
  String get milestoneTierPlatinum => 'Platinum';

  @override
  String get milestoneTierDiamond => 'Diamond';

  @override
  String get milestoneTierMaster => 'Master';

  @override
  String get milestoneTierGrandmaster => 'Grandmaster';

  @override
  String get milestoneTierLegend => 'Legend';

  @override
  String get personalRecords => 'Personal records';

  @override
  String get all => 'All';

  @override
  String get noRecordsYet => 'Complete workouts to log PRs';

  @override
  String noRecordsForMuscle(String muscle) {
    return 'No records for $muscle';
  }

  @override
  String get oneRm => '1RM';

  @override
  String get exercisesTitle => 'Exercises';

  @override
  String get searchExercises => 'Search exercises…';

  @override
  String get smartExerciseSearchLabel => 'Smart search';

  @override
  String get smartExerciseSearchHint =>
      'Example: the front of my shoulders, with weights';

  @override
  String get smartExerciseSearching => 'Looking up exercises…';

  @override
  String get smartExerciseRecommendations => 'Recommendations';

  @override
  String get smartExerciseSearchEmpty =>
      'No exercises matched that description.';

  @override
  String exerciseCount(int count) {
    return '$count exercises';
  }

  @override
  String get allCategories => 'All';

  @override
  String get exerciseNotFound => 'Exercise not found';

  @override
  String get exerciseDetailTitle => 'Exercise';

  @override
  String get instructions => 'Instructions';

  @override
  String get watchDemoVideo => 'Watch demo video';

  @override
  String get fitforgeCatalog => 'FORGEN catalog exercise';

  @override
  String get customExerciseTag => 'Custom';

  @override
  String get customExerciseAttribution => 'Exercise you created on this device';

  @override
  String get createCustomExercise => 'Create custom exercise';

  @override
  String get myCustomExercises => 'My exercises';

  @override
  String get customExerciseName => 'Exercise name';

  @override
  String get customExerciseMuscles => 'Muscles worked';

  @override
  String get customExercisePhoto => 'Machine photo (optional)';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Gallery';

  @override
  String get customExerciseSaved => 'Custom exercise saved';

  @override
  String get customExerciseDeleted => 'Custom exercise deleted';

  @override
  String get deleteCustomExercise => 'Delete exercise';

  @override
  String get deleteCustomExerciseConfirm =>
      'Delete this custom exercise? Saved routines will keep the name.';

  @override
  String get customExerciseNameRequired => 'Enter a name for the exercise';

  @override
  String get customExerciseMusclesRequired =>
      'Select at least one muscle group';

  @override
  String get customExerciseLimitReached =>
      'Custom exercise limit reached (100)';

  @override
  String get customExercisePerArmWeight => 'Weight per arm';

  @override
  String get customExercisePerArmWeightHint =>
      'Log each dumbbell or side separately. Volume counts both arms (×2).';

  @override
  String weightPerArm(String unit) {
    return '$unit (per arm)';
  }

  @override
  String get wgerAttribution => 'Images and videos from wger.de (CC-BY-SA)';

  @override
  String get gymVisualAttribution =>
      'Illustrations © Gym visual — gymvisual.com';

  @override
  String get cloudCatalogSearching => 'Searching extended catalog…';

  @override
  String get cloudCatalogSearchHint =>
      'Type 2+ letters or pick a muscle group to browse 1100+ exercises from the extended catalog.';

  @override
  String get cloudCatalogLoadMore => 'Load more';

  @override
  String get cloudCatalogSearchError =>
      'Could not load the extended catalog. Check your connection.';

  @override
  String get loadingImage => 'Loading image…';

  @override
  String get metricWeight => 'Weight';

  @override
  String get metricBmi => 'Body mass index';

  @override
  String get metricBodyFat => 'Body fat';

  @override
  String get metricSkeletalMuscle => 'Skeletal muscle';

  @override
  String get metricFatFreeMass => 'Fat-free body weight';

  @override
  String get metricSubcutaneousFat => 'Subcutaneous fat';

  @override
  String get metricVisceralFat => 'Visceral fat';

  @override
  String get metricBodyWater => 'Body water';

  @override
  String get metricMuscleMass => 'Muscle mass';

  @override
  String get metricBoneMass => 'Bone mass';

  @override
  String get metricProtein => 'Protein';

  @override
  String get metricBmr => 'Basal metabolic rate';

  @override
  String get metricCalculatedAutomatically => 'Calculated automatically';

  @override
  String get bodyMetricColorLegendTitle => 'Color legend';

  @override
  String get bodyMetricColorLegendNote =>
      'Applies to weight, BMI, body fat, and subcutaneous fat.';

  @override
  String get bodyMetricHealthVeryLow => 'Very low';

  @override
  String get bodyMetricHealthLow => 'Low';

  @override
  String get bodyMetricHealthAppropriate => 'Appropriate';

  @override
  String get bodyMetricHealthIdeal => 'Ideal';

  @override
  String get bodyMetricHealthHigh => 'High';

  @override
  String get bodyMetricHealthVeryBad => 'Very high';

  @override
  String get metricMetabolicAge => 'Metabolic age';

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleBiceps => 'Biceps';

  @override
  String get muscleTriceps => 'Triceps';

  @override
  String get muscleLegs => 'Legs';

  @override
  String get muscleGlutes => 'Glutes';

  @override
  String get muscleAbs => 'Abs';

  @override
  String get muscleForearms => 'Forearms';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleCalves => 'Calves';

  @override
  String get workoutTitle => 'Workout';

  @override
  String get routinesTitle => 'Routines';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get socialTitle => 'Social';

  @override
  String get socialHeroTitle => 'Your circle';

  @override
  String get socialHeroSubtitle => 'Train together, climb together';

  @override
  String socialHeroFriends(int count) {
    return '$count friends';
  }

  @override
  String socialHeroPending(int count) {
    return '$count pending';
  }

  @override
  String socialHeroRank(int rank) {
    return '#$rank among friends';
  }

  @override
  String socialHeroRankGlobal(int rank) {
    return '#$rank global';
  }

  @override
  String get socialHeroNoRank => 'Compete with your friends';

  @override
  String get socialTabFriends => 'Friends';

  @override
  String get socialTabFeed => 'Feed';

  @override
  String get socialTabLeaderboards => 'Leaderboards';

  @override
  String get feedEmptyTitle => 'Your feed is empty';

  @override
  String get feedEmptySubtitle =>
      'When you or friends work out, level up, unlock badges, or post updates, you\'ll see it here. Posts last one week.';

  @override
  String get feedExpiryHint => 'Only posts from the last week are shown.';

  @override
  String get feedLongPressToReact => 'Long-press a post to react.';

  @override
  String feedUserPost(String name, String text) {
    return '$name: $text';
  }

  @override
  String feedUserPostSelf(String text) {
    return '$text';
  }

  @override
  String feedUserPostMedia(String name) {
    return '$name shared an update';
  }

  @override
  String get feedUserPostMediaSelf => 'You shared an update';

  @override
  String get feedComposeTitle => 'New post';

  @override
  String get feedComposePublish => 'Post';

  @override
  String get feedComposePublished => 'Posted to your feed';

  @override
  String feedComposeFailed(String error) {
    return 'Could not post: $error';
  }

  @override
  String get feedComposeEmpty => 'Add text, a photo, or a recent PR';

  @override
  String get feedComposeTextTooLong => 'Text must be 500 characters or less';

  @override
  String get feedComposeImageTooLarge => 'Image is too large after compression';

  @override
  String get feedComposeAddPhoto => 'Choose photo';

  @override
  String get feedComposeTakePhoto => 'Take photo';

  @override
  String get feedComposeAttachPr => 'Attach recent PR';

  @override
  String get feedComposeNoPrs => 'You don\'t have any personal records yet';

  @override
  String get feedComposeNoRecentPrs => 'No PRs from the last 30 days';

  @override
  String get feedComposeCompressionHint =>
      'Photos are compressed before upload to save storage.';

  @override
  String get feedPostDetailTitle => 'Post';

  @override
  String get feedPostNotFound => 'This post is no longer available.';

  @override
  String feedCommentsTitle(int count) {
    return 'Comments ($count)';
  }

  @override
  String get feedCommentsEmpty => 'No comments yet. Be the first!';

  @override
  String get feedCommentHint => 'Write a comment…';

  @override
  String feedCommentFailed(String error) {
    return 'Could not post comment: $error';
  }

  @override
  String feedCommentCount(int count) {
    return '$count comments';
  }

  @override
  String get feedCommentsUnavailable =>
      'Comments are not available on older posts.';

  @override
  String get feedTapToComment => 'Tap a post to view comments.';

  @override
  String get feedLongPressCommentToReact => 'Long-press a comment to react.';

  @override
  String get feedDeletePostTitle => 'Delete post';

  @override
  String get feedDeletePostBody =>
      'This post will be removed from everyone\'s feed.';

  @override
  String get feedPostDeleted => 'Post deleted';

  @override
  String get feedDeleteCommentTitle => 'Delete comment';

  @override
  String get feedDeleteCommentBody => 'Remove this comment permanently?';

  @override
  String get feedCommentDeleted => 'Comment deleted';

  @override
  String feedMilestoneUnlock(String name, String category, String tier) {
    return '$name unlocked $category badge — $tier';
  }

  @override
  String feedLevelUp(String name, int level) {
    return '$name reached level $level';
  }

  @override
  String feedPrUnlock(String name, String exercise, String value) {
    return '$name set a new PR on $exercise: $value';
  }

  @override
  String feedPrUnlockSelf(String exercise, String value) {
    return 'You set a new PR on $exercise: $value';
  }

  @override
  String feedMilestoneUnlockSelf(String category, String tier) {
    return 'You unlocked the $category badge — $tier';
  }

  @override
  String feedLevelUpSelf(int level) {
    return 'You reached level $level';
  }

  @override
  String feedWorkoutCompletedSelf(String workout) {
    return 'You completed \"$workout\"';
  }

  @override
  String get feedSharePrTitle => 'Share to feed';

  @override
  String get feedSharePrSubtitle =>
      'Choose which records friends can see. They publish when you close this screen.';

  @override
  String feedPrShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count records shared to your friends\' feed',
      one: '1 record shared to your friends\' feed',
    );
    return '$_temp0';
  }

  @override
  String get feedPrShareFailed =>
      'Couldn\'t share to the feed. Please try again.';

  @override
  String get leaderboardLoadMore => 'Show more';

  @override
  String get leaderboardsTitle => 'Leaderboards';

  @override
  String get leaderboardScopeFriends => 'Friends';

  @override
  String get leaderboardScopeGlobal => 'Global';

  @override
  String get leaderboardMetricLevel => 'Level';

  @override
  String get leaderboardEmpty => 'No data in this leaderboard yet.';

  @override
  String get leaderboardYourPosition => 'Your position';

  @override
  String get leaderboardPeriodWeek => 'Week';

  @override
  String get leaderboardPeriodMonth => 'Month';

  @override
  String get leaderboardPeriodAll => 'All time';

  @override
  String leaderboardPeriodXp(int xp) {
    return '$xp XP';
  }

  @override
  String rankYou(String name) {
    return '$name (you)';
  }

  @override
  String get loginTagline => 'Forge your best self';

  @override
  String get createAccount => 'Create account';

  @override
  String get signIn => 'Sign in';

  @override
  String get name => 'Name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get resetPasswordTitle => 'New password';

  @override
  String get resetPasswordSubtitle =>
      'Choose a secure password for your FORGEN account.';

  @override
  String get newPassword => 'New password';

  @override
  String get resetPasswordAction => 'Update password';

  @override
  String get resetPasswordSuccess => 'Password updated successfully';

  @override
  String get resetPasswordFailed =>
      'Could not update your password. Request a new link and try again.';

  @override
  String get resetPasswordTooShort => 'Password must be at least 6 characters';

  @override
  String get enter => 'Sign in';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get googleSignInCancelled => 'Google sign-in was cancelled';

  @override
  String get googleSignInFailed => 'Could not sign in with Google. Try again.';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get appleSignInCancelled => 'Apple sign-in was cancelled';

  @override
  String get appleSignInFailed => 'Could not sign in with Apple. Try again.';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get completeSecurityVerification =>
      'Complete the security verification';

  @override
  String get turnstileRetry => 'Try again';

  @override
  String get authError =>
      'Authentication error. Check your details and try again.';

  @override
  String get enterEmailFirst => 'Enter your email first';

  @override
  String get passwordResetSent => 'We sent you a link to reset your password';

  @override
  String get passwordResetFailed => 'Could not send the recovery email';

  @override
  String get haveAccountSignIn => 'Already have an account? Sign in';

  @override
  String get noAccountSignUp => 'Don\'t have an account? Sign up';

  @override
  String get history => 'History';

  @override
  String get noWorkoutsYet => 'No workouts yet. Start today!';

  @override
  String get startToday => 'Start today';

  @override
  String get viewFullHistory => 'View full history';

  @override
  String get activeWorkout => 'Workout in progress';

  @override
  String get streakLabel => 'Streak';

  @override
  String get streakWeekly => 'Streak (≥4/wk)';

  @override
  String get streakWeeksSubtitle => 'weeks on streak (≥4/wk)';

  @override
  String get thisWeek => 'This week';

  @override
  String weeklyWorkoutsSubtitle(int goal) {
    return 'of $goal workouts this week';
  }

  @override
  String get trainHeroReadyTitle => 'Ready to train?';

  @override
  String get trainHeroGoalMetTitle => 'Weekly goal crushed!';

  @override
  String trainHeroStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count week streak!',
      one: '1 week streak!',
    );
    return '$_temp0';
  }

  @override
  String trainWorkoutsRemaining(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: '$remaining workouts left this week',
      one: '1 workout left this week',
    );
    return '$_temp0';
  }

  @override
  String trainWeeklyProgress(int current, int goal) {
    return '$current of $goal this week';
  }

  @override
  String get trainSuggestedTitle => 'Suggested next workout';

  @override
  String get trainSuggestedLastRoutine => 'Pick up your last routine';

  @override
  String get trainSuggestedRecovery => 'Muscles are ready for this session';

  @override
  String get trainSuggestedDefault => 'A solid place to start';

  @override
  String get trainStartSuggested => 'Start workout';

  @override
  String get recoveryViewDetail => 'View details';

  @override
  String get recoveryTopFatigued => 'Most fatigued';

  @override
  String get recoveryDetailTitle => 'Muscle recovery';

  @override
  String get trainRecentWorkouts => 'Recent';

  @override
  String get trainSwipeRepeat => 'Repeat';

  @override
  String get trainVolumePr => 'Top volume';

  @override
  String get startWorkout => 'Start workout';

  @override
  String get startingWorkout => 'Starting workout…';

  @override
  String get logPastWorkout => 'Log past workout';

  @override
  String get logPastWorkoutSubtitle =>
      'Sets and duration for a workout you already did';

  @override
  String get logPastWorkoutTitle => 'Log workout';

  @override
  String get logPastFreeWorkout => 'Free workout (past)';

  @override
  String get logPastDurationLabel => 'Duration (min)';

  @override
  String get logPastDateLabel => 'Date';

  @override
  String get logPastSave => 'Save workout';

  @override
  String get logPastNeedCompletedSets => 'Mark at least one set as completed';

  @override
  String logPastDurationInvalid(int min, int max) {
    return 'Duration must be between $min and $max min';
  }

  @override
  String get logPastActiveWorkoutExists =>
      'Finish your active workout before logging a past one';

  @override
  String logPastSaveFailed(String message) {
    return 'Could not save: $message';
  }

  @override
  String get logPastSaving => 'Saving workout…';

  @override
  String get logPastAddSet => 'Add set';

  @override
  String get logPastMarkAllDone => 'Mark entire routine as done';

  @override
  String get logPastNoGymRoutines => 'No gym routines to log';

  @override
  String startWorkoutError(String message) {
    return 'Could not start workout: $message';
  }

  @override
  String get freeWorkout => 'Free workout';

  @override
  String get loadingRoutines => 'Loading routines...';

  @override
  String exercisesInRoutine(int count) {
    return '$count exercises';
  }

  @override
  String get noWorkoutsRegistered => 'No workouts recorded';

  @override
  String get workoutSummaryNotFound => 'That workout could not be found.';

  @override
  String get loadingWorkoutSummary => 'Loading workout summary…';

  @override
  String get shareImageFallback => 'Could not generate the image.';

  @override
  String shareStoryNewRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new records',
      one: '1 new record',
    );
    return '$_temp0';
  }

  @override
  String get shareStoryStations => 'Stations';

  @override
  String shareStoryExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String get summaryTitle => 'Summary';

  @override
  String get workoutFinishPhotoSkip => 'Skip';

  @override
  String get workoutFinishPhotoCapture => 'Take photo';

  @override
  String get workoutFinishPhotoGallery => 'Choose from gallery';

  @override
  String get workoutFinishPhotoSwitchCamera => 'Switch camera';

  @override
  String get workoutFinishPhotoRetake => 'Retake';

  @override
  String get workoutFinishPhotoUse => 'Use photo';

  @override
  String get workoutFinishPhotoUnavailable =>
      'The camera couldn\'t open. You can choose a photo from the gallery or skip.';

  @override
  String get summaryWorkoutComplete => 'Workout complete!';

  @override
  String summaryVolumeUp(String percent) {
    return '+$percent% volume vs last time';
  }

  @override
  String get summaryMusclesTrained => 'Muscles trained';

  @override
  String get summaryPersonalRecords => 'New personal records';

  @override
  String get summaryPersonalRecordBadge => 'PR';

  @override
  String get summaryExerciseImproved => 'Better than last time';

  @override
  String get summaryUpdateRoutineTitle => 'Update routine';

  @override
  String summaryUpdateRoutineSubtitle(String name) {
    return '\"$name\" will match this workout: swapped, added, or removed exercises. Weights, sets, and reps stay for the ones that remain.';
  }

  @override
  String get summaryUpdateRoutineCheckbox =>
      'Update the exercises in my routine';

  @override
  String get summaryRoutineStructureUnchanged =>
      'The routine already matches this workout. Weights, sets, and reps are already kept for next time.';

  @override
  String get summaryCreateRoutineTitle => 'Save as routine';

  @override
  String get summaryCreateRoutineSubtitle =>
      'Turn this free workout into a reusable routine.';

  @override
  String get summaryCreateRoutineCheckbox =>
      'Create a routine from this workout';

  @override
  String summaryRoutineUpdated(String name) {
    return 'Routine \"$name\" updated.';
  }

  @override
  String get summaryRoutineCreated =>
      'Routine created. You can adjust it in the editor.';

  @override
  String summaryRoutineFromWorkoutName(String name) {
    return '$name (routine)';
  }

  @override
  String get duplicate => 'Duplicate';

  @override
  String routineDuplicateName(String name) {
    return '$name (copy)';
  }

  @override
  String vsLastTime(String name) {
    return 'vs last time ($name)';
  }

  @override
  String get exercisesCompleted => 'Exercises completed';

  @override
  String setsReps(int sets, int reps) {
    return '$sets sets · $reps reps';
  }

  @override
  String best(String value) {
    return 'best: $value';
  }

  @override
  String get today => 'Today';

  @override
  String get before => 'Before';

  @override
  String recordLabel(String name) {
    return 'Record: $name';
  }

  @override
  String durationMinutesExercises(int minutes, int count) {
    return '$minutes min · $count exercises';
  }

  @override
  String get caloriesBurned => 'Calories';

  @override
  String caloriesKcal(int value) {
    return '$value kcal';
  }

  @override
  String get caloriesEstimateNote =>
      'Estimated active calories after subtracting resting energy.';

  @override
  String get caloriesEstimateDefaultWeight =>
      'Estimate uses a 70 kg reference weight. Add your weight in Profile for better accuracy.';

  @override
  String get energyConfidenceLow => 'Low confidence';

  @override
  String get energyConfidenceMedium => 'Moderate confidence';

  @override
  String get energyConfidenceHigh => 'High confidence';

  @override
  String get training => 'Training';

  @override
  String get finish => 'Finish';

  @override
  String get cancelWorkout => 'Cancel';

  @override
  String get cancelWorkoutTitle => 'Cancel workout?';

  @override
  String get cancelWorkoutMessage =>
      'This workout will be deleted and won\'t appear in your history. This can\'t be undone.';

  @override
  String get cancelWorkoutConfirm => 'Cancel workout';

  @override
  String get cancelWorkoutBack => 'Back';

  @override
  String get workoutCancelled => 'Workout cancelled';

  @override
  String cancelWorkoutFailed(String message) {
    return 'Could not cancel workout: $message';
  }

  @override
  String get leaveActiveWorkoutTitle => 'Leave workout?';

  @override
  String get leaveActiveWorkoutMessage =>
      'Your progress is saved. You can resume from Workouts.';

  @override
  String get leaveActiveWorkoutConfirm => 'Leave';

  @override
  String get viewList => 'View list';

  @override
  String get backToMenu => 'Menu';

  @override
  String get exerciseList => 'Exercise list';

  @override
  String get noActiveWorkout => 'No active workout';

  @override
  String get addSet => 'Add set';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get endTraining => 'End Training';

  @override
  String get confirmEndTrainingMessage =>
      'Are you sure you want to finish this workout?';

  @override
  String exerciseProgress(int current, int total) {
    return 'Exercise $current of $total';
  }

  @override
  String exerciseAdded(String name) {
    return '$name added';
  }

  @override
  String get addingExercise => 'Adding exercise…';

  @override
  String get exerciseRemoved => 'Exercise removed';

  @override
  String exerciseDeleteFailed(String message) {
    return 'Could not remove: $message';
  }

  @override
  String changedTo(String name) {
    return 'Changed to $name';
  }

  @override
  String finishFailed(String message) {
    return 'Could not finish: $message';
  }

  @override
  String get workoutIdlePaused => 'Timer paused: no sets logged for a while.';

  @override
  String get workoutIdleResume => 'Resume';

  @override
  String workoutDurationTrimmed(int minutes) {
    return 'We set the session to $minutes min because the timer kept running with no sets.';
  }

  @override
  String get weightRequired => 'Enter weight before marking the set as done';

  @override
  String get weightAdditionalSuffix => '(+ extra)';

  @override
  String get weightPerArmSuffix => '(per arm)';

  @override
  String get weightPerLegSuffix => '(per leg)';

  @override
  String get loadModePerArm => 'Per arm';

  @override
  String get loadModePerLeg => 'Per leg';

  @override
  String get loadModeCombinedLeg => 'Both legs';

  @override
  String get loadModeCombined => 'Combined';

  @override
  String get loadModeToggleHint =>
      'Toggle if you work both sides together or one at a time';

  @override
  String get sessionUnitToggleHint =>
      'Unit for this machine (does not change your profile)';

  @override
  String get sessionUnitKg => 'kg';

  @override
  String get sessionUnitLb => 'lb';

  @override
  String bodyweightLoadHint(String weight) {
    return 'Your body weight ($weight) counts by default. The field is extra load.';
  }

  @override
  String bodyweightPartialLoadHint(String weight, String percent) {
    return 'Counts $percent% of your body weight ($weight). The field is extra load.';
  }

  @override
  String get bodyweightAddedLoadHint =>
      'This exercise uses a portion of your body weight. The field is optional extra load.';

  @override
  String get bodyweightLoadHintNoWeight =>
      'This exercise uses your body weight. The field is optional extra load.';

  @override
  String effectiveWeightLabel(String weight) {
    return 'Total weight: $weight';
  }

  @override
  String get reportExerciseProblem => 'Report a problem with this exercise';

  @override
  String get exerciseReportTitle => 'Report a problem';

  @override
  String get exerciseReportSubmit => 'Submit report';

  @override
  String get exerciseReportThanks => 'Thanks, we\'ll review your report';

  @override
  String get exerciseReportWrongMetrics => 'Wrong metrics (weight/reps)';

  @override
  String get exerciseReportWrongGif => 'Wrong image or GIF';

  @override
  String get exerciseReportWrongName => 'Wrong name or translation';

  @override
  String get exerciseReportWrongMuscles => 'Wrong muscles or category';

  @override
  String get exerciseReportOther => 'Other';

  @override
  String get exerciseReportNotes => 'Details (optional)';

  @override
  String get repsRequired => 'Enter the reps';

  @override
  String get distanceRequired => 'Enter the distance in meters';

  @override
  String get distanceMetersLabel => 'm';

  @override
  String setDeleteFailed(String message) {
    return 'Could not delete set: $message';
  }

  @override
  String get exerciseHistory => 'Exercise history';

  @override
  String get reps => 'Reps';

  @override
  String get done => 'Done';

  @override
  String get rirPickerTitle => 'How many more reps could you have done?';

  @override
  String get rirPickerSubtitle =>
      'Optional. It is saved on the set and does not change the next set\'s weight.';

  @override
  String get rirPickerRepsLeft => 'reps left';

  @override
  String get rirPickerSkip => 'Skip';

  @override
  String setRirCaption(String value) {
    return 'RIR $value';
  }

  @override
  String get newRoutine => 'New routine';

  @override
  String get newRoutineGroup => 'New group';

  @override
  String get routineGroupName => 'Group name';

  @override
  String get routineGroupNameRequired => 'Enter a name for the group.';

  @override
  String get routineGroupsRequirePlan =>
      'Routine groups are included in Gymrat and Gymrat Pro.';

  @override
  String routineGroupLimit(int max) {
    return 'You can create up to $max groups.';
  }

  @override
  String get routineGroupUngrouped => 'Ungrouped';

  @override
  String get routineMoveToGroup => 'Move to group';

  @override
  String get routineGroupRename => 'Rename group';

  @override
  String get routineGroupDelete => 'Delete group';

  @override
  String get routineGroupDeleteConfirm =>
      'The routines in this group will also be deleted.';

  @override
  String get routineGroupEmpty => 'This group has no routines yet.';

  @override
  String get routineGroupDuplicateName =>
      'You already have a group with that name.';

  @override
  String get smartRoutine => 'Smart routine';

  @override
  String get smartRoutineHint =>
      'Pick specific muscles. Exercises you already do come first, then the most common gym staples.';

  @override
  String get smartRoutineGenerate => 'Build routine';

  @override
  String get smartRoutineNeedSelection => 'Pick at least one muscle.';

  @override
  String get smartRoutineNoExercises => 'No exercises match that selection.';

  @override
  String get generateWithAi => 'Generate with AI';

  @override
  String get noRoutines => 'No routines yet';

  @override
  String get createRoutine => 'Create routine';

  @override
  String get generateAiRoutineTitle => 'Generate routine with AI';

  @override
  String get targetMuscles => 'Muscles (e.g. Chest, Triceps)';

  @override
  String get durationMin => 'Duration (min)';

  @override
  String get routineGenerated => 'Routine generated and saved';

  @override
  String alreadyInRoutine(String name) {
    return '\"$name\" is already in the routine';
  }

  @override
  String get editRoutine => 'Edit routine';

  @override
  String get routineName => 'Routine name';

  @override
  String get description => 'Description';

  @override
  String get discard => 'Discard';

  @override
  String get routineDiscarded => 'Routine discarded';

  @override
  String get routineSaved => 'Routine saved to My routines';

  @override
  String routineSavedNamed(String name) {
    return '\"$name\" saved to Routines';
  }

  @override
  String get routineFavorite => 'Mark as favorite';

  @override
  String get routineUnfavorite => 'Remove from favorites';

  @override
  String routineFavoritesMax(int max) {
    return 'You can only have $max favorite routines on your profile';
  }

  @override
  String get friendFavoriteRoutines => 'Favorite routines';

  @override
  String get noFavoriteRoutinesFriend =>
      'This user has no public favorite routines';

  @override
  String get previewRoutine => 'Preview routine';

  @override
  String get saveRoutine => 'Save routine';

  @override
  String get shareRoutine => 'Share routine';

  @override
  String get shareRoutineTitle => 'Send routine to a friend';

  @override
  String get shareRoutineSelectFriend =>
      'Select a friend to send this routine to';

  @override
  String shareRoutineSent(String name) {
    return 'Routine sent to $name';
  }

  @override
  String shareRoutineFailed(String message) {
    return 'Could not share: $message';
  }

  @override
  String get shareRoutineNoFriends => 'Add friends to share routines';

  @override
  String get routineShareAccepted => 'Routine saved to your library';

  @override
  String get routineShareDeclined => 'Routine share declined';

  @override
  String get routineShareUnavailable =>
      'This share request is no longer available';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String saveFailed(String message) {
    return 'Could not save: $message';
  }

  @override
  String moreExercises(int count) {
    return '+ $count more exercises';
  }

  @override
  String exercisesSection(int count) {
    return 'Exercises ($count)';
  }

  @override
  String get add => 'Add';

  @override
  String get coachTitle => 'AI Coach';

  @override
  String get coachWelcome => 'Your personal AI trainer';

  @override
  String get coachWelcomeHint =>
      'Ask for a routine and save it when you\'re ready.\nSet up your API key in Profile.';

  @override
  String coachDailyLimitReached(int limit) {
    return 'You\'ve reached today\'s limit of $limit AI Coach messages. Upgrade for more.';
  }

  @override
  String coachDailyLimitRemaining(int remaining, int limit) {
    return '$remaining of $limit messages today';
  }

  @override
  String routineLimitReached(int limit) {
    return 'You\'ve reached your plan\'s limit of $limit saved routines. Upgrade to save more.';
  }

  @override
  String routineLimitUsage(int used, int limit) {
    return '$used of $limit routines saved';
  }

  @override
  String get coachAskHint => 'Ask a question or request a routine…';

  @override
  String coachMessageCharCounter(int current, int max) {
    return '$current of $max characters';
  }

  @override
  String inputCharLimitTrimmed(int max) {
    return 'The text was shortened to the $max character limit.';
  }

  @override
  String get coachRoutineReady =>
      'Here is your routine. Review it and tap Save when ready.';

  @override
  String coachRoutinesReady(int count) {
    return 'Here are your $count routines for the week. Review each one and save the ones you want.';
  }

  @override
  String get coachRoutineTooFewExercises =>
      'Could not build a varied routine from the catalog. Try again or specify target muscles.';

  @override
  String get coachRoutineFailed =>
      'Could not generate the routine. Try being more specific (muscles and duration).';

  @override
  String get aiConnectionError => 'Connection error. Please try again.';

  @override
  String get coachNoRoutineToSave =>
      'There is no pending routine to save. Ask me to create one first.';

  @override
  String get coachSuggestion1 => 'How did my last workout go?';

  @override
  String get coachSuggestion2 => 'How is my protein looking today?';

  @override
  String get coachSuggestion3 => 'Make me a back and biceps routine to save';

  @override
  String get coachSuggestion4 => 'When should I rest each muscle group?';

  @override
  String get requestSent => 'Request sent';

  @override
  String requestFailed(String message) {
    return 'Could not send: $message';
  }

  @override
  String searchFailed(String message) {
    return 'Search failed: $message';
  }

  @override
  String get markRead => 'Mark read';

  @override
  String get notifications => 'Notifications';

  @override
  String get pendingRequests => 'Pending requests';

  @override
  String get wantsToBeFriend => 'Wants to be your friend';

  @override
  String get requestSentLabel => 'Request sent';

  @override
  String friendsCount(int count) {
    return 'Friends ($count)';
  }

  @override
  String get searchFriendsHint => 'Search by email or name…';

  @override
  String get removeFriendTitle => 'Remove friend';

  @override
  String removeFriendBody(String name) {
    return 'Remove $name from your list?';
  }

  @override
  String get muteFriend => 'Mute';

  @override
  String get unmuteFriend => 'Unmute';

  @override
  String get friendMutedLabel => 'Muted';

  @override
  String friendMuted(String name) {
    return '$name muted';
  }

  @override
  String friendUnmuted(String name) {
    return '$name unmuted';
  }

  @override
  String get friendWorkoutNotify =>
      'When a friend completes a workout, we\'ll notify you here.';

  @override
  String get socialNotificationsEmpty =>
      'No notifications yet. Comments, reactions, friend requests, and routine shares will appear here.';

  @override
  String get friendRequestAccepted => 'Friend request accepted.';

  @override
  String get friendRequestDeclined => 'Friend request declined.';

  @override
  String get friendRequestUnavailable => 'This request is no longer pending.';

  @override
  String get noProfileAccess =>
      'You don\'t have access to this profile or you\'re not friends.';

  @override
  String levelLabel(String level) {
    return 'Level: $level';
  }

  @override
  String get noRecordsFriend => 'No personal records yet.';

  @override
  String get muscleRecovery => 'Muscle recovery';

  @override
  String get recoveryHint => 'Based on your recent workouts · 48 h recovery';

  @override
  String get rest => 'Rest';

  @override
  String restRemaining(int seconds) {
    return '${seconds}s remaining';
  }

  @override
  String get skip => 'Skip';

  @override
  String get minus15s => '-15s';

  @override
  String get plus15s => '+15s';

  @override
  String get customRest => 'Custom rest';

  @override
  String get cardioDuration => 'Time';

  @override
  String get cardioSecondsShort => 'sec';

  @override
  String get cardioDistance => 'Distance';

  @override
  String get cardioIncline => 'Incline %';

  @override
  String get cardioDifficulty => 'Difficulty level';

  @override
  String get cardioSteps => 'Steps';

  @override
  String get cardioMetricRequired => 'Enter at least one cardio metric';

  @override
  String cardioSetLabel(int number) {
    return 'Interval $number';
  }

  @override
  String get cardioPrDistance => 'Max distance';

  @override
  String get cardioPrDuration => 'Max duration';

  @override
  String get cardioPrSteps => 'Max steps';

  @override
  String get cardioPrIncline => 'Max incline';

  @override
  String get cardioPrDifficulty => 'Max difficulty';

  @override
  String get exerciseTypeStrength => 'Strength';

  @override
  String get exerciseTypeCardio => 'Cardio';

  @override
  String get cardioPresetTreadmill => 'Treadmill';

  @override
  String get cardioPresetElliptical => 'Elliptical';

  @override
  String get cardioPresetBike => 'Bike / spinning';

  @override
  String get cardioPresetStair => 'Stair climber';

  @override
  String get cardioPresetRowing => 'Rowing';

  @override
  String get cardioPresetCustom => 'Custom';

  @override
  String get cardioMetricsLabel => 'Metrics to log';

  @override
  String get secondsLabel => 'Seconds';

  @override
  String get customRestChip => 'Custom';

  @override
  String restSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get addExercise => 'Add exercise';

  @override
  String get reorderExercise => 'Drag to reorder';

  @override
  String get superset => 'Superset';

  @override
  String get circuit => 'Circuit';

  @override
  String supersetRound(int current, int total) {
    return 'Round $current of $total';
  }

  @override
  String get joinSuperset => 'Join with next';

  @override
  String get leaveSuperset => 'Remove from superset';

  @override
  String get leaveCircuit => 'Remove from circuit';

  @override
  String get supersetRounds => 'Rounds';

  @override
  String supersetRoundsCount(int count) {
    return '$count rounds';
  }

  @override
  String get searchByMuscle => 'Search by name, muscle or category…';

  @override
  String get searchExercise => 'Search exercise…';

  @override
  String inRoutine(int count) {
    return 'In routine ($count)';
  }

  @override
  String get allGroups => 'All groups';

  @override
  String get noSearchInRoutine =>
      'No exercises in your routine match the search.';

  @override
  String get noExercisesFound => 'No exercises found.';

  @override
  String get noResults => 'No results';

  @override
  String get swapSimilar => 'Swap for similar';

  @override
  String get noSimilarFound =>
      'No similar exercises found.\nTry adding one manually.';

  @override
  String get remove => 'Remove';

  @override
  String get noSets => 'No sets';

  @override
  String get historyTitle => 'History';

  @override
  String get noExerciseHistory => 'No previous history for this exercise.';

  @override
  String exerciseHistoryLoggedAs(String name) {
    return 'Logged as: $name';
  }

  @override
  String get loadingHistory => 'Loading history…';

  @override
  String lastSessionChip(String detail) {
    return 'Last: $detail';
  }

  @override
  String setLine(int n, String detail) {
    return 'Set $n: $detail';
  }

  @override
  String repsOnly(int reps) {
    return '$reps reps';
  }

  @override
  String get apiKeySaved => 'API key saved securely on this device';

  @override
  String get apiKeyDeleted => 'API key deleted';

  @override
  String get apiKeysTitle => 'API Keys';

  @override
  String get apiKeyPrivacy =>
      'Your API key is stored only on this device (secure storage). It is never sent to our servers. AI calls go directly to OpenAI or Google.';

  @override
  String get saveApiKey => 'Save API Key';

  @override
  String get deleteApiKey => 'Delete API Key';

  @override
  String get openAiHint => 'Get your key at platform.openai.com';

  @override
  String get geminiHint => 'Get your key at aistudio.google.com';

  @override
  String get openAiKey => 'OpenAI API Key';

  @override
  String get geminiKey => 'Gemini API Key';

  @override
  String get claudeKey => 'Claude API Key';

  @override
  String get claudeHint =>
      'Get your key at console.anthropic.com (API billing, not Claude Pro).';

  @override
  String get claudeApiNote =>
      'Claude Pro chat subscription does not include an API key. Create one in Anthropic Console and pay per use.';

  @override
  String get apiGuidesTitle => 'Step-by-step guides';

  @override
  String get apiGuidesSubtitle =>
      'First time? Follow these guides. You can also open the full PDF.';

  @override
  String get apiGuideOpenPortal => 'Open official site';

  @override
  String get apiGuideOpenPdf => 'View PDF guide';

  @override
  String get openAiGuideTitle => 'How to get your OpenAI API Key';

  @override
  String get openAiGuidePortal => 'platform.openai.com/api-keys';

  @override
  String get openAiGuideStep1 =>
      'Open platform.openai.com in your browser and sign up or log in with your email.';

  @override
  String get openAiGuideStep2 =>
      'Verify your email if it\'s your first time. OpenAI may ask for a phone number for security.';

  @override
  String get openAiGuideStep3 =>
      'Go to API keys: platform.openai.com/api-keys (sidebar → API keys).';

  @override
  String get openAiGuideStep4 =>
      'Click «Create new secret key». Name it something you\'ll recognize, e.g. «FORGEN».';

  @override
  String get openAiGuideStep5 =>
      'Copy the key as soon as it appears. It\'s shown only once; if you lose it, create a new one.';

  @override
  String get openAiGuideStep6 =>
      'OpenAI may require adding a payment method in Billing before using the API (pay-as-you-go).';

  @override
  String get openAiGuideStep7 =>
      'Return to FORGEN, paste the key above, select OpenAI, and tap «Save API Key».';

  @override
  String get geminiGuideTitle => 'How to get your Gemini API Key (Google)';

  @override
  String get geminiGuidePortal => 'aistudio.google.com/apikey';

  @override
  String get geminiGuideStep1 =>
      'Open aistudio.google.com in your browser and sign in with your Google account.';

  @override
  String get geminiGuideStep2 =>
      'If it\'s your first time, accept the Google AI Studio terms when prompted.';

  @override
  String get geminiGuideStep3 =>
      'Go to API keys: aistudio.google.com/apikey (menu «Get API key»).';

  @override
  String get geminiGuideStep4 =>
      'Click «Create API key». You can create a new Google Cloud project or use an existing one.';

  @override
  String get geminiGuideStep5 =>
      'Copy the generated API key. Store it safely and never share it publicly.';

  @override
  String get geminiGuideStep6 =>
      'Google offers a free tier with usage limits. Check the console if you need details.';

  @override
  String get geminiGuideStep7 =>
      'Return to FORGEN, paste the key above, select Gemini, and tap «Save API Key».';

  @override
  String get claudeGuideTitle => 'How to get your Claude API Key (Anthropic)';

  @override
  String get claudeGuidePortal => 'console.anthropic.com/settings/keys';

  @override
  String get claudeGuideStep1 =>
      'Open console.anthropic.com and sign in (separate from claude.ai chat if you only use the chat app).';

  @override
  String get claudeGuideStep2 =>
      'Go to Settings → API Keys (console.anthropic.com/settings/keys).';

  @override
  String get claudeGuideStep3 =>
      'Click «Create Key», name it (e.g. FORGEN), and confirm.';

  @override
  String get claudeGuideStep4 =>
      'Copy the generated key. It is shown only once; store it safely.';

  @override
  String get claudeGuideStep5 =>
      'Anthropic bills API usage separately (your Claude Pro chat plan does not cover API calls).';

  @override
  String get claudeGuideStep6 =>
      'Return to FORGEN, paste the key, select Claude, and tap «Save API Key».';

  @override
  String setsRepsBest(int sets, int reps, String weight) {
    return '$sets sets · $reps reps · best: $weight';
  }

  @override
  String get recordVolume => 'Volume';

  @override
  String get recordReps => 'Reps';

  @override
  String get recordMaxWeight => 'Max weight';

  @override
  String exercisesAndMuscles(int exercises, int muscles) {
    return '$exercises exercises · $muscles muscles';
  }

  @override
  String seriesCompleted(int total) {
    return '$total sets · Completed';
  }

  @override
  String seriesProgress(int total, int done) {
    return '$total sets · $done/$total done';
  }

  @override
  String seriesWithWeight(int total, String weight, int reps) {
    return '$total sets · $weight × $reps';
  }

  @override
  String restPeriod(int seconds) {
    return '${seconds}s rest';
  }

  @override
  String get timeNow => 'Now';

  @override
  String timeMinutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String timeHoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String timeDaysAgo(int n) {
    return '$n d ago';
  }

  @override
  String shareWorkoutTitle(String name) {
    return '💪 $name — FORGEN';
  }

  @override
  String shareDuration(int minutes) {
    return '⏱ $minutes min';
  }

  @override
  String shareExerciseCount(int count) {
    return '🏋️ $count exercises';
  }

  @override
  String shareTotalReps(int reps) {
    return '🔁 $reps total reps';
  }

  @override
  String shareMaxWeight(String value) {
    return '📈 Max weight: $value';
  }

  @override
  String shareVolume(String value) {
    return '📊 Volume: $value';
  }

  @override
  String shareCalories(String value) {
    return '🔥 Calories (est.): $value';
  }

  @override
  String get shareNewRecords => '🏆 New records vs last time!';

  @override
  String shareMusclesTrained(String muscles) {
    return '💪 Muscles: $muscles';
  }

  @override
  String get sharePersonalRecords => '🏆 Personal records:';

  @override
  String shareVolumeUp(String percent) {
    return '📈 +$percent% volume vs last time';
  }

  @override
  String get shareAchievementsHeader => '🎉 Achievements unlocked!';

  @override
  String shareLevelUp(int level) {
    return '⭐ Level up to $level!';
  }

  @override
  String shareMilestoneUnlocked(String category, String tierName) {
    return '🏅 $category badge — $tierName';
  }

  @override
  String shareXpEarned(int xp) {
    return '⚡ +$xp XP';
  }

  @override
  String get summaryAchievementsTitle => 'Achievements unlocked!';

  @override
  String get summaryMilestoneUnlocked => 'New badge';

  @override
  String summaryMilestoneDetail(String category, String tierName) {
    return '$category · $tierName';
  }

  @override
  String get shareExercisesHeader => 'Exercises:';

  @override
  String shareExerciseLine(String name, int sets, int reps, String weight) {
    return '• $name: $sets× · $reps reps$weight';
  }

  @override
  String get shareHashtags => '#FORGEN #Workout';

  @override
  String shareHyroxTitle(String name) {
    return 'HYROX · $name — FORGEN';
  }

  @override
  String shareHyroxTotalTime(String time) {
    return 'Total time: $time';
  }

  @override
  String shareHyroxStationLine(int index, String station, String time) {
    return '$index. $station: $time';
  }

  @override
  String shareRunnerTitle(String name) {
    return 'RUN · $name — FORGEN';
  }

  @override
  String shareRunnerStats(String distance, String pace, String time) {
    return '$distance · $pace · $time';
  }

  @override
  String shareRunnerSurface(String surface) {
    return 'Surface: $surface';
  }

  @override
  String shareRunnerSplitLine(int km, String time) {
    return 'Km $km: $time';
  }

  @override
  String get maxWeight => 'Max weight';

  @override
  String get volume => 'Volume';

  @override
  String get searchFriendsEmpty => 'Search by email or name to add friends.';

  @override
  String get generatingRoutine => 'Generating routine…';

  @override
  String get streakWeeks0 => '0 weeks';

  @override
  String get streakWeeks1 => '1 week';

  @override
  String streakWeeksMany(int count) {
    return '$count weeks';
  }

  @override
  String get volumeShort => 'vol.';

  @override
  String get defaultWorkoutName => 'Workout';

  @override
  String get rotateBody => 'Rotate body';

  @override
  String get bodyFront => 'Front';

  @override
  String get bodyBack => 'Back';

  @override
  String get chooseAvatar => 'Choose your avatar';

  @override
  String get chooseAvatarHint => 'Pick an avatar from the FORGEN catalog';

  @override
  String get changeAvatar => 'Change avatar';

  @override
  String get foodTitle => 'Nutrition';

  @override
  String get foodEaten => 'Eaten';

  @override
  String get foodBurned => 'Burned';

  @override
  String foodCaloriesLeft(int count) {
    return '$count Cal left';
  }

  @override
  String get foodDailyBudget => 'Daily budget';

  @override
  String get foodCaloriesAvailable => 'Cal available';

  @override
  String get foodCaloriesSurplus => 'Cal over';

  @override
  String foodBudgetUsed(int percent) {
    return '$percent% used';
  }

  @override
  String foodBudgetGoal(int goal) {
    return 'goal $goal Cal';
  }

  @override
  String get foodStatGoal => 'Goal';

  @override
  String foodBudgetSummary(int eaten, int burned, int goal) {
    return '$eaten eaten · $burned burned · goal $goal Cal';
  }

  @override
  String get foodTimelineEmpty => 'Nothing logged';

  @override
  String get foodEnergyOutputTitle => 'Energy spent';

  @override
  String get foodEnergyOutputEmpty =>
      'No activity logged today. Add FORGEN workouts or manual activities.';

  @override
  String get foodAddActivity => 'Log activity';

  @override
  String get foodFromFitForgeWorkout => 'FORGEN workout';

  @override
  String get foodManualActivityLabel => 'Manual activity';

  @override
  String foodWorkoutBonus(int count) {
    return '+$count kcal added for workouts';
  }

  @override
  String get foodEditCalorieBudget => 'Edit calorie budget';

  @override
  String budgetCreditSummary(int burned, int credited) {
    return 'Of the estimated $burned kcal burned in workouts, $credited kcal count toward your budget.';
  }

  @override
  String get budgetMethod => 'Resting energy formula';

  @override
  String get budgetMethodMifflin => 'Mifflin-St Jeor';

  @override
  String get budgetMethodKatch => 'Katch-McArdle';

  @override
  String get budgetMethodCunningham => 'Cunningham';

  @override
  String get cardioPowerOptional => 'W (optional)';

  @override
  String get budgetCompositionHint =>
      'Katch-McArdle and Cunningham use fat-free mass to estimate resting energy and adjust protein. Choose them only if you trust your measurement.';

  @override
  String get budgetCompositionMissing =>
      'Without a valid reading from the past 60 days, we use Mifflin-St Jeor. You can log body fat in Body metrics.';

  @override
  String get budgetCompositionStale =>
      'No valid recent body fat reading. Mifflin-St Jeor is the fallback formula and protein does not use body fat percentage.';

  @override
  String get budgetStepCount => 'Usual daily steps (optional)';

  @override
  String budgetStepsHint(String level) {
    return 'Exclude workouts and manual activity. Leave blank to use the level in your profile: $level.';
  }

  @override
  String get budgetStepRange =>
      'Enter 0 to 50,000 steps or leave this field blank.';

  @override
  String get budgetPhysicalWork => 'Physical work beyond steps';

  @override
  String get budgetWorkNone => 'None or light';

  @override
  String get budgetWorkModerate => 'Moderate · occasional lifting';

  @override
  String get budgetWorkHeavy => 'High · heavy manual work';

  @override
  String get budgetCredit => 'Workout calories added to your target';

  @override
  String get budgetCreditAuto => 'Automatic by confidence and goal';

  @override
  String get budgetCreditHint =>
      'Displayed burn stays the same. Automatic adds 70% to 100% based on session data and your goal.';

  @override
  String get budgetCreditLow =>
      'Adding little or nothing may leave you short on energy for recovery.';

  @override
  String get budgetStrengthHint =>
      'Choose 0% to work on strength without aiming for weight gain.';

  @override
  String get budgetUncalibrated => 'Maintenance without workouts';

  @override
  String get budgetSaveFailed =>
      'Your change wasn\'t saved. Check your connection and try again.';

  @override
  String get adaptiveBudgetTitle => 'Trend adjustment';

  @override
  String adaptiveDataProgress(int days, int weights, int span) {
    return '$days food days · $weights weigh-in days · $span days tracked';
  }

  @override
  String get adaptiveDataHint =>
      'We need 21–28 days, at least 14 with sufficient food logs and 6 with weigh-ins spread throughout. Large fluctuations can delay the estimate.';

  @override
  String adaptiveEstimate(int kcal) {
    return 'Trend-based maintenance estimate: $kcal kcal/day';
  }

  @override
  String adaptiveProposal(int maintenance, int goal) {
    return 'Gradual adjustment: $maintenance kcal maintenance and a daily goal of $goal kcal.';
  }

  @override
  String get adaptiveActivityIncluded =>
      'Trend-based maintenance already includes workouts and manual activities. They are not added again.';

  @override
  String get adaptiveCooldown =>
      'You can apply another adjustment 7 days after your last change.';

  @override
  String get adaptiveApply => 'Apply adjustment';

  @override
  String get adaptiveActive => 'Use trend-based maintenance';

  @override
  String get adaptiveDisable =>
      'Turn off and save to use the formula and add activities separately.';

  @override
  String get calorieBudgetEditorTitle => 'Calorie budget';

  @override
  String get calorieBudgetCurrentGoal => 'Your current goal';

  @override
  String get calorieBudgetEditorSubtitleDeficit =>
      'Increase deficit to eat fewer calories; decrease it to allow a bit more while still losing fat.';

  @override
  String get calorieBudgetEditorSubtitleSurplus =>
      'Increase surplus to raise calories and support muscle gain.';

  @override
  String get calorieBudgetEditorSubtitleMaintenance =>
      'Fine-tune slightly above or below maintenance based on how you feel.';

  @override
  String get calorieBudgetTdeeLabel => 'Estimated daily burn (TDEE)';

  @override
  String get calorieBudgetDeficitSliderTitle => 'Deficit intensity';

  @override
  String get calorieBudgetSurplusSliderTitle => 'Surplus intensity';

  @override
  String get calorieBudgetMaintenanceSliderTitle => 'Fine adjustment';

  @override
  String get calorieBudgetSliderLessCalories => 'Fewer kcal';

  @override
  String get calorieBudgetSliderMoreCalories => 'More kcal';

  @override
  String get calorieBudgetSliderLessDeficit => 'Less deficit';

  @override
  String get calorieBudgetSliderMoreDeficit => 'More deficit';

  @override
  String get calorieBudgetSliderLessSurplus => 'Less surplus';

  @override
  String get calorieBudgetSliderMoreSurplus => 'More surplus';

  @override
  String calorieBudgetDeficitIntensity(int percent) {
    return '$percent% deficit';
  }

  @override
  String calorieBudgetSurplusIntensity(int percent) {
    return '$percent% surplus';
  }

  @override
  String calorieBudgetCaloriesRemoved(int kcal) {
    return '−$kcal kcal below your TDEE';
  }

  @override
  String calorieBudgetCaloriesAdded(int kcal) {
    return '+$kcal kcal above your TDEE';
  }

  @override
  String calorieBudgetMaintenanceDelta(String signed) {
    return '$signed kcal vs maintenance';
  }

  @override
  String get calorieBudgetAdjustmentLabel => 'Adjustment';

  @override
  String get calorieBudgetResultLabel => 'Your base budget';

  @override
  String get calorieBudgetDeficitMode => 'Caloric deficit';

  @override
  String get calorieBudgetSurplusMode => 'Caloric surplus';

  @override
  String get calorieBudgetMaintenanceMode => 'Maintenance';

  @override
  String calorieBudgetKcalDelta(int kcal) {
    return '$kcal kcal';
  }

  @override
  String calorieBudgetPercentLabel(int percent) {
    return '$percent%';
  }

  @override
  String calorieBudgetResetRecommended(String label) {
    return 'Reset to recommended ($label)';
  }

  @override
  String get calorieBudgetSave => 'Save budget';

  @override
  String get calorieBudgetBmrRequired =>
      'Add weight, height, age, and gender in your profile to calculate your budget.';

  @override
  String get calorieBudgetWarnWrongDirectionDeficit =>
      'Fat loss requires a deficit (negative percentage).';

  @override
  String calorieBudgetWarnDeficitTooSmall(int kcal) {
    return 'Deficit is too small ($kcal kcal). At least 100 kcal/day is recommended for progress.';
  }

  @override
  String get calorieBudgetWarnDeficitTooAggressive =>
      'Very aggressive deficit. It may hurt energy and recovery.';

  @override
  String get calorieBudgetWarnWrongDirectionSurplus =>
      'The adjustment is outside the range for your goal.';

  @override
  String calorieBudgetWarnSurplusTooSmall(int kcal) {
    return 'Surplus is too small ($kcal kcal). At least 100 kcal/day is recommended.';
  }

  @override
  String get calorieBudgetWarnSurplusTooHigh =>
      'High surplus. Excess calories may increase body fat.';

  @override
  String get calorieBudgetWarnMaintenanceDrift =>
      'You\'re far from maintenance. Consider aligning with your current goal.';

  @override
  String get foodMealsTitle => 'Today\'s meals';

  @override
  String get foodWaterTitle => 'Water';

  @override
  String foodWaterAddGlass(String amount) {
    return 'Add glass ($amount)';
  }

  @override
  String get foodWaterAddCustom => 'Add custom amount';

  @override
  String get foodWaterCustomTitle => 'Water amount';

  @override
  String get foodWaterCustomHint => 'ml';

  @override
  String get foodWaterCustomHintOz => 'oz';

  @override
  String get foodWaterCustomInvalid => 'Enter between 1 and 5000 ml.';

  @override
  String get foodWaterCustomInvalidOz => 'Enter between 0.1 and 169 oz.';

  @override
  String get foodWaterCustomConfirm => 'Add';

  @override
  String get foodWaterUnitLiters => 'L';

  @override
  String get foodWaterUnitOz => 'oz';

  @override
  String get foodWaterUndo => 'Undo last glass';

  @override
  String foodWaterOfGoal(String goal) {
    return 'of $goal';
  }

  @override
  String foodWaterGlassesLogged(int count) {
    return '$count glasses';
  }

  @override
  String get foodWaterGoalHint => 'Goal based on your body weight and profile.';

  @override
  String get foodWaterGoalFallbackHint =>
      'Add your weight in Profile for a personalized goal.';

  @override
  String get foodActivitiesTitle => 'Today\'s activities';

  @override
  String get foodActivityManual => 'Manual activities';

  @override
  String get foodActivityAdd => 'Add activity';

  @override
  String get foodActivityAddHint =>
      'Log workouts or other activities you didn\'t record in FORGEN.';

  @override
  String get foodActivityName => 'Activity name';

  @override
  String get foodActivityNameHint => 'e.g. Walk, yoga, soccer…';

  @override
  String get foodActivityNameRequired => 'Enter an activity name.';

  @override
  String get foodActivityCalories => 'Calories burned';

  @override
  String get foodActivityCaloriesHint => '150';

  @override
  String get foodActivityCaloriesInvalid =>
      'Enter calories between 1 and 9999.';

  @override
  String get foodActivitySave => 'Save activity';

  @override
  String foodManualActivityBonus(int count) {
    return '+$count Cal from manual activities';
  }

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Other';

  @override
  String get foodBmrMissingHint =>
      'Complete your weight and profile details to get a personalized calorie goal.';

  @override
  String get foodSearchHint => 'Filter logged foods';

  @override
  String get foodModeBarcode => 'Barcode';

  @override
  String get foodModeSearch => 'Search';

  @override
  String get foodModePhoto => 'Photo';

  @override
  String get foodModeQuick => 'Quick add';

  @override
  String get foodModeManual => 'Manual add';

  @override
  String get foodRecentSearches => 'Recent foods';

  @override
  String get foodNoRecent => 'No foods logged yet.';

  @override
  String get foodCatalogSection => 'FORGEN catalog';

  @override
  String get foodCatalogNoResults =>
      'No results. Try another name or use Quick with AI.';

  @override
  String get foodPackagedSection => 'Packaged products';

  @override
  String get foodAiFailed =>
      'Could not estimate this food. Check your API key or try again.';

  @override
  String get foodBarcodeNotFound => 'Product not found in the database.';

  @override
  String get foodBarcodeRegisterOffer =>
      'You can add it with a photo of the nutrition label and one of the front. The photos are only used to check the data and are not saved.';

  @override
  String get foodBarcodeRegisterAction => 'Add product';

  @override
  String get foodBarcodeRegisterTitle => 'Add product';

  @override
  String get foodBarcodeRegisterHint =>
      'FORGEN takes the name from the front photo and checks that the nutrition label can be read.';

  @override
  String get foodBarcodeRegisterName => 'Product name';

  @override
  String get foodBarcodeRegisterNutrition => 'Nutrition label';

  @override
  String get foodBarcodeRegisterFront => 'Front of the package';

  @override
  String get foodBarcodeRegisterRetake => 'Take another photo';

  @override
  String get foodBarcodeRegisterReading => 'FORGEN is checking the photos…';

  @override
  String get foodBarcodeRegisterMissing => 'Take both photos.';

  @override
  String get foodBarcodeRegisterUnreadable =>
      'The nutrition label could not be read. Take it closer, in good light, without cropping the numbers.';

  @override
  String get foodBarcodeRegisterFrontUnread =>
      'The name on the front of the package could not be read.';

  @override
  String get foodBarcodeRegisterNameMismatch =>
      'The name does not match the one printed on the front.';

  @override
  String get foodBarcodeRegisterRejected => 'That name cannot be used.';

  @override
  String get foodBarcodeRegisterFailed =>
      'The product could not be saved. Try again.';

  @override
  String get foodBarcodeHint => 'Point the camera at the product barcode.';

  @override
  String get foodBarcodeCameraDenied =>
      'Camera permission is required to scan barcodes.';

  @override
  String get foodBarcodeUnsupported =>
      'This device does not have a compatible camera for scanning.';

  @override
  String get foodBarcodeGenericError =>
      'Could not open the camera. Check permissions or try a physical device.';

  @override
  String get foodBarcodeRetry => 'Retry';

  @override
  String get foodBarcodeOpenSettings => 'Open app settings';

  @override
  String get foodBarcodePhotoAction => 'Take photo';

  @override
  String get foodBarcodeGalleryAction => 'Gallery';

  @override
  String get foodBarcodePhotoFallback =>
      'If the live view does not start, scan from a photo or your gallery.';

  @override
  String get foodBarcodeNotDetectedInPhoto =>
      'No barcode detected in the image. Move closer to the package and try again.';

  @override
  String get foodBarcodeLookupFailed =>
      'Could not look up the barcode. Check your connection.';

  @override
  String get foodPer100gNote => 'Nutrition values scale per 100 g/ml consumed.';

  @override
  String get foodQuickAddHint =>
      'Describe what you are eating and AI will estimate calories and macros.';

  @override
  String get foodQuickAddSpecificityHint =>
      'The more specific you are, the more accurate the AI will be.';

  @override
  String get foodQuickAddPlaceholder =>
      'E.g. 2 scrambled eggs with 2 tbsp cottage cheese and a slice of whole wheat bread\n\nE.g. 120 g grilled chicken breast and 50 g white rice with onion';

  @override
  String get foodQuickAddAction => 'Estimate with AI';

  @override
  String get foodQuickAddDictate => 'Dictate';

  @override
  String get foodQuickAddDictateListening => 'Listening… Speak now.';

  @override
  String get foodQuickAddDictatePreparing => 'Starting microphone…';

  @override
  String get foodQuickAddDictateStop => 'Stop dictation';

  @override
  String get foodQuickAddDictateUnavailable =>
      'Dictation is not available on this device.';

  @override
  String get foodQuickAddDictateLocaleUnavailable =>
      'Spanish voice recognition is not installed on this phone. Add the language pack in system Settings, or use your keyboard\'s dictation.';

  @override
  String get foodQuickAddDictatePermissionDenied =>
      'Enable microphone access to dictate.';

  @override
  String get foodQuickAddVoiceNote => 'Voice note';

  @override
  String get foodQuickAddVoiceNoteHint =>
      'Record up to 15 s and AI will transcribe your meal.';

  @override
  String foodQuickAddVoiceNoteRecording(int seconds) {
    return 'Recording… ${seconds}s / 15 s';
  }

  @override
  String get foodQuickAddVoiceNoteStop => 'Stop and send';

  @override
  String get foodQuickAddVoiceNoteProcessing => 'Transcribing voice note…';

  @override
  String get foodQuickAddVoiceNoteFailed =>
      'Could not transcribe the voice note. Try again or type your meal.';

  @override
  String get foodQuickAddVoiceNoteUnavailable =>
      'Voice notes are not available on this device.';

  @override
  String get foodQuickAddVoiceNoteUnsupportedProvider =>
      'Voice notes require OpenAI or Gemini configured in your profile.';

  @override
  String get foodManualAddHint =>
      'Enter nutrition for one serving. It is saved on this device for quick reuse.';

  @override
  String get foodManualAddAction => 'Continue';

  @override
  String get foodManualSavedFoods => 'Saved on this device';

  @override
  String get foodManualNoSaved => 'No manual foods saved yet.';

  @override
  String get foodManualNameRequired => 'Enter a food name.';

  @override
  String get foodManualCaloriesRequired => 'Enter calories greater than zero.';

  @override
  String get foodManualGramsLabel => 'total grams (g)';

  @override
  String get foodPortionUnit => 'serving';

  @override
  String get foodManualQuantityHint =>
      'Adjust servings; calories and macros scale automatically.';

  @override
  String get foodPhotoHint =>
      'Take a photo of your meal. AI will identify foods and suggest macros.';

  @override
  String get foodPhotoAction => 'Take photo';

  @override
  String get foodPhotoGalleryAction => 'Choose from gallery';

  @override
  String get foodPhotoReferenceCaption =>
      'This photo is used when recalculating with AI';

  @override
  String get foodPhotoTapToExpand => 'Tap to enlarge';

  @override
  String get foodPhotoContextTitle => 'Want to add context?';

  @override
  String get foodPhotoContextHint =>
      'Optional. For example: oil, sauce, the exact weight, or an ingredient that isn’t clearly visible.';

  @override
  String get foodPhotoContextPlaceholder =>
      'E.g. it has 1 tbsp of oil and the chicken was grilled';

  @override
  String get foodPhotoContextAnalyze => 'Analyze';

  @override
  String foodQuantityLabel(String unit) {
    return 'Amount ($unit)';
  }

  @override
  String get foodNameLabel => 'Name';

  @override
  String get foodNameHint => 'e.g. Grilled chicken with rice and broccoli';

  @override
  String get foodMacrosAutoHint =>
      'Adjust grams; calories and macros update automatically.';

  @override
  String get foodAiCorrectionHint => 'AI got it wrong?';

  @override
  String get foodAiCorrectionPlaceholder =>
      'E.g. it was 3 tortillas, not 2, each 56 kcal';

  @override
  String get foodAiCorrectionAction => 'Recalculate with AI';

  @override
  String get foodAnalyzing => 'Analyzing…';

  @override
  String get foodDetailTitle => 'Nutrition details';

  @override
  String get foodAddThis => 'Add this food';

  @override
  String get foodServingLabel => 'Serving';

  @override
  String get foodCaloriesLabel => 'Calories (kcal)';

  @override
  String get foodIngredients => 'Ingredients';

  @override
  String get foodIngredientBreakdownHint =>
      'Estimated weight per item — correct below if something looks off';

  @override
  String foodIngredientGrams(String grams) {
    return '~$grams g';
  }

  @override
  String foodIngredientTotalGrams(String grams) {
    return 'Estimated total · ~$grams g';
  }

  @override
  String get macroProtein => 'Protein';

  @override
  String get macroFat => 'Fat';

  @override
  String get macroCarbs => 'Carbs';

  @override
  String get macroFiber => 'Fiber';

  @override
  String foodMealGoalPlaceholder(int eaten, int goal) {
    return '$eaten / $goal Cal';
  }

  @override
  String get routineExerciseSets => 'Sets';

  @override
  String routineExerciseWeight(String unit) {
    return 'Weight ($unit)';
  }

  @override
  String get routineAddSet => 'Add set';

  @override
  String routineSetNumber(int number) {
    return 'Set $number';
  }

  @override
  String get dailyTipOfDayTitle => 'Tip of the day';

  @override
  String get dailyTipCategoryTip => 'Tip';

  @override
  String get dailyTipCategoryMyth => 'Myth busted';

  @override
  String get dailyTipGotIt => 'Got it';

  @override
  String get dailyTip_general_doms =>
      'DOMS does not tell you whether a workout was effective. You can progress without soreness the next day.';

  @override
  String get dailyTip_general_sweat =>
      'Sweating more does not burn more fat. Sweat is water and salt; workload and calorie balance matter.';

  @override
  String get dailyTip_general_sleep =>
      'Sleeping 7–9 hours helps muscle recovery, appetite control, and performance.';

  @override
  String get dailyTip_general_spot =>
      'You cannot spot-reduce fat with ab work. Fat loss follows genetics and overall deficit.';

  @override
  String get dailyTip_general_progressive =>
      'Progressive overload — more weight, reps, or sets over time — is the foundation of improvement.';

  @override
  String get dailyTip_general_bulky =>
      'Lifting weights will not make most women look bulky overnight. Hypertrophy takes years and high volume.';

  @override
  String get dailyTip_general_warmup =>
      '5–10 minutes of specific warm-up reduces injury risk and improves working-set quality.';

  @override
  String get dailyTip_general_carbs_night =>
      'Carbs at night do not make you gain fat because of the clock. Daily calories matter most.';

  @override
  String get dailyTip_general_hydration =>
      'Even mild dehydration can hurt strength and focus. Drink water through the day, not only at the gym.';

  @override
  String get dailyTip_general_stretch_cold =>
      'Static stretching cold before heavy lifting does not beat an active movement warm-up for injury prevention.';

  @override
  String get dailyTip_general_scale_daily =>
      'Scale weight swings with water, salt, and digestion. Look at weekly trends, not one reading.';

  @override
  String get dailyTip_general_meal_timing =>
      'You do not need to eat every 3 hours to lose fat or build muscle. Daily calories and protein matter more.';

  @override
  String get dailyTip_general_detox =>
      'Your liver and kidneys already detox. Juice cleanses do not replace good nutrition and sleep.';

  @override
  String get dailyTip_general_rest_days =>
      'Rest days are not wasted time — much of training adaptation happens while you recover.';

  @override
  String get dailyTip_general_form_first =>
      'Adding load with poor technique stalls long-term progress and raises injury risk.';

  @override
  String get dailyTip_general_steps =>
      'More daily steps (NEAT) can matter as much as formal cardio for body composition.';

  @override
  String get dailyTip_general_fasted_cardio =>
      'Fasted training does not magically burn more fat. Total daily deficit still drives fat loss.';

  @override
  String get dailyTip_general_bcaa =>
      'If protein intake is already adequate, BCAAs add little. Whole meals beat isolated supplements first.';

  @override
  String get dailyTip_general_creatine =>
      'Creatine monohydrate is well studied: it often improves strength and repeated-set performance with a strong safety profile.';

  @override
  String get dailyTip_general_pain_vs_soreness =>
      'Muscle soreness is normal; sharp, stabbing, or joint pain is not. Learn the difference.';

  @override
  String get dailyTip_general_consistency =>
      'Three solid workouts per week for a year beats one perfect month you quit.';

  @override
  String get dailyTip_general_track_progress =>
      'Logging weights, reps, or times reveals progress when the mirror does not change overnight.';

  @override
  String get dailyTip_general_fiber =>
      'More fiber improves fullness and digestion. Fruit, legumes, and vegetables help you hit goals without starving.';

  @override
  String get dailyTip_general_toning_machines =>
      'Vibration toning machines do not replace progressive resistance training and solid nutrition.';

  @override
  String get dailyTip_general_sweat_detox =>
      'Sweating in a sauna or sauna suit does not remove toxins or fat — only water you regain when hydrated.';

  @override
  String get dailyTip_hypertrophy_failure =>
      'You do not need to train to failure every set. Leaving 1–3 reps in reserve is often enough to grow.';

  @override
  String get dailyTip_hypertrophy_confusion =>
      'Muscle confusion by changing exercises every week is not required. Consistency with progression matters more.';

  @override
  String get dailyTip_hypertrophy_protein =>
      'Total daily protein matters more than taking it immediately post-workout.';

  @override
  String get dailyTip_hypertrophy_compounds =>
      'Prioritize compound lifts (squat, deadlift, press) and add isolation where needed.';

  @override
  String get dailyTip_hypertrophy_volume =>
      'Most people grow well on roughly 10–20 hard sets per muscle group per week, spread out.';

  @override
  String get dailyTip_hypertrophy_tempo =>
      'Ultra-slow reps are not required for hypertrophy. Control the movement without sacrificing load progression.';

  @override
  String get dailyTip_hypertrophy_pump =>
      'The pump feels great but is not the only sign of a good session. Progressive load and volume also count.';

  @override
  String get dailyTip_hypertrophy_frequency =>
      'Training a muscle twice per week is usually more efficient than one massive session.';

  @override
  String get dailyTip_hypertrophy_eccentric =>
      'The eccentric phase matters: lower loads with control instead of dropping the bar.';

  @override
  String get dailyTip_hypertrophy_mind_muscle =>
      'Mind-muscle connection may help isolation work but does not replace sufficient load on heavy compounds.';

  @override
  String get dailyTip_hypertrophy_deload =>
      'A lower-volume week every 4–8 weeks can break hypertrophy plateaus.';

  @override
  String get dailyTip_hypertrophy_sleep_growth =>
      'Much muscle recovery happens while you sleep. Shortchanging sleep slows gains even with hard training.';

  @override
  String get dailyTip_strength_rest =>
      'On heavy sets (3–6 reps), 2–4 minute rests usually beat rushing back in.';

  @override
  String get dailyTip_strength_failure =>
      'Training to failure every session is not required for strength. Technique and progressive load come first.';

  @override
  String get dailyTip_strength_technique =>
      'Adding weight while keeping form is safer and more sustainable than grinding ugly reps.';

  @override
  String get dailyTip_strength_specificity =>
      'To squat more, you need to squat heavy regularly — not only accessory work.';

  @override
  String get dailyTip_strength_belt =>
      'A lifting belt does not weaken your core when used on very heavy sets and you still train accessories without it.';

  @override
  String get dailyTip_strength_warmup_sets =>
      'Gradual warm-up sets prepare technique and the nervous system before heavy work.';

  @override
  String get dailyTip_strength_cns =>
      'Very heavy sessions fatigue the nervous system. Alternate hard days with moderate or technique days.';

  @override
  String get dailyTip_strength_accessories =>
      'Well-chosen accessories (back, triceps, core) fix weak links that limit main lifts.';

  @override
  String get dailyTip_strength_1rm_test =>
      'Testing true 1RM every week adds fatigue and risk. Use submax reps and RPE to track progress.';

  @override
  String get dailyTip_strength_grip =>
      'Weak grip can limit deadlifts and rows before back or legs fail. Training grip pays off.';

  @override
  String get dailyTip_strength_leg_drive =>
      'Leg drive and upper-back tension on bench press transfer more force than arms alone.';

  @override
  String get dailyTip_strength_program_hopping =>
      'Switching programs every two weeks stops adaptation. Give a plan time before changing.';

  @override
  String get dailyTip_fatloss_cardio =>
      'Cardio helps, but strength plus a deficit preserves muscle and improves body composition.';

  @override
  String get dailyTip_fatloss_strength =>
      'Keep lifting in a deficit: it helps preserve muscle mass.';

  @override
  String get dailyTip_fatloss_starve =>
      'Eating too little slows progress, increases hunger, and can cost muscle.';

  @override
  String get dailyTip_fatloss_scale =>
      'Water retention is normal in a cut. Trust trends, measurements, and performance — not one weigh-in.';

  @override
  String get dailyTip_fatloss_cheat_meal =>
      'A cheat meal does not boost metabolism for days. It can help mentally if it fits weekly calories.';

  @override
  String get dailyTip_fatloss_protein =>
      'Higher protein in a deficit reduces hunger and protects muscle. Aim around 1.6–2.2 g/kg if you can adhere.';

  @override
  String get dailyTip_fatloss_neat =>
      'Walk more, take stairs, move outside the gym. Non-exercise activity adds up during a cut.';

  @override
  String get dailyTip_fatloss_fat_burn_zone =>
      'The fat-burn zone burns more fat per minute but not necessarily more total fat loss if weekly output is lower.';

  @override
  String get dailyTip_fatloss_slow_cut =>
      'Moderate deficits (~300–500 kcal) usually preserve more muscle and energy than aggressive cuts.';

  @override
  String get dailyTip_fatloss_liquids =>
      'Sugary drinks, alcohol, and creamy coffees add calories without filling you up. Liquids are an easy win.';

  @override
  String get dailyTip_fatloss_steps =>
      'Targeting 8–10k daily steps during a cut improves adherence without extra hours of cardio.';

  @override
  String get dailyTip_fatloss_sleep =>
      'Short sleep raises hunger and wrecks diet adherence. Sleep is part of the deficit plan.';

  @override
  String get dailyTip_endurance_easy =>
      'Most runs or sessions should feel conversational to build an aerobic base.';

  @override
  String get dailyTip_endurance_more =>
      'More mileage is not always better. Overtraining hurts pace and raises injury risk.';

  @override
  String get dailyTip_endurance_8020 =>
      '80/20 rule: ~80% easy volume, ~20% hard. Build base without burning out.';

  @override
  String get dailyTip_endurance_strength =>
      'Leg and core strength improve running economy and reduce overload injuries.';

  @override
  String get dailyTip_endurance_shoes =>
      'Rotate shoes and avoid stacking huge mileage on one worn pair.';

  @override
  String get dailyTip_endurance_hydration =>
      'On long sessions, hydrating before and during prevents sharp pace drops from thirst or heat.';

  @override
  String get dailyTip_endurance_intervals =>
      'Well-planned intervals improve VO₂ max but do not replace easy aerobic volume.';

  @override
  String get dailyTip_endurance_recovery =>
      'Sleep, food, and hydration after long sessions matter as much as the session itself.';

  @override
  String get dailyTip_endurance_taper =>
      'Cutting volume 1–2 weeks before a key race leaves legs fresh without losing fitness.';

  @override
  String get dailyTip_endurance_only_cardio =>
      'Running only without strength can raise overuse injury risk. Include 1–2 strength sessions weekly.';

  @override
  String get dailyTip_maintenance_consistency =>
      'Training 3–4 days per week consistently beats perfect cycles you quit.';

  @override
  String get dailyTip_maintenance_deload =>
      'A lighter week every 4–8 weeks helps recovery and long-term progress.';

  @override
  String get dailyTip_maintenance_variety =>
      'Small exercise changes each month keep motivation without trashing progression.';

  @override
  String get dailyTip_maintenance_microcycles =>
      'Alternating harder and lighter weeks prevents stalls without stopping completely.';

  @override
  String get dailyTip_maintenance_mobility =>
      '10 minutes of mobility 2–3 times weekly improves range and comfort — not just for yoga people.';

  @override
  String get dailyTip_maintenance_perfect_week =>
      'You do not need a perfect week to stay fit. Sustainable 80% adherence is enough.';

  @override
  String get dailyTip_maintenance_habits =>
      'Tie training to a fixed time or routine so skipping takes more effort than showing up.';

  @override
  String get dailyTip_maintenance_social =>
      'Social meals fit maintenance: balance the day or week instead of extreme compensation fasting.';

  @override
  String get dailyTip_maintenance_health =>
      'Blood pressure, daily energy, and sleep quality are valid progress markers besides scale weight.';

  @override
  String get dailyTip_maintenance_enjoy =>
      'The plan you enjoy is the one you will keep for years. Pick training you want to repeat.';

  @override
  String get offlineModeBanner =>
      'Offline — only Train and Profile are available. Routines and workouts are saved on this device';

  @override
  String get offlineProfileUnavailable =>
      'No cached profile data. Connect to the internet at least once to use Profile offline.';

  @override
  String offlinePendingSyncBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts waiting to upload',
      one: '1 workout waiting to upload',
    );
    return '$_temp0';
  }

  @override
  String get offlineSyncNow => 'Upload now';

  @override
  String get offlineDismissPending => 'Cancel';

  @override
  String get offlineDismissPendingTitle => 'Discard pending upload?';

  @override
  String get offlineDismissPendingBody =>
      'The notice will go away and we won’t try to upload again. The workout stays on this device if it was already saved.';

  @override
  String get offlineSyncFailed =>
      'Couldn’t upload the workout. Try again or cancel the notice.';

  @override
  String get offlineSyncNeedSignIn => 'Sign in to upload the workout.';

  @override
  String get offlinePrepareTitle => 'Prepare offline mode';

  @override
  String get offlinePrepareSubtitle =>
      'Download routines and previous sets to train without signal';

  @override
  String offlinePrepareDone(int routines, int sets) {
    return 'Ready: $routines routines and $sets exercises with history saved';
  }

  @override
  String offlinePrepareFailed(String message) {
    return 'Could not prepare offline mode: $message';
  }

  @override
  String get offlineDownloadExercisesTitle => 'Download cloud exercises';

  @override
  String get offlineDownloadExercisesSubtitleEmpty =>
      'Save the extended catalog (~1100 exercises) with GIFs on your device';

  @override
  String offlineDownloadExercisesSubtitleDone(int count) {
    return '$count exercises saved on your device';
  }

  @override
  String offlineDownloadExercisesProgress(int downloaded, int total) {
    return 'Downloading data: $downloaded of $total exercises…';
  }

  @override
  String offlineDownloadExercisesProgressUnknown(int downloaded) {
    return 'Downloading data: $downloaded exercises…';
  }

  @override
  String offlineDownloadExercisesProgressMedia(int downloaded, int total) {
    return 'Downloading GIFs: $downloaded of $total illustrations…';
  }

  @override
  String offlineDownloadExercisesProgressMediaUnknown(int downloaded) {
    return 'Downloading GIFs: $downloaded illustrations…';
  }

  @override
  String offlineDownloadExercisesDone(int count, int media) {
    return 'Catalog downloaded: $count exercises, $media with GIF';
  }

  @override
  String offlineDownloadExercisesFailed(String message) {
    return 'Could not download catalog: $message';
  }

  @override
  String offlineDownloadExercisesUpToDate(int count, int media) {
    return 'Catalog is up to date: $count exercises, $media with GIF. Nothing new to download.';
  }

  @override
  String get offlineDownloadExercisesConfirmTitle => 'Update catalog';

  @override
  String offlineDownloadExercisesConfirmBody(
      int local, int missing, int media) {
    return 'You already have $local exercises saved. There are $missing new exercises and $media GIFs pending. Download only what\'s missing?';
  }

  @override
  String get offlineDownloadExercisesConfirmAction => 'Download missing';

  @override
  String offlineDownloadExercisesSubtitleUpToDate(int count) {
    return '$count exercises · up to date';
  }

  @override
  String offlineDownloadExercisesSubtitleUpdates(int count, int pending) {
    return '$count exercises · $pending updates available';
  }

  @override
  String offlineDownloadExercisesDoneIncremental(
      int count, int media, int newExercises, int newMedia) {
    return 'Updated: $count exercises ($newExercises new), $media with GIF ($newMedia downloaded)';
  }

  @override
  String get offlineRecentWorkoutsEmpty =>
      'Offline — connect to see your full history. Workouts done offline will appear here.';

  @override
  String get trainRecentWorkoutsUnavailable =>
      'Could not load recent workouts.';

  @override
  String get offlineSetSavedLocally =>
      'Set saved locally — will upload when back online';

  @override
  String get healthIntegrationTitle => 'Apple Health / Health Connect';

  @override
  String get healthIntegrationSubtitle =>
      'Import weight and body fat from the last 30 days and, if you enable it, save workouts you complete in FORGEN to Health Connect.';

  @override
  String get healthIntegrationDisclaimer =>
      'We only read recent weight and body fat; we do not request older health history. Exported workouts include exercise, active calories, and distance. Food budget still uses FORGEN data only.';

  @override
  String get healthIntegrationConnect => 'Connect';

  @override
  String get healthIntegrationDisconnect => 'Disconnect';

  @override
  String get healthIntegrationSyncNow => 'Sync metrics';

  @override
  String get healthIntegrationImportWeight => 'Import weight';

  @override
  String get healthIntegrationImportBodyFat => 'Import body fat';

  @override
  String get healthIntegrationExportWorkouts => 'Export workouts';

  @override
  String get healthIntegrationExportWorkoutsHint =>
      'Save completed sessions to Health so other apps can see them.';

  @override
  String get healthIntegrationConnected => 'Connected';

  @override
  String get healthIntegrationNotConnected => 'Not connected';

  @override
  String healthIntegrationLastSync(String when) {
    return 'Last sync: $when';
  }

  @override
  String get healthIntegrationNeverSynced => 'Not synced yet';

  @override
  String get healthIntegrationHealthConnectMissing =>
      'Install Health Connect to import metrics on Android.';

  @override
  String get healthIntegrationInstallHealthConnect => 'Install Health Connect';

  @override
  String get healthIntegrationUnsupported =>
      'Available on iPhone and Android only.';

  @override
  String get healthIntegrationPermissionDenied =>
      'Permission denied. Enable it in Health settings.';

  @override
  String get healthIntegrationSyncFailed => 'Could not sync with health apps.';

  @override
  String get healthIntegrationImportWeightTitle => 'New weight in Health';

  @override
  String get healthIntegrationImportBodyFatTitle => 'New body fat in Health';

  @override
  String healthIntegrationImportConfirm(String value) {
    return 'Update your profile with $value?';
  }

  @override
  String get healthIntegrationImportApply => 'Update profile';

  @override
  String get healthIntegrationImportDismiss => 'Not now';

  @override
  String get healthIntegrationNoUpdates => 'No new metrics to import.';

  @override
  String get deleteAccountSectionTitle => 'Danger zone';

  @override
  String get deleteAccountSectionSubtitle =>
      'Permanently delete your FORGEN account and all associated data.';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountWarning =>
      'This will permanently erase your profile, workouts, routines, food logs, and social data. This cannot be undone.';

  @override
  String get deleteAccountContinue => 'Continue';

  @override
  String get deleteAccountConfirmTitle => 'Are you absolutely sure?';

  @override
  String get deleteAccountConfirmMessage =>
      'Your data will be deleted from FORGEN servers and cannot be recovered.';

  @override
  String get deleteAccountUnderstand =>
      'I understand that this action is permanent';

  @override
  String get deleteAccountTypeTitle => 'Type DELETE or BORRAR';

  @override
  String get deleteAccountTypeMessage =>
      'To confirm, type DELETE or BORRAR in the box below.';

  @override
  String get deleteAccountTypeHint => 'Confirmation word';

  @override
  String get deleteAccountPasswordHint =>
      'Enter your password to confirm it is you.';

  @override
  String get deleteAccountAction => 'Delete account';

  @override
  String get deleteAccountSuccess => 'Your account has been deleted.';

  @override
  String deleteAccountFailed(String message) {
    return 'Could not delete account: $message';
  }

  @override
  String get dateOfBirthTitle => 'Date of birth';

  @override
  String get dateOfBirthHint => 'Select your date of birth';

  @override
  String get dateOfBirthInvalid => 'Enter a valid date of birth (ages 13–119).';

  @override
  String dateOfBirthAgePreview(int age) {
    return 'You are $age years old';
  }

  @override
  String dateOfBirthSubtitle(String date, int age) {
    return '$date · $age years';
  }

  @override
  String get onboardingOfflineTitle => 'Offline catalog';

  @override
  String get onboardingOfflineSubtitle =>
      'Download ~1100 exercises with GIFs to train without internet. You can also do this later in Profile.';

  @override
  String get onboardingOfflineSize =>
      'Estimated size: 400–800 MB depending on your network';

  @override
  String get onboardingOfflineBenefit1 => 'Browse and start routines offline';

  @override
  String get onboardingOfflineBenefit2 =>
      'GIFs and illustrations available instantly';

  @override
  String get onboardingOfflineBenefit3 =>
      'Great when traveling or on limited data';

  @override
  String get onboardingOfflineDownload => 'Download now';

  @override
  String get onboardingOfflineSkip => 'Not now';

  @override
  String get onboardingOfflineDownloading => 'Downloading in the background…';

  @override
  String get onboardingOfflineContinue => 'Continue';

  @override
  String get onboardingPlanTitle => 'Choose your plan';

  @override
  String get onboardingPlanSubtitle => 'Start free. Upgrade whenever you want.';

  @override
  String get onboardingPlanFree => 'Free';

  @override
  String get onboardingPlanFreePrice => '\$0';

  @override
  String get onboardingPlanPerMonth => '/mo';

  @override
  String get onboardingPlanDiscount => 'Launch offer';

  @override
  String get onboardingPlanRecommended => 'Recommended';

  @override
  String get onboardingPlanSelectFree => 'Start free';

  @override
  String get onboardingPlanSelectGymrat => 'Choose Gymrat';

  @override
  String get onboardingPlanSelectGymratPro => 'Choose Gymrat Pro';

  @override
  String get onboardingPlanBenefitFree1 => '10 saved routines';

  @override
  String get onboardingPlanBenefitFree2 => '5 daily Coach AI messages';

  @override
  String get onboardingPlanBenefitFree3 => 'Workouts, food, and progress';

  @override
  String get onboardingPlanBenefitGymrat1 => '20 saved routines';

  @override
  String get onboardingPlanBenefitGymrat2 => '30 daily Coach AI messages';

  @override
  String get onboardingPlanBenefitGymrat3 => 'Proactive AI during workouts';

  @override
  String get onboardingPlanBenefitGymrat4 =>
      'Barcode food scan + custom accent';

  @override
  String get onboardingPlanBenefitGymrat5 => 'AI chef';

  @override
  String get onboardingPlanBenefitPro1 => '50 saved routines';

  @override
  String get onboardingPlanBenefitPro2 => 'Unlimited Coach AI';

  @override
  String get onboardingPlanBenefitPro3 => 'Food photo AI + barcode';

  @override
  String get onboardingPlanBenefitPro4 => 'Trainer mode (students)';

  @override
  String get onboardingPlanBenefitPro5 => 'Hey Forgen voice assistant';

  @override
  String get onboardingPlanBenefitPro6 => 'AI chef';

  @override
  String get onboardingPlanPaidSoon =>
      'In-app purchase is coming soon. For now you\'ll enter on Free; your choice is saved.';

  @override
  String get onboardingPlanPurchaseCancelled =>
      'You\'re still on the Free plan. You can subscribe anytime in Profile.';

  @override
  String get onboardingProTrialTitle => '7 days of Gymrat Pro';

  @override
  String get onboardingProTrialNoCharge =>
      'When the 7 days end, you will not be charged. You return to the Free plan.';

  @override
  String onboardingProTrialWhere(String profile, String section) {
    return 'You can always get the plan in $profile, under $section.';
  }

  @override
  String get onboardingProTrialAccept => 'Try 7 days';

  @override
  String get onboardingProTrialDecline => 'Stay on Free';

  @override
  String get onboardingProTrialFailed =>
      'The trial could not be started. Try again.';

  @override
  String get profileHubPlanTitle => 'Plan';

  @override
  String get profileHubPlanSubtitle =>
      'Subscription, upgrades, and restore purchases';

  @override
  String get subscriptionCurrentPlan => 'Current plan';

  @override
  String get subscriptionCourtesy => 'Courtesy';

  @override
  String get subscriptionRestore => 'Restore purchases';

  @override
  String get subscriptionRestoreSuccess => 'Purchases restored';

  @override
  String get subscriptionRestoreNone =>
      'No purchases to restore on this account';

  @override
  String get subscriptionPurchaseFailed =>
      'The purchase could not be completed. Try again.';

  @override
  String get subscriptionPurchaseSuccess => 'Plan updated';

  @override
  String get subscriptionNotAvailable =>
      'In-app purchases are not available on this device';

  @override
  String get subscriptionUpgradeGymrat => 'Upgrade to Gymrat';

  @override
  String get subscriptionUpgradePro => 'Upgrade to Gymrat Pro';

  @override
  String get subscriptionSeePlans => 'See plans';

  @override
  String get planUpgradeSheetSubtitle =>
      'Compare what each plan includes. You can subscribe without leaving this screen.';

  @override
  String get planUpgradeCurrentBadge => 'Your plan';

  @override
  String get trialEndedTitle => 'Your Gymrat Pro has ended';

  @override
  String get trialEndedSubtitle =>
      'You\'re back on the free plan. Keep Gymrat Pro to hold on to unlimited AI Coach, AI food photos and the Hey Forgen assistant.';

  @override
  String trialEndedSubtitleWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'With Pro you finished $count workouts.',
      one: 'With Pro you finished 1 workout.',
    );
    return '$_temp0 Keep Gymrat Pro to hold on to unlimited AI Coach, AI food photos and the Hey Forgen assistant.';
  }

  @override
  String planUpgradeCoachFree(int limit) {
    return 'You\'ve reached today\'s limit of $limit AI Coach messages. Upgrade to Gymrat for 30 a day, or Gymrat Pro for unlimited.';
  }

  @override
  String planUpgradeCoachGymrat(int limit) {
    return 'You\'ve reached today\'s limit of $limit messages. Upgrade to Gymrat Pro for unlimited AI Coach.';
  }

  @override
  String planUpgradeRoutinesFree(int limit) {
    return 'You\'ve reached your limit of $limit routines. Upgrade to Gymrat for 20, or Gymrat Pro for 50.';
  }

  @override
  String planUpgradeRoutinesGymrat(int limit) {
    return 'You\'ve reached your limit of $limit routines. Upgrade to Gymrat Pro to save up to 50.';
  }

  @override
  String planUpgradeRoutinesMax(int limit) {
    return 'You\'ve reached your plan\'s maximum of $limit saved routines.';
  }

  @override
  String get subscriptionManageHint =>
      'Subscriptions are managed in Google Play or the App Store. Restore recovers a plan already paid on this user.';

  @override
  String get subscriptionManageHintIos =>
      'Subscriptions are purchased and managed in the App Store. Restore recovers a plan already paid on this Apple ID.';

  @override
  String get subscriptionManageHintAndroid =>
      'Subscriptions are purchased and managed in Google Play. Restore recovers a plan already paid on this account.';

  @override
  String get subscriptionManageInStoreIos => 'Manage in the App Store';

  @override
  String get subscriptionManageInStoreAndroid => 'Manage in Google Play';

  @override
  String get subscriptionManageFailed => 'Could not open the store.';

  @override
  String get profileHubTitle => 'Your space';

  @override
  String get profileHubSubtitle =>
      'Everything that shapes how you train and progress';

  @override
  String get profileSocialFollow => 'Follow us';

  @override
  String get profileHubAccount => 'Account';

  @override
  String get profileHubPersonalSubtitle => 'Name, age, gender, and language';

  @override
  String get profileHubBodySubtitle =>
      'Weight, measurements, and health integrations';

  @override
  String get profileHubGoalsTitle => 'Goals';

  @override
  String get profileHubGoalsSubtitle =>
      'Fitness goal, experience, and daily activity';

  @override
  String get profileHubNutritionTitle => 'Nutrition';

  @override
  String get profileHubNutritionSubtitle => 'Calorie and water daily budgets';

  @override
  String get profileNutritionCaloriesTitle => 'Calorie budget';

  @override
  String get profileNutritionCaloriesSubtitle =>
      'Adjust your daily calorie target';

  @override
  String get profileNutritionWaterTitle => 'Water budget';

  @override
  String get profileNutritionWaterSubtitle => 'Adjust your daily water goal';

  @override
  String profileNutritionWaterCurrent(String amount) {
    return 'Current goal: $amount';
  }

  @override
  String profileNutritionWaterSuggested(String amount) {
    return 'Suggested: $amount';
  }

  @override
  String get waterBudgetEditorTitle => 'Daily water goal';

  @override
  String get waterBudgetEditorSubtitle =>
      'The default is FORGEN\'s suggestion from your body metrics. You can change it anytime.';

  @override
  String get waterBudgetSuggestedLabel => 'App suggestion';

  @override
  String get waterBudgetYourGoalLabel => 'Your goal';

  @override
  String get waterBudgetSliderTitle => 'Adjust goal';

  @override
  String get waterBudgetResetRecommended => 'Use recommended goal';

  @override
  String get waterBudgetSave => 'Save water goal';

  @override
  String get waterGoalWarnTooLow =>
      'This amount looks low for your metrics. Staying under-hydrated can hurt energy and recovery.';

  @override
  String get waterGoalWarnTooHigh =>
      'This amount looks high for your metrics. Drinking far more than needed usually isn\'t necessary.';

  @override
  String get profileHubTrainingSubtitle =>
      'Hyrox/Runner modes, trainer mode, and rest timer';

  @override
  String get profileHubPreferencesSubtitle =>
      'Proactive AI, Coach, and accent color';

  @override
  String get profileHubAppearanceTitle => 'Look & AI';

  @override
  String get profileHubAppearanceSubtitle =>
      'Proactive AI and app accent color';

  @override
  String get tutorialsTitle => 'Tutorials';

  @override
  String get tutorialsSubtitle => 'Learn to use FORGEN step by step';

  @override
  String get tutorialsHubSubtitle =>
      'Beginner and advanced tours for Train, Food, and Progress';

  @override
  String get tutorialStart => 'Start';

  @override
  String get tutorialReplay => 'Replay';

  @override
  String get tutorialFinish => 'Done';

  @override
  String get tutorialDone => 'Done';

  @override
  String get tutorialTrainTitle => 'Train';

  @override
  String get tutorialTrainSubtitle => 'Start a session and find your routines';

  @override
  String get tutorialTrainNavTitle => 'This is where you train';

  @override
  String get tutorialTrainNavBody =>
      'The Train tab is the starting point for every session.';

  @override
  String get tutorialTrainStartTitle => 'Start the workout';

  @override
  String get tutorialTrainStartBody =>
      'Tap here to pick a routine or continue a session already in progress.';

  @override
  String get tutorialTrainRoutinesTitle => 'Your routines';

  @override
  String get tutorialTrainRoutinesBody =>
      'In Routines you create, edit, and join exercises into supersets or circuits.';

  @override
  String get tutorialFoodTitle => 'Food';

  @override
  String get tutorialFoodSubtitle => 'Daily budget and how to log meals';

  @override
  String get tutorialFoodNavTitle => 'Your diary';

  @override
  String get tutorialFoodNavBody =>
      'Food shows calories, macros, and what you logged today.';

  @override
  String get tutorialFoodBudgetTitle => 'Daily budget';

  @override
  String get tutorialFoodBudgetBody =>
      'This number is what’s left (or the surplus) against your goal.';

  @override
  String get tutorialFoodAddTitle => 'Add a meal';

  @override
  String get tutorialFoodAddBody =>
      'The + on each meal opens search, photo, barcode, or Quick add.';

  @override
  String get tutorialProgressTitle => 'Progress';

  @override
  String get tutorialProgressSubtitle => 'XP, streak, and training records';

  @override
  String get tutorialProgressNavTitle => 'Your trend';

  @override
  String get tutorialProgressNavBody =>
      'Progress summarizes the last weeks of work.';

  @override
  String get tutorialProgressHeroTitle => 'Level and XP';

  @override
  String get tutorialProgressHeroBody =>
      'Each workout adds XP. Your badge changes as you level up.';

  @override
  String get tutorialProgressStatsTitle => 'This month’s numbers';

  @override
  String get tutorialProgressStatsBody =>
      'Workouts, volume, and PRs this month, plus your weekly streak.';

  @override
  String get tutorialsAdvancedTitle => 'Advanced';

  @override
  String get tutorialsAdvancedSubtitle =>
      'Routines, smart routines, supersets, the live workout, how to log meals, and the referral program';

  @override
  String get tutorialReferralsTitle => 'Referral program';

  @override
  String get tutorialReferralsSubtitle =>
      'Share your code and earn Gymrat or Gymrat Pro';

  @override
  String get tutorialReferralsEntryTitle => 'It lives in your profile';

  @override
  String get tutorialReferralsEntryBody =>
      'Open Referrals to see your code, how many invites are still active, and whether the referral plan is in effect.';

  @override
  String get tutorialReferralsCodeTitle => 'Your code';

  @override
  String get tutorialReferralsCodeBody =>
      'Share it with the people you invite. They enter it while creating their account. Tap it to copy.';

  @override
  String get tutorialReferralsProgressTitle => 'The ones that count';

  @override
  String get tutorialReferralsProgressBody =>
      '3 active referrals unlock Gymrat. 5 unlock Gymrat Pro. The bar fills up to 5.';

  @override
  String get tutorialReferralsRulesTitle => 'When they stay active';

  @override
  String get tutorialReferralsRulesBody =>
      'Their first week in the app always counts. From the second week, they need at least 2 workouts in the previous week, Monday to Sunday. Drop below 3 or 5 and the plan steps down or goes away. A store purchase is left as is.';

  @override
  String get tutorialReferralsListTitle => 'Each invite';

  @override
  String get tutorialReferralsListBody =>
      'Active counts toward the plan. Inactive already used your code, but did not meet the workouts this week.';

  @override
  String get tutorialRoutinesTitle => 'Create a routine';

  @override
  String get tutorialRoutinesSubtitle => 'Name it, add exercises, and save it';

  @override
  String get tutorialRoutinesTabTitle => 'Your routine library';

  @override
  String get tutorialRoutinesTabBody =>
      'This is where routines live. Open one to edit it, or create a new one.';

  @override
  String get tutorialRoutinesCreateTitle => 'New routine';

  @override
  String get tutorialRoutinesCreateBody =>
      'The + opens a blank editor so you can build the session yourself.';

  @override
  String get tutorialRoutinesAiTitle => 'Generate with Coach';

  @override
  String get tutorialRoutinesAiBody =>
      'If you don’t want to start from scratch, AI suggests a routine from muscles and duration.';

  @override
  String get tutorialRoutinesNameTitle => 'Give it a name';

  @override
  String get tutorialRoutinesNameBody =>
      'A clear name (Push A, Legs, Hyrox…) makes it easy to pick on training day.';

  @override
  String get tutorialRoutinesAddTitle => 'Add exercises';

  @override
  String get tutorialRoutinesAddBody =>
      'Search the catalog. For each one you set sets, reps, and rest.';

  @override
  String get tutorialRoutinesSaveTitle => 'Save the routine';

  @override
  String get tutorialRoutinesSaveBody =>
      'When it’s ready, tap Save. It will show up in this tab to start a workout.';

  @override
  String get tutorialSmartRoutineTitle => 'Smart routine';

  @override
  String get tutorialSmartRoutineSubtitle =>
      'Pick muscles and let the app build the session';

  @override
  String get tutorialSmartRoutineTabTitle => 'Open Routines';

  @override
  String get tutorialSmartRoutineTabBody =>
      'Smart routine lives on this tab, next to building a routine yourself.';

  @override
  String get tutorialSmartRoutineButtonTitle => 'Open Smart routine';

  @override
  String get tutorialSmartRoutineButtonBody =>
      'It builds the session from the muscles you pick. Your recent exercises come first, then common gym staples.';

  @override
  String get tutorialSmartRoutineMusclesTitle => 'Pick specific muscles';

  @override
  String get tutorialSmartRoutineMusclesBody =>
      'You can be precise: upper chest, lats, or side delts. The order you tap them splits the exercises.';

  @override
  String get tutorialSmartRoutineGenerateTitle => 'Generate and review';

  @override
  String get tutorialSmartRoutineGenerateBody =>
      'Generate proposes the routine. In the preview you can swap an exercise for another of the same muscle, then save it.';

  @override
  String get tutorialSupersetTitle => 'Supersets and circuits';

  @override
  String get tutorialSupersetSubtitle => 'Link exercises and set rounds';

  @override
  String get tutorialSupersetTabTitle => 'Inside a routine';

  @override
  String get tutorialSupersetTabBody =>
      'Supersets are built in the routine editor, not during the workout.';

  @override
  String get tutorialSupersetCreateTitle => 'Open the editor';

  @override
  String get tutorialSupersetCreateBody =>
      'Create or edit a routine. Next you’ll see how to group exercises.';

  @override
  String get tutorialSupersetJoinTitle => 'Join with the next one';

  @override
  String get tutorialSupersetJoinBody =>
      'That groups two exercises into a superset: you do them back-to-back, with rest after the pair.';

  @override
  String get tutorialSupersetKindTitle => 'Superset or circuit';

  @override
  String get tutorialSupersetKindBody =>
      'Two exercises make a superset. Link a third and it becomes a circuit.';

  @override
  String get tutorialSupersetRoundsTitle => 'Group rounds';

  @override
  String get tutorialSupersetRoundsBody =>
      'Rounds are how many times you repeat the group. Rest comes after each round, not between exercises.';

  @override
  String get tutorialFoodLogTitle => 'Log and edit meals';

  @override
  String get tutorialFoodLogSubtitle =>
      'Change day, edit the budget, and adjust a food before saving';

  @override
  String get tutorialFoodLogWeekTitle => 'Change the day';

  @override
  String get tutorialFoodLogWeekBody =>
      'The week strip opens another day of your diary. You can’t jump into the future.';

  @override
  String get tutorialFoodLogBudgetTitle => 'Edit the calorie goal';

  @override
  String get tutorialFoodLogBudgetBody =>
      'This is where you change the daily calorie budget and how meals share it.';

  @override
  String get tutorialFoodLogAddTitle => 'Add to a meal';

  @override
  String get tutorialFoodLogAddBody =>
      'The + on breakfast, lunch, dinner, or snack opens logging for that block.';

  @override
  String get tutorialFoodLogSearchTitle => 'Find the food';

  @override
  String get tutorialFoodLogSearchBody =>
      'Type the name. After you pick it, the next screen lets you change grams, name, and macros before saving.';

  @override
  String get tutorialFoodLogModesTitle => 'Other ways to log';

  @override
  String get tutorialFoodLogModesBody =>
      'Quick add describes the plate with AI. Photo and barcode are on paid plans. Manual is by macros.';

  @override
  String get tutorialMealPlannerTitle => '7-day menu and AI chef';

  @override
  String get tutorialMealPlannerSubtitle =>
      'Build the week, the grocery list, and a plate from what you already have';

  @override
  String get tutorialMealPlannerEntryTitle => 'Open the menu and chef';

  @override
  String get tutorialMealPlannerEntryBody =>
      'This opens the 7-day plan and the chef that cooks from what is already in your kitchen.';

  @override
  String get tutorialMealPlannerTabsTitle => 'Two modes';

  @override
  String get tutorialMealPlannerTabsBody =>
      '7-day plan builds the week and the grocery list. Fridge chef invents one plate from what you already have.';

  @override
  String get tutorialMealPlannerTargetTitle => 'Uses today\'s goal';

  @override
  String get tutorialMealPlannerTargetBody =>
      'The menu uses your calories and protein. Change the goal in Food and the next menu follows those numbers.';

  @override
  String get tutorialMealPlannerPrefsTitle => 'Tastes and limits';

  @override
  String get tutorialMealPlannerPrefsBody =>
      'Optional. Ask for lactose-free, cheap, home cooking, or no fish. Leave it empty for a general menu.';

  @override
  String get tutorialMealPlannerGenerateTitle => 'Generate the week';

  @override
  String get tutorialMealPlannerGenerateBody =>
      'It creates 7 days of meals and a grocery list. It does not log them by itself. If you already have a menu, this replaces it. The free plan needs your own AI key.';

  @override
  String get tutorialMealPlannerDayTitle => 'Days and meals';

  @override
  String get tutorialMealPlannerDayBody =>
      'Each day lists its plates with calories and protein. If you have not generated yours yet, this is a sample in the same format.';

  @override
  String get tutorialMealPlannerRecipeTitle => 'Open the recipe';

  @override
  String get tutorialMealPlannerRecipeBody =>
      'View details shows ingredients and steps. The first time, AI writes them. After that they stay on that menu.';

  @override
  String get tutorialMealPlannerLogTitle => 'Log it today';

  @override
  String get tutorialMealPlannerLogBody =>
      'The + writes that plate into today\'s diary, in the breakfast, lunch, dinner, or snack it belongs to.';

  @override
  String get tutorialMealPlannerShoppingTitle => 'Grocery list';

  @override
  String get tutorialMealPlannerShoppingBody =>
      'It groups what to buy. Check items while you shop. Those checks clear when you leave or regenerate the menu.';

  @override
  String get tutorialMealPlannerChefTitle => 'Chef with your pantry';

  @override
  String get tutorialMealPlannerChefBody =>
      'Use this when you do not want the full week, just one plate from what is already in the fridge or cupboard.';

  @override
  String get tutorialMealPlannerPantryTitle => 'Write what you have';

  @override
  String get tutorialMealPlannerPantryBody =>
      'List loose ingredients: tuna, eggs, tortillas, avocado. The more specific you are, the better the recipe.';

  @override
  String get tutorialMealPlannerCookTitle => 'Create the recipe';

  @override
  String get tutorialMealPlannerCookBody =>
      'It suggests a plate that fits the calories you still have today and aims for a solid serving of protein.';

  @override
  String get tutorialMealPlannerSaveTitle => 'Save it to the diary';

  @override
  String get tutorialMealPlannerSaveBody =>
      'Log this meal today records it as lunch. Ask the chef again whenever the ingredients change.';

  @override
  String get tutorialWorkoutSessionTitle => 'During the workout';

  @override
  String get tutorialWorkoutSessionSubtitle =>
      'Start from a routine and edit the session';

  @override
  String get tutorialWorkoutSessionNeedsRoutine =>
      'Create at least one routine with exercises before this tutorial';

  @override
  String get tutorialWorkoutSessionStartTitle => 'Start from a routine';

  @override
  String get tutorialWorkoutSessionStartBody =>
      'From here you pick a routine you already created and launch the workout. If none is in progress, we open a practice session and cancel it when the tutorial ends.';

  @override
  String get tutorialWorkoutSessionAddTitle => 'Add exercises';

  @override
  String get tutorialWorkoutSessionAddBody =>
      'If you want something that wasn’t in the routine, add it here. It doesn’t change the saved routine.';

  @override
  String get tutorialWorkoutSessionSwapTitle => 'Swap an exercise';

  @override
  String get tutorialWorkoutSessionSwapBody =>
      'The ⋯ menu lets you swap it for a similar one or remove it. That only affects this session.';

  @override
  String get tutorialWorkoutSessionReorderTitle => 'Change the order';

  @override
  String get tutorialWorkoutSessionReorderBody =>
      'Drag the handle to reorder. This session’s order doesn’t change the routine.';

  @override
  String get tutorialWorkoutSessionRestTitle => 'Rest time';

  @override
  String get tutorialWorkoutSessionRestBody =>
      'This is where you choose how long to rest between sets. The timer starts when you complete a set.';

  @override
  String get tutorialWorkoutSessionAddSetTitle => 'Add sets';

  @override
  String get tutorialWorkoutSessionAddSetBody =>
      'Need an extra set? Tap here. Extra sets only apply to this workout.';

  @override
  String get tutorialWorkoutSessionRemoveSetTitle => 'Remove a set';

  @override
  String get tutorialWorkoutSessionRemoveSetBody =>
      'Swipe the set to the left to delete it if you added too many or won’t do it.';

  @override
  String get tutorialSetTypeStartTitle => 'Open the workout';

  @override
  String get tutorialSetTypeStartBody =>
      'This is where the session starts. If none is in progress, we open a practice workout from one of your routines and cancel it when you finish.';

  @override
  String get tutorialSetWarmupTitle => 'Warm-up sets';

  @override
  String get tutorialSetWarmupSubtitle =>
      'Prepare the muscle before the working weight';

  @override
  String get tutorialSetWarmupBadgeTitle => 'The circle marked W';

  @override
  String get tutorialSetWarmupBadgeBody =>
      'Tap the set circle until it shows W. You can also use + Warmup sets to insert two lighter sets first. Completed warm-ups count toward volume. They do not count for rank or weekly sets.';

  @override
  String get tutorialSetDropsetTitle => 'Dropsets';

  @override
  String get tutorialSetDropsetSubtitle => 'Each weight drop is its own set';

  @override
  String get tutorialSetDropsetBadgeTitle => 'The circle marked D';

  @override
  String get tutorialSetDropsetBadgeBody =>
      'Tap the circle until it shows D. Log each drop with the weight and reps you did. It counts toward volume. The app does not lower the weight for you.';

  @override
  String get tutorialSetFailureTitle => 'Failure sets';

  @override
  String get tutorialSetFailureSubtitle => 'When you cannot get another rep';

  @override
  String get tutorialSetFailureBadgeTitle => 'The circle marked F';

  @override
  String get tutorialSetFailureBadgeBody =>
      'Tap the circle until it shows F, then mark the set done. It does not ask for reps in reserve: it is saved as 0. It counts toward volume, and recovery treats it as the hardest kind of set.';

  @override
  String get tutorialWorkoutDemoName => 'Practice workout';

  @override
  String tutorialPendingNudgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending tutorials',
      one: '1 pending tutorial',
    );
    return '$_temp0';
  }

  @override
  String get tutorialPendingNudgeSheetTitle => 'Pending tutorials';

  @override
  String get tutorialPendingNudgeSheetBody =>
      'Mark them all as done, or we’ll show this reminder again tomorrow.';

  @override
  String get tutorialPendingNudgeMarkAll => 'Mark all tutorials as completed';

  @override
  String get tutorialPendingNudgeRemindLater => 'Remind me later';

  @override
  String get profileHubOfflineSubtitle => 'Offline exercise catalog';

  @override
  String get profileHubAccountSubtitle =>
      'Students, security, and delete account';

  @override
  String get profileHubStudents => 'My students';

  @override
  String get profileHubStudentsSubtitle => 'Manage your athlete roster';

  @override
  String get emptyRoutinesTitle => 'Your library is empty';

  @override
  String get emptyRoutinesSubtitle =>
      'Create your first routine or generate one with AI Coach.';

  @override
  String get emptyRoutinesAction => 'Create routine';

  @override
  String get emptyWorkoutsTitle => 'No workouts yet';

  @override
  String get emptyWorkoutsSubtitle =>
      'When you finish a session, your history will show up here.';

  @override
  String get emptyFeedTitle => 'The feed is quiet';

  @override
  String get emptyFeedSubtitle =>
      'Train, share a PR, or add friends to see activity.';

  @override
  String get coachWelcomeTitle => 'Your personal coach';

  @override
  String get coachWelcomeSubtitle =>
      'Ask about routines, nutrition, or form. Start with a suggestion.';

  @override
  String get progressRecordsSection => 'Personal records';

  @override
  String get progressOverviewSection => 'Overview';

  @override
  String get feedReactAction => 'React';

  @override
  String get feedCommentAction => 'Comment';

  @override
  String get feedEmptyCreatePost => 'Create post';

  @override
  String get feedEmptyFindFriends => 'Find friends';

  @override
  String get friendStatusAdd => 'Add';

  @override
  String get friendStatusPending => 'Pending';

  @override
  String get friendStatusFriends => 'Friends';

  @override
  String get leaderboardFilterScope => 'Scope';

  @override
  String get leaderboardFilterPeriod => 'Period';

  @override
  String get leaderboardFilterMetric => 'Metric';

  @override
  String get socialHeroInvite => 'Invite friend';

  @override
  String get feedComposePhoto => 'Photo';

  @override
  String get feedComposeCamera => 'Camera';

  @override
  String get feedComposePr => 'PR';

  @override
  String get profileHubReferralsTitle => 'Referrals';

  @override
  String get profileHubReferralsSubtitle =>
      'Your code, invited friends, and free plans';

  @override
  String get referralYourCode => 'Your code';

  @override
  String get referralCodeCopied => 'Code copied';

  @override
  String get referralProgressTitle => 'Active referrals';

  @override
  String referralProgressSubtitle(int active, int needed) {
    return '$active of $needed active · Gymrat at 3, Pro at 5';
  }

  @override
  String get referralConditionsTitle => 'How it works';

  @override
  String get referralConditionsBody =>
      'A referral counts as active during their first week in the app. From the second week, they need at least 2 completed workouts in the previous week (Monday to Sunday). 3 active referrals unlock free Gymrat; 5 unlock Gymrat Pro. If you drop below those numbers, the referral plan steps down or goes away. A store purchase is never changed.';

  @override
  String get referralListTitle => 'Your referrals';

  @override
  String get referralListEmpty =>
      'You haven\'t invited anyone yet. Share your code.';

  @override
  String get referralStatusActive => 'Active';

  @override
  String get referralStatusInactive => 'Inactive';

  @override
  String get subscriptionReferral => 'Referrals';

  @override
  String get onboardingDiscoveryTitle => 'How did you hear about FORGEN?';

  @override
  String get onboardingDiscoverySubtitle =>
      'Pick one. It helps us see what\'s working.';

  @override
  String get onboardingDiscoveryRequired =>
      'Choose how you heard about FORGEN.';

  @override
  String get onboardingDiscoveryReferral => 'Referral';

  @override
  String get onboardingDiscoveryTiktok => 'TikTok';

  @override
  String get onboardingDiscoveryFacebook => 'Facebook';

  @override
  String get onboardingDiscoveryInstagram => 'Instagram';

  @override
  String get onboardingDiscoveryOther => 'Other';

  @override
  String get onboardingReferralTitle => 'Did a friend refer you?';

  @override
  String get onboardingReferralSubtitle =>
      'If you have their code, enter it here. It\'s optional and won\'t show on your profile.';

  @override
  String get onboardingReferralHint => '482KMT';

  @override
  String get onboardingReferralSkip => 'Continue without a code';

  @override
  String get onboardingReferralInvalid => 'That code isn\'t the right format.';

  @override
  String get onboardingReferralNotFound => 'We couldn\'t find that code.';

  @override
  String get onboardingReferralSelf => 'You can\'t use your own code.';

  @override
  String get onboardingReferralFailed => 'Couldn\'t save the code. Try again.';

  @override
  String get notificationCenterTitle => 'Notifications';

  @override
  String get notificationCenterSubtitle =>
      'They arrive on your phone. They\'re on by default.';

  @override
  String get profileHubNotificationsSubtitle =>
      'Rest, friends, and social activity';

  @override
  String get notificationRestTitle => 'Rest timer finished';

  @override
  String get notificationRestSubtitle =>
      'Alert when the time between sets ends.';

  @override
  String get notificationFriendRequestsTitle => 'Friend requests';

  @override
  String get notificationFriendRequestsSubtitle =>
      'When someone wants to add you.';

  @override
  String get notificationCommentsTitle => 'Comments and reactions';

  @override
  String get notificationCommentsSubtitle =>
      'When someone replies or reacts to a post.';

  @override
  String get notificationRoutinesTitle => 'Routines and students';

  @override
  String get notificationRoutinesSubtitle =>
      'Shared routines and trainer requests.';

  @override
  String get notificationFriendActivityTitle => 'Friend activity';

  @override
  String get notificationFriendActivitySubtitle =>
      'Workouts, posts, levels, and records.';

  @override
  String get feedComposerPrompt => 'What did you train today?';

  @override
  String get feedComposerLockedSubtitle =>
      'Your workouts and achievements are shared automatically';

  @override
  String get feedPlanBadge => 'Gymrat';

  @override
  String get feedFilterAll => 'All';

  @override
  String get feedFilterWorkouts => 'Workouts';

  @override
  String get feedFilterAchievements => 'Achievements';

  @override
  String get feedFilterPosts => 'Posts';

  @override
  String get feedFilterEmpty => 'Nothing here this week.';

  @override
  String get feedWorkoutModeGym => 'Workout';

  @override
  String get feedWorkoutModeRun => 'Run';

  @override
  String get feedWorkoutModeHyrox => 'Hyrox';

  @override
  String get feedStatExercises => 'Exercises';

  @override
  String get feedStatSets => 'Sets';

  @override
  String get feedStatPace => 'Pace';

  @override
  String get feedAchievementMilestone => 'New badge';

  @override
  String get feedAchievementLevelUp => 'Leveled up';

  @override
  String get feedAchievementLevelUpSelf => 'You leveled up';

  @override
  String get feedAchievementPr => 'New record';

  @override
  String get feedSeeMore => 'more';

  @override
  String get feedSeeLess => 'less';

  @override
  String get feedRoutineLabel => 'Routine';

  @override
  String get feedRoutineView => 'View routine';

  @override
  String feedRoutineByAuthor(String name) {
    return '$name\'s routine';
  }

  @override
  String feedRoutineMore(int count) {
    return '+$count more';
  }

  @override
  String get feedRoutineSave => 'Save to my routines';

  @override
  String get feedRoutineOwnHint =>
      'This is how your friends see it. They can save it to their routines.';

  @override
  String get feedPostMenuTooltip => 'Options';

  @override
  String get feedComposeHintRich =>
      'Tell how it went, share a routine or show off a record…';

  @override
  String get feedComposeEmptyRich =>
      'Write something or add photos, a routine or a record';

  @override
  String get feedComposeRoutine => 'Routine';

  @override
  String feedComposePhotosLimit(int max) {
    return 'Up to $max photos per post';
  }

  @override
  String get feedComposePickRoutine => 'Choose a routine';

  @override
  String get feedComposeNoRoutines => 'You don\'t have saved routines yet';

  @override
  String get feedComposePickPr => 'Choose a record';

  @override
  String get feedComposeAudience => 'Your friends will see it for 7 days';

  @override
  String get feedComposeDiscardTitle => 'Discard post?';

  @override
  String get feedComposeDiscardBody =>
      'Your text and selected photos will be lost.';

  @override
  String get feedComposeDiscard => 'Discard';

  @override
  String get feedComposeKeepEditing => 'Keep editing';

  @override
  String get feedComposeRemove => 'Remove';

  @override
  String get feedPlanGateTitle => 'Post to the feed with Gymrat';

  @override
  String get feedPlanGateSubtitle =>
      'With Gymrat or Gymrat Pro you can share photos, routines and records with your friends. Your workouts and achievements are shared automatically on every plan.';

  @override
  String get feedPlanRequired =>
      'Posting to the feed is for Gymrat and Gymrat Pro.';

  @override
  String get routinePostToFeed => 'Post to feed';

  @override
  String get feedLoadFailed => 'Couldn\'t load the feed';

  @override
  String get feedRetry => 'Try again';

  @override
  String get trainingPlanTitle => 'Build a weekly plan';

  @override
  String get trainingPlanGroupName => 'Weekly plan';

  @override
  String get trainingPlanButtonSubtitle =>
      'Days, time, priority and equipment: one routine per training day';

  @override
  String get trainingDaysTitle => 'How many days a week will you train?';

  @override
  String get trainingDaysSubtitle =>
      'We\'ll build a routine for each training day.';

  @override
  String trainingDaysOption(int count) {
    return '$count days';
  }

  @override
  String get trainingDaysSplit2 => 'Full body in both sessions';

  @override
  String get trainingDaysSplit3 =>
      'Full body, or upper and lower based on your priority';

  @override
  String get trainingDaysSplit4 => 'Upper body and lower body, twice';

  @override
  String get trainingDaysSplit5 => 'Upper, lower, plus push and pull days';

  @override
  String get trainingDaysSplit6 => 'Push, pull and legs, twice a week';

  @override
  String get trainingDaysRecommended => 'Recommended';

  @override
  String get trainingFocusTitle => 'What do you want to improve first?';

  @override
  String get trainingFocusSubtitle =>
      'That area gets more volume without neglecting the rest of your body.';

  @override
  String get trainingFocusSpecific => 'Or a specific muscle';

  @override
  String get trainingFocusBodyHint => 'You can also tap the body';

  @override
  String get trainingEquipmentTitle => 'What equipment do you have?';

  @override
  String get trainingEquipmentSubtitle =>
      'We use the most common exercises you can do with your equipment.';

  @override
  String get trainingEquipmentCustomHint =>
      'Select what you have. Your bodyweight always counts.';

  @override
  String get trainingPlanSelectDays => 'Choose how many days you\'ll train.';

  @override
  String get trainingPlanSelectFocus => 'Choose what to prioritize.';

  @override
  String get trainingPlanSelectEquipment => 'Choose the equipment you have.';

  @override
  String get trainingPlanSeePlan => 'See my plan';

  @override
  String trainingPlanPreviewTitle(int count) {
    return 'Your $count-day plan';
  }

  @override
  String get trainingPlanPreviewSubtitle =>
      'Saving creates new routines. Your previous plan stays.';

  @override
  String get trainingPlanGroupNameLabel => 'Group name';

  @override
  String get trainingPlanGroupNameHint =>
      'This is how the routines in this plan are grouped. You can change it.';

  @override
  String trainingPlanSave(int count) {
    return 'Save $count routines';
  }

  @override
  String trainingPlanSaved(int count) {
    return 'Done, $count routines saved.';
  }

  @override
  String get trainingPlanEmpty =>
      'We couldn\'t find exercises for that equipment. Try another option.';

  @override
  String get routineCleanupTitle => 'Make room for your plan';

  @override
  String routineCleanupBody(int planCount, int used, int limit, int needed) {
    return 'Your plan has $planCount routines and you already have $used of $limit. Pick at least $needed to delete.';
  }

  @override
  String routineCleanupSelected(int selected, int needed) {
    return '$selected of $needed selected';
  }

  @override
  String get routineCleanupWarning => 'Deleted routines can\'t be recovered.';

  @override
  String get trainingSessionTitle => 'How long is each training day?';

  @override
  String get trainingSessionSubtitle =>
      'That decides how long each workout is.';

  @override
  String get trainingSessionOneHourHint =>
      'Up to 5 exercises, and no more than 4 sets each.';

  @override
  String get trainingSessionNinetyHint =>
      'Up to 7 exercises, and no more than 4 sets each.';

  @override
  String get trainingSessionTwoHoursHint =>
      'Up to 9 exercises, and no more than 4 sets each.';

  @override
  String get trainingCardioTitle => 'Cardio at the end?';

  @override
  String trainingCardioHint(int minutes) {
    return '$minutes min at the end of each day.';
  }

  @override
  String get trainingPlanSelectSession => 'Choose how long each workout lasts.';

  @override
  String get trainingPlanSelectCardio =>
      'Choose whether to finish with cardio.';

  @override
  String routineCleanupConfirm(int count) {
    return 'Delete $count and save';
  }
}
