import 'package:flutter/material.dart';

/// Ids estables y [GlobalKey]s para anclar el spotlight a controles reales.
abstract final class TutorialTargets {
  static const navTrain = 'navTrain';
  static const navFood = 'navFood';
  static const navProgress = 'navProgress';
  static const trainStart = 'trainStart';
  static const trainRoutinesTab = 'trainRoutinesTab';
  static const foodBudget = 'foodBudget';
  static const foodAddMeal = 'foodAddMeal';
  static const progressHero = 'progressHero';
  static const progressStats = 'progressStats';
  static const routineCreate = 'routineCreate';
  static const routineAi = 'routineAi';
  static const smartRoutineButton = 'smartRoutineButton';
  static const smartRoutineMuscles = 'smartRoutineMuscles';
  static const smartRoutineGenerate = 'smartRoutineGenerate';
  static const routineName = 'routineName';
  static const routineAddExercise = 'routineAddExercise';
  static const routineSave = 'routineSave';
  static const routineJoin = 'routineJoin';
  static const routineSupersetKind = 'routineSupersetKind';
  static const routineSupersetRounds = 'routineSupersetRounds';
  static const foodWeek = 'foodWeek';
  static const foodBudgetEdit = 'foodBudgetEdit';
  static const foodAddSearch = 'foodAddSearch';
  static const foodAddModes = 'foodAddModes';
  static const mealPlannerEntry = 'mealPlannerEntry';
  static const mealPlannerTabs = 'mealPlannerTabs';
  static const mealPlannerTarget = 'mealPlannerTarget';
  static const mealPlannerPrefs = 'mealPlannerPrefs';
  static const mealPlannerGenerate = 'mealPlannerGenerate';
  static const mealPlannerDay = 'mealPlannerDay';
  static const mealPlannerRecipe = 'mealPlannerRecipe';
  static const mealPlannerLogMeal = 'mealPlannerLogMeal';
  static const mealPlannerShopping = 'mealPlannerShopping';
  static const mealPlannerChefTab = 'mealPlannerChefTab';
  static const mealPlannerPantry = 'mealPlannerPantry';
  static const mealPlannerCook = 'mealPlannerCook';
  static const mealPlannerLogRecipe = 'mealPlannerLogRecipe';
  static const workoutAddExercise = 'workoutAddExercise';
  static const workoutSwap = 'workoutSwap';
  static const workoutReorder = 'workoutReorder';
  static const workoutRest = 'workoutRest';
  static const workoutAddSet = 'workoutAddSet';
  static const workoutRemoveSet = 'workoutRemoveSet';
  static const workoutSetType = 'workoutSetType';
  static const referralEntry = 'referralEntry';
  static const referralCode = 'referralCode';
  static const referralProgress = 'referralProgress';
  static const referralRules = 'referralRules';
  static const referralList = 'referralList';

  static final navTrainKey = GlobalKey(debugLabel: 'tutorial_navTrain');
  static final navFoodKey = GlobalKey(debugLabel: 'tutorial_navFood');
  static final navProgressKey = GlobalKey(debugLabel: 'tutorial_navProgress');
  static final trainStartKey = GlobalKey(debugLabel: 'tutorial_trainStart');
  static final trainRoutinesTabKey =
      GlobalKey(debugLabel: 'tutorial_trainRoutinesTab');
  static final foodBudgetKey = GlobalKey(debugLabel: 'tutorial_foodBudget');
  static final foodAddMealKey = GlobalKey(debugLabel: 'tutorial_foodAddMeal');
  static final progressHeroKey = GlobalKey(debugLabel: 'tutorial_progressHero');
  static final progressStatsKey =
      GlobalKey(debugLabel: 'tutorial_progressStats');
  static final routineCreateKey =
      GlobalKey(debugLabel: 'tutorial_routineCreate');
  static final routineAiKey = GlobalKey(debugLabel: 'tutorial_routineAi');
  static final smartRoutineButtonKey =
      GlobalKey(debugLabel: 'tutorial_smartRoutineButton');
  static final smartRoutineMusclesKey =
      GlobalKey(debugLabel: 'tutorial_smartRoutineMuscles');
  static final smartRoutineGenerateKey =
      GlobalKey(debugLabel: 'tutorial_smartRoutineGenerate');
  static final routineNameKey = GlobalKey(debugLabel: 'tutorial_routineName');
  static final routineAddExerciseKey =
      GlobalKey(debugLabel: 'tutorial_routineAddExercise');
  static final routineSaveKey = GlobalKey(debugLabel: 'tutorial_routineSave');
  static final routineJoinKey = GlobalKey(debugLabel: 'tutorial_routineJoin');
  static final routineSupersetKindKey =
      GlobalKey(debugLabel: 'tutorial_routineSupersetKind');
  static final routineSupersetRoundsKey =
      GlobalKey(debugLabel: 'tutorial_routineSupersetRounds');
  static final foodWeekKey = GlobalKey(debugLabel: 'tutorial_foodWeek');
  static final foodBudgetEditKey =
      GlobalKey(debugLabel: 'tutorial_foodBudgetEdit');
  static final foodAddSearchKey =
      GlobalKey(debugLabel: 'tutorial_foodAddSearch');
  static final foodAddModesKey = GlobalKey(debugLabel: 'tutorial_foodAddModes');
  static final mealPlannerEntryKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerEntry');
  static final mealPlannerTabsKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerTabs');
  static final mealPlannerTargetKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerTarget');
  static final mealPlannerPrefsKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerPrefs');
  static final mealPlannerGenerateKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerGenerate');
  static final mealPlannerDayKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerDay');
  static final mealPlannerRecipeKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerRecipe');
  static final mealPlannerLogMealKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerLogMeal');
  static final mealPlannerShoppingKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerShopping');
  static final mealPlannerChefTabKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerChefTab');
  static final mealPlannerPantryKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerPantry');
  static final mealPlannerCookKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerCook');
  static final mealPlannerLogRecipeKey =
      GlobalKey(debugLabel: 'tutorial_mealPlannerLogRecipe');
  static final workoutAddExerciseKey =
      GlobalKey(debugLabel: 'tutorial_workoutAddExercise');
  static final workoutSwapKey = GlobalKey(debugLabel: 'tutorial_workoutSwap');
  static final workoutReorderKey =
      GlobalKey(debugLabel: 'tutorial_workoutReorder');
  static final workoutRestKey = GlobalKey(debugLabel: 'tutorial_workoutRest');
  static final workoutAddSetKey =
      GlobalKey(debugLabel: 'tutorial_workoutAddSet');
  static final workoutRemoveSetKey =
      GlobalKey(debugLabel: 'tutorial_workoutRemoveSet');
  static final workoutSetTypeKey =
      GlobalKey(debugLabel: 'tutorial_workoutSetType');
  static final referralEntryKey =
      GlobalKey(debugLabel: 'tutorial_referralEntry');
  static final referralCodeKey = GlobalKey(debugLabel: 'tutorial_referralCode');
  static final referralProgressKey =
      GlobalKey(debugLabel: 'tutorial_referralProgress');
  static final referralRulesKey =
      GlobalKey(debugLabel: 'tutorial_referralRules');
  static final referralListKey = GlobalKey(debugLabel: 'tutorial_referralList');

  static GlobalKey? keyFor(String targetId) {
    return switch (targetId) {
      navTrain => navTrainKey,
      navFood => navFoodKey,
      navProgress => navProgressKey,
      trainStart => trainStartKey,
      trainRoutinesTab => trainRoutinesTabKey,
      foodBudget => foodBudgetKey,
      foodAddMeal => foodAddMealKey,
      progressHero => progressHeroKey,
      progressStats => progressStatsKey,
      routineCreate => routineCreateKey,
      routineAi => routineAiKey,
      smartRoutineButton => smartRoutineButtonKey,
      smartRoutineMuscles => smartRoutineMusclesKey,
      smartRoutineGenerate => smartRoutineGenerateKey,
      routineName => routineNameKey,
      routineAddExercise => routineAddExerciseKey,
      routineSave => routineSaveKey,
      routineJoin => routineJoinKey,
      routineSupersetKind => routineSupersetKindKey,
      routineSupersetRounds => routineSupersetRoundsKey,
      foodWeek => foodWeekKey,
      foodBudgetEdit => foodBudgetEditKey,
      foodAddSearch => foodAddSearchKey,
      foodAddModes => foodAddModesKey,
      mealPlannerEntry => mealPlannerEntryKey,
      mealPlannerTabs => mealPlannerTabsKey,
      mealPlannerTarget => mealPlannerTargetKey,
      mealPlannerPrefs => mealPlannerPrefsKey,
      mealPlannerGenerate => mealPlannerGenerateKey,
      mealPlannerDay => mealPlannerDayKey,
      mealPlannerRecipe => mealPlannerRecipeKey,
      mealPlannerLogMeal => mealPlannerLogMealKey,
      mealPlannerShopping => mealPlannerShoppingKey,
      mealPlannerChefTab => mealPlannerChefTabKey,
      mealPlannerPantry => mealPlannerPantryKey,
      mealPlannerCook => mealPlannerCookKey,
      mealPlannerLogRecipe => mealPlannerLogRecipeKey,
      workoutAddExercise => workoutAddExerciseKey,
      workoutSwap => workoutSwapKey,
      workoutReorder => workoutReorderKey,
      workoutRest => workoutRestKey,
      workoutAddSet => workoutAddSetKey,
      workoutRemoveSet => workoutRemoveSetKey,
      workoutSetType => workoutSetTypeKey,
      referralEntry => referralEntryKey,
      referralCode => referralCodeKey,
      referralProgress => referralProgressKey,
      referralRules => referralRulesKey,
      referralList => referralListKey,
      _ => null,
    };
  }
}
