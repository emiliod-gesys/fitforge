import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'FORGEN'**
  String get appTitle;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @notDefined.
  ///
  /// In es, this message translates to:
  /// **'No definido'**
  String get notDefined;

  /// No description provided for @user.
  ///
  /// In es, this message translates to:
  /// **'Usuario'**
  String get user;

  /// No description provided for @errorGeneric.
  ///
  /// In es, this message translates to:
  /// **'Error: {message}'**
  String errorGeneric(String message);

  /// No description provided for @enterValue.
  ///
  /// In es, this message translates to:
  /// **'Ingresa el valor'**
  String get enterValue;

  /// No description provided for @years.
  ///
  /// In es, this message translates to:
  /// **'años'**
  String get years;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando…'**
  String get loading;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @apply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get apply;

  /// No description provided for @generate.
  ///
  /// In es, this message translates to:
  /// **'Generar'**
  String get generate;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @share.
  ///
  /// In es, this message translates to:
  /// **'Compartir'**
  String get share;

  /// No description provided for @view.
  ///
  /// In es, this message translates to:
  /// **'Ver'**
  String get view;

  /// No description provided for @active.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get active;

  /// No description provided for @minutes.
  ///
  /// In es, this message translates to:
  /// **'min'**
  String get minutes;

  /// No description provided for @minSuffix.
  ///
  /// In es, this message translates to:
  /// **'{n} min'**
  String minSuffix(int n);

  /// No description provided for @navWorkout.
  ///
  /// In es, this message translates to:
  /// **'Entreno'**
  String get navWorkout;

  /// No description provided for @navTrain.
  ///
  /// In es, this message translates to:
  /// **'Entrenar'**
  String get navTrain;

  /// No description provided for @navRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas'**
  String get navRoutines;

  /// No description provided for @trainTabToday.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get trainTabToday;

  /// No description provided for @trainTabRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas'**
  String get trainTabRoutines;

  /// No description provided for @navCoach.
  ///
  /// In es, this message translates to:
  /// **'Coach'**
  String get navCoach;

  /// No description provided for @navFood.
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get navFood;

  /// No description provided for @navProgress.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get navProgress;

  /// No description provided for @navSocial.
  ///
  /// In es, this message translates to:
  /// **'Social'**
  String get navSocial;

  /// No description provided for @navStudents.
  ///
  /// In es, this message translates to:
  /// **'Alumnos'**
  String get navStudents;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @coachAi.
  ///
  /// In es, this message translates to:
  /// **'Coach IA'**
  String get coachAi;

  /// No description provided for @profileTitle.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get profileTitle;

  /// No description provided for @profileDedication.
  ///
  /// In es, this message translates to:
  /// **'Esta app nunca hubiera existido sin la motivación de mis hermanos Diego y Rodrigo, que me inspiraron a buscar un estilo de vida más saludable, LIGHT WEIGHT BABY!'**
  String get profileDedication;

  /// No description provided for @personalData.
  ///
  /// In es, this message translates to:
  /// **'Datos personales'**
  String get personalData;

  /// No description provided for @profileOnboardingTitle.
  ///
  /// In es, this message translates to:
  /// **'Completa tu perfil'**
  String get profileOnboardingTitle;

  /// No description provided for @profileOnboardingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Necesitamos estos datos para personalizar entrenamientos, nutrición y progreso.'**
  String get profileOnboardingSubtitle;

  /// No description provided for @profileOnboardingNickname.
  ///
  /// In es, this message translates to:
  /// **'Nombre o apodo'**
  String get profileOnboardingNickname;

  /// No description provided for @profileOnboardingContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get profileOnboardingContinue;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido a FORGEN'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Entrena, registra comida y mide tu progreso en un solo lugar.'**
  String get onboardingWelcomeSubtitle;

  /// No description provided for @onboardingWelcomeBulletTrain.
  ///
  /// In es, this message translates to:
  /// **'Rutinas de gym, Hyrox y running con GPS'**
  String get onboardingWelcomeBulletTrain;

  /// No description provided for @onboardingWelcomeBulletFood.
  ///
  /// In es, this message translates to:
  /// **'Diario de comida con presupuesto calórico diario'**
  String get onboardingWelcomeBulletFood;

  /// No description provided for @onboardingWelcomeBulletProgress.
  ///
  /// In es, this message translates to:
  /// **'XP, récords y progreso compartible'**
  String get onboardingWelcomeBulletProgress;

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige tu idioma'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingLanguageSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Verás FORGEN en este idioma. Puedes cambiarlo después en Perfil.'**
  String get onboardingLanguageSubtitle;

  /// No description provided for @fitnessGoalCalorieSurplus.
  ///
  /// In es, this message translates to:
  /// **'Superávit moderado'**
  String get fitnessGoalCalorieSurplus;

  /// No description provided for @fitnessGoalCalorieDeficit.
  ///
  /// In es, this message translates to:
  /// **'Déficit moderado'**
  String get fitnessGoalCalorieDeficit;

  /// No description provided for @fitnessGoalCalorieMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento calórico'**
  String get fitnessGoalCalorieMaintenance;

  /// No description provided for @fitnessGoalCalorieStrength.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento o superávit'**
  String get fitnessGoalCalorieStrength;

  /// No description provided for @onboardingStepOf.
  ///
  /// In es, this message translates to:
  /// **'Paso {current} de {total}'**
  String onboardingStepOf(int current, int total);

  /// No description provided for @onboardingAboutYouTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuéntanos sobre ti'**
  String get onboardingAboutYouTitle;

  /// No description provided for @onboardingAboutYouSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige tu avatar y cuéntanos lo básico para personalizar calorías y progreso.'**
  String get onboardingAboutYouSubtitle;

  /// No description provided for @onboardingBodyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu cuerpo'**
  String get onboardingBodyTitle;

  /// No description provided for @onboardingBodySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Usamos altura y peso para estimar calorías quemadas y tu meta diaria.'**
  String get onboardingBodySubtitle;

  /// No description provided for @onboardingGoalsTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu objetivo'**
  String get onboardingGoalsTitle;

  /// No description provided for @onboardingGoalsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Define cómo entrenar y comer según lo que buscas.'**
  String get onboardingGoalsSubtitle;

  /// No description provided for @onboardingModesTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo entrenas?'**
  String get onboardingModesTitle;

  /// No description provided for @onboardingModesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Activa modos extra si corres o preparas Hyrox. Siempre puedes cambiarlos en Perfil.'**
  String get onboardingModesSubtitle;

  /// No description provided for @onboardingRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu primera rutina'**
  String get onboardingRoutineTitle;

  /// No description provided for @onboardingRoutineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Abre el editor real de rutinas, ponle nombre, añade ejercicios y guarda.'**
  String get onboardingRoutineSubtitle;

  /// No description provided for @onboardingRoutineOpenAction.
  ///
  /// In es, this message translates to:
  /// **'Abrir editor de rutinas'**
  String get onboardingRoutineOpenAction;

  /// No description provided for @onboardingRoutineOpenHint.
  ///
  /// In es, this message translates to:
  /// **'Es el mismo editor que en Entrenar → Rutinas. Necesitas un nombre y al menos un ejercicio antes de guardar.'**
  String get onboardingRoutineOpenHint;

  /// No description provided for @onboardingRoutineNameHint.
  ///
  /// In es, this message translates to:
  /// **'Mi primera rutina'**
  String get onboardingRoutineNameHint;

  /// No description provided for @onboardingRoutineExercisesTitle.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get onboardingRoutineExercisesTitle;

  /// No description provided for @onboardingRoutineExercisesHint.
  ///
  /// In es, this message translates to:
  /// **'Busca en el catálogo y elige uno o más. Puedes ajustar series y reps después en el editor.'**
  String get onboardingRoutineExercisesHint;

  /// No description provided for @onboardingRoutineAddExercise.
  ///
  /// In es, this message translates to:
  /// **'Añadir ejercicio'**
  String get onboardingRoutineAddExercise;

  /// No description provided for @onboardingRoutineExerciseRequired.
  ///
  /// In es, this message translates to:
  /// **'Añade al menos un ejercicio antes de crear la rutina'**
  String get onboardingRoutineExerciseRequired;

  /// No description provided for @onboardingRoutineCreateAction.
  ///
  /// In es, this message translates to:
  /// **'Crear rutina'**
  String get onboardingRoutineCreateAction;

  /// No description provided for @onboardingRoutineCreated.
  ///
  /// In es, this message translates to:
  /// **'¡Rutina creada! La encontrarás en Entrenar → Rutinas.'**
  String get onboardingRoutineCreated;

  /// No description provided for @onboardingRoutineNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para la rutina'**
  String get onboardingRoutineNameRequired;

  /// No description provided for @onboardingFoodTitle.
  ///
  /// In es, this message translates to:
  /// **'Registro rápido de comida'**
  String get onboardingFoodTitle;

  /// No description provided for @onboardingFoodSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Registra un desayuno con Quick add (IA), luego bórralo en Comida para aprender el flujo.'**
  String get onboardingFoodSubtitle;

  /// No description provided for @onboardingFoodOpenAction.
  ///
  /// In es, this message translates to:
  /// **'Registrar desayuno'**
  String get onboardingFoodOpenAction;

  /// No description provided for @onboardingFoodOpenDiary.
  ///
  /// In es, this message translates to:
  /// **'Ir a Comida'**
  String get onboardingFoodOpenDiary;

  /// No description provided for @onboardingFoodPracticeBanner.
  ///
  /// In es, this message translates to:
  /// **'Paso de onboarding: desliza esta entrada y bórrala para continuar.'**
  String get onboardingFoodPracticeBanner;

  /// No description provided for @onboardingFoodExampleName.
  ///
  /// In es, this message translates to:
  /// **'2 huevos revueltos con queso y pan integral'**
  String get onboardingFoodExampleName;

  /// No description provided for @onboardingFoodRegisterAction.
  ///
  /// In es, this message translates to:
  /// **'Registrar comida'**
  String get onboardingFoodRegisterAction;

  /// No description provided for @onboardingFoodRegistered.
  ///
  /// In es, this message translates to:
  /// **'Comida registrada en tu diario de hoy.'**
  String get onboardingFoodRegistered;

  /// No description provided for @onboardingFoodDeleteHint.
  ///
  /// In es, this message translates to:
  /// **'Bórrala para terminar este paso — así aprendes el flujo completo.'**
  String get onboardingFoodDeleteHint;

  /// No description provided for @onboardingFoodDeleted.
  ///
  /// In es, this message translates to:
  /// **'Entrada eliminada. ¡Listo!'**
  String get onboardingFoodDeleted;

  /// No description provided for @onboardingDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Todo listo!'**
  String get onboardingDoneTitle;

  /// No description provided for @onboardingDoneSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu perfil está configurado. Empieza tu primer entrenamiento cuando quieras.'**
  String get onboardingDoneSubtitle;

  /// No description provided for @onboardingDoneAction.
  ///
  /// In es, this message translates to:
  /// **'Entrar a FORGEN'**
  String get onboardingDoneAction;

  /// No description provided for @onboardingNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get onboardingBack;

  /// No description provided for @onboardingSkipModes.
  ///
  /// In es, this message translates to:
  /// **'Continuar sin modos extra'**
  String get onboardingSkipModes;

  /// No description provided for @onboardingSelectGoal.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un objetivo'**
  String get onboardingSelectGoal;

  /// No description provided for @onboardingSelectExperience.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu nivel'**
  String get onboardingSelectExperience;

  /// No description provided for @onboardingSelectActivity.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu nivel de actividad diaria'**
  String get onboardingSelectActivity;

  /// No description provided for @onboardingActivityTitle.
  ///
  /// In es, this message translates to:
  /// **'Actividad diaria'**
  String get onboardingActivityTitle;

  /// No description provided for @onboardingActivitySubtitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué tan activo eres fuera del gym? Nos ayuda a estimar calorías y metas de nutrición.'**
  String get onboardingActivitySubtitle;

  /// No description provided for @weightUpdateTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualiza tu peso'**
  String get weightUpdateTitle;

  /// No description provided for @weightUpdateMessage.
  ///
  /// In es, this message translates to:
  /// **'Han pasado más de 15 días desde tu último registro. Actualiza tu peso para mantener tus métricas precisas.'**
  String get weightUpdateMessage;

  /// No description provided for @weightUpdateSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar peso'**
  String get weightUpdateSave;

  /// No description provided for @weightInvalid.
  ///
  /// In es, this message translates to:
  /// **'Indica un peso válido'**
  String get weightInvalid;

  /// No description provided for @genderRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu género'**
  String get genderRequired;

  /// No description provided for @heightInvalid.
  ///
  /// In es, this message translates to:
  /// **'Indica una altura válida (50–280 cm)'**
  String get heightInvalid;

  /// No description provided for @ageInvalid.
  ///
  /// In es, this message translates to:
  /// **'Indica una edad válida (13–119 años)'**
  String get ageInvalid;

  /// No description provided for @displayName.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get displayName;

  /// No description provided for @displayNameTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu nombre'**
  String get displayNameTitle;

  /// No description provided for @displayNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre'**
  String get displayNameRequired;

  /// No description provided for @age.
  ///
  /// In es, this message translates to:
  /// **'Edad'**
  String get age;

  /// No description provided for @gender.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get gender;

  /// No description provided for @height.
  ///
  /// In es, this message translates to:
  /// **'Altura'**
  String get height;

  /// No description provided for @preferredLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma preferido'**
  String get preferredLanguage;

  /// No description provided for @unitSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema de unidades'**
  String get unitSystem;

  /// No description provided for @accentColor.
  ///
  /// In es, this message translates to:
  /// **'Color de acento'**
  String get accentColor;

  /// No description provided for @accentColorHint.
  ///
  /// In es, this message translates to:
  /// **'Personaliza el color principal de la app'**
  String get accentColorHint;

  /// No description provided for @accentGold.
  ///
  /// In es, this message translates to:
  /// **'Dorado'**
  String get accentGold;

  /// No description provided for @accentOrange.
  ///
  /// In es, this message translates to:
  /// **'Naranja'**
  String get accentOrange;

  /// No description provided for @accentCobalt.
  ///
  /// In es, this message translates to:
  /// **'Azul'**
  String get accentCobalt;

  /// No description provided for @accentViolet.
  ///
  /// In es, this message translates to:
  /// **'Violeta'**
  String get accentViolet;

  /// No description provided for @accentEmerald.
  ///
  /// In es, this message translates to:
  /// **'Verde'**
  String get accentEmerald;

  /// No description provided for @accentRose.
  ///
  /// In es, this message translates to:
  /// **'Rosado'**
  String get accentRose;

  /// No description provided for @accentCrimson.
  ///
  /// In es, this message translates to:
  /// **'Carmesí'**
  String get accentCrimson;

  /// No description provided for @accentCyan.
  ///
  /// In es, this message translates to:
  /// **'Cian'**
  String get accentCyan;

  /// No description provided for @accentTeal.
  ///
  /// In es, this message translates to:
  /// **'Turquesa'**
  String get accentTeal;

  /// No description provided for @accentIndigo.
  ///
  /// In es, this message translates to:
  /// **'Índigo'**
  String get accentIndigo;

  /// No description provided for @accentAmber.
  ///
  /// In es, this message translates to:
  /// **'Ámbar'**
  String get accentAmber;

  /// No description provided for @accentLime.
  ///
  /// In es, this message translates to:
  /// **'Lima'**
  String get accentLime;

  /// No description provided for @kilograms.
  ///
  /// In es, this message translates to:
  /// **'Kilogramos'**
  String get kilograms;

  /// No description provided for @pounds.
  ///
  /// In es, this message translates to:
  /// **'Libras'**
  String get pounds;

  /// No description provided for @bodyMetrics.
  ///
  /// In es, this message translates to:
  /// **'Métricas corporales'**
  String get bodyMetrics;

  /// No description provided for @trainingConfig.
  ///
  /// In es, this message translates to:
  /// **'Configuración de entrenamiento'**
  String get trainingConfig;

  /// No description provided for @personalTrainerMode.
  ///
  /// In es, this message translates to:
  /// **'Modo entrenador personal'**
  String get personalTrainerMode;

  /// No description provided for @personalTrainerModeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Activa la pestaña Alumnos para monitorear clientes'**
  String get personalTrainerModeSubtitle;

  /// No description provided for @personalTrainerModeEnabled.
  ///
  /// In es, this message translates to:
  /// **'Modo entrenador activado. Pestaña Alumnos disponible.'**
  String get personalTrainerModeEnabled;

  /// No description provided for @personalTrainerModeDisabled.
  ///
  /// In es, this message translates to:
  /// **'Modo entrenador desactivado.'**
  String get personalTrainerModeDisabled;

  /// No description provided for @personalTrainerModeFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cambiar el modo: {message}'**
  String personalTrainerModeFailed(String message);

  /// No description provided for @trainerModeRequired.
  ///
  /// In es, this message translates to:
  /// **'Activa el modo entrenador personal en tu Perfil para usar esta sección.'**
  String get trainerModeRequired;

  /// No description provided for @studentsScreenHint.
  ///
  /// In es, this message translates to:
  /// **'Envía una solicitud a tus amigos para agregarlos como alumnos. Solo verás sus datos cuando la acepten.'**
  String get studentsScreenHint;

  /// No description provided for @studentsCount.
  ///
  /// In es, this message translates to:
  /// **'Alumnos ({count})'**
  String studentsCount(int count);

  /// No description provided for @studentsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes alumnos. Envía una solicitud a tus amigos desde la lista de abajo.'**
  String get studentsEmpty;

  /// No description provided for @addStudentFromFriends.
  ///
  /// In es, this message translates to:
  /// **'Agregar desde amigos'**
  String get addStudentFromFriends;

  /// No description provided for @addStudentEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay amigos disponibles. Primero deben ser amigos aceptados.'**
  String get addStudentEmpty;

  /// No description provided for @addStudentAction.
  ///
  /// In es, this message translates to:
  /// **'Agregar alumno'**
  String get addStudentAction;

  /// No description provided for @sendStudentRequestAction.
  ///
  /// In es, this message translates to:
  /// **'Enviar solicitud'**
  String get sendStudentRequestAction;

  /// No description provided for @studentAdded.
  ///
  /// In es, this message translates to:
  /// **'Alumno agregado'**
  String get studentAdded;

  /// No description provided for @studentRequestSent.
  ///
  /// In es, this message translates to:
  /// **'Solicitud enviada. El alumno debe aceptarla.'**
  String get studentRequestSent;

  /// No description provided for @studentRequestCanceled.
  ///
  /// In es, this message translates to:
  /// **'Solicitud cancelada'**
  String get studentRequestCanceled;

  /// No description provided for @studentRequestsSentSection.
  ///
  /// In es, this message translates to:
  /// **'Solicitudes enviadas'**
  String get studentRequestsSentSection;

  /// No description provided for @studentRequestPendingLabel.
  ///
  /// In es, this message translates to:
  /// **'Pendiente de aprobación'**
  String get studentRequestPendingLabel;

  /// No description provided for @trainerRequestAccepted.
  ///
  /// In es, this message translates to:
  /// **'Solicitud aceptada. Ahora tienes un entrenador.'**
  String get trainerRequestAccepted;

  /// No description provided for @trainerRequestDeclined.
  ///
  /// In es, this message translates to:
  /// **'Solicitud rechazada'**
  String get trainerRequestDeclined;

  /// No description provided for @addStudentFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo agregar: {message}'**
  String addStudentFailed(String message);

  /// No description provided for @removeStudentTitle.
  ///
  /// In es, this message translates to:
  /// **'Quitar alumno'**
  String get removeStudentTitle;

  /// No description provided for @removeStudentMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar a {name} de tus alumnos?'**
  String removeStudentMessage(String name);

  /// No description provided for @removeStudentAction.
  ///
  /// In es, this message translates to:
  /// **'Eliminar alumno'**
  String get removeStudentAction;

  /// No description provided for @studentDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Alumno'**
  String get studentDetailTitle;

  /// No description provided for @studentNotFound.
  ///
  /// In es, this message translates to:
  /// **'Alumno no encontrado'**
  String get studentNotFound;

  /// No description provided for @studentRecoveryTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperación muscular'**
  String get studentRecoveryTitle;

  /// No description provided for @studentNutritionTitle.
  ///
  /// In es, this message translates to:
  /// **'Nutrición de hoy'**
  String get studentNutritionTitle;

  /// No description provided for @studentNutritionTitleDate.
  ///
  /// In es, this message translates to:
  /// **'Nutrición del {date}'**
  String studentNutritionTitleDate(String date);

  /// No description provided for @studentWorkoutsTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenos recientes'**
  String get studentWorkoutsTitle;

  /// No description provided for @studentWorkoutsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Este alumno aún no ha registrado entrenos completados.'**
  String get studentWorkoutsEmpty;

  /// No description provided for @studentRoutinesTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas del alumno'**
  String get studentRoutinesTitle;

  /// No description provided for @studentRoutinesEmpty.
  ///
  /// In es, this message translates to:
  /// **'Este alumno aún no tiene rutinas.'**
  String get studentRoutinesEmpty;

  /// No description provided for @studentRoutineNew.
  ///
  /// In es, this message translates to:
  /// **'Nueva rutina para alumno'**
  String get studentRoutineNew;

  /// No description provided for @studentRoutineSendMine.
  ///
  /// In es, this message translates to:
  /// **'Enviar una de mis rutinas'**
  String get studentRoutineSendMine;

  /// No description provided for @studentRoutineSendTitle.
  ///
  /// In es, this message translates to:
  /// **'Enviar rutina al alumno'**
  String get studentRoutineSendTitle;

  /// No description provided for @studentRoutineSendHint.
  ///
  /// In es, this message translates to:
  /// **'Se copia a las rutinas del alumno. La tuya no cambia.'**
  String get studentRoutineSendHint;

  /// No description provided for @studentRoutineSendEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes rutinas guardadas para enviar.'**
  String get studentRoutineSendEmpty;

  /// No description provided for @studentRoutineSent.
  ///
  /// In es, this message translates to:
  /// **'Rutina enviada al alumno'**
  String get studentRoutineSent;

  /// No description provided for @studentRoutineEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar rutina del alumno'**
  String get studentRoutineEdit;

  /// No description provided for @deleteRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar rutina'**
  String get deleteRoutineTitle;

  /// No description provided for @deleteRoutineMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar la rutina \"{name}\"?'**
  String deleteRoutineMessage(String name);

  /// No description provided for @goal.
  ///
  /// In es, this message translates to:
  /// **'Objetivo'**
  String get goal;

  /// No description provided for @experienceLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel de experiencia'**
  String get experienceLevel;

  /// No description provided for @activityLevel.
  ///
  /// In es, this message translates to:
  /// **'Actividad fuera del gym'**
  String get activityLevel;

  /// No description provided for @activityLevelTitle.
  ///
  /// In es, this message translates to:
  /// **'Actividad diaria aparte del gym'**
  String get activityLevelTitle;

  /// No description provided for @activityLevelHint.
  ///
  /// In es, this message translates to:
  /// **'No cuentes entrenamientos ni actividades que registras por separado. Si indicas pasos en Presupuesto calórico, sustituyen a este nivel.'**
  String get activityLevelHint;

  /// No description provided for @nutritionYouthActivity.
  ///
  /// In es, this message translates to:
  /// **'Actividad diaria total'**
  String get nutritionYouthActivity;

  /// No description provided for @nutritionYouthActivityHint.
  ///
  /// In es, this message translates to:
  /// **'Incluye tu rutina diaria, juegos, deporte y entrenamientos. Elige el nivel que mejor representa una semana habitual.'**
  String get nutritionYouthActivityHint;

  /// No description provided for @nutritionYouthNote.
  ///
  /// In es, this message translates to:
  /// **'De 13 a 17 años estimamos la energía para crecer y para toda la actividad del día. Es una referencia, no un límite. Para personalizar tu alimentación, consulta a un profesional de nutrición pediátrica.'**
  String get nutritionYouthNote;

  /// No description provided for @activitySedentary.
  ///
  /// In es, this message translates to:
  /// **'Sedentario'**
  String get activitySedentary;

  /// No description provided for @activityModerate.
  ///
  /// In es, this message translates to:
  /// **'Moderado'**
  String get activityModerate;

  /// No description provided for @activityHigh.
  ///
  /// In es, this message translates to:
  /// **'Alto'**
  String get activityHigh;

  /// No description provided for @activitySedentaryDescription.
  ///
  /// In es, this message translates to:
  /// **'Menos de 4 mil pasos diarios'**
  String get activitySedentaryDescription;

  /// No description provided for @activityModerateDescription.
  ///
  /// In es, this message translates to:
  /// **'Entre 4 mil y 10 mil pasos diarios'**
  String get activityModerateDescription;

  /// No description provided for @activityHighDescription.
  ///
  /// In es, this message translates to:
  /// **'Más de 10 mil pasos diarios'**
  String get activityHighDescription;

  /// No description provided for @activityLevelFootnote.
  ///
  /// In es, this message translates to:
  /// **'Estas son aproximaciones de actividad física para ayudar a orientar al usuario.'**
  String get activityLevelFootnote;

  /// No description provided for @restTimerAlert.
  ///
  /// In es, this message translates to:
  /// **'Aviso de descanso'**
  String get restTimerAlert;

  /// No description provided for @restTimerActiveTitle.
  ///
  /// In es, this message translates to:
  /// **'Descanso Activo'**
  String get restTimerActiveTitle;

  /// No description provided for @restTimerAlertTitle.
  ///
  /// In es, this message translates to:
  /// **'Fin del descanso'**
  String get restTimerAlertTitle;

  /// No description provided for @restTimerAlertSound.
  ///
  /// In es, this message translates to:
  /// **'Sonido'**
  String get restTimerAlertSound;

  /// No description provided for @restTimerAlertVibration.
  ///
  /// In es, this message translates to:
  /// **'Vibración'**
  String get restTimerAlertVibration;

  /// No description provided for @restTimerAlertBoth.
  ///
  /// In es, this message translates to:
  /// **'Sonido y vibración'**
  String get restTimerAlertBoth;

  /// No description provided for @aiSection.
  ///
  /// In es, this message translates to:
  /// **'Inteligencia artificial'**
  String get aiSection;

  /// No description provided for @apiKeys.
  ///
  /// In es, this message translates to:
  /// **'API Keys (OpenAI / Gemini)'**
  String get apiKeys;

  /// No description provided for @apiKeysConfigured.
  ///
  /// In es, this message translates to:
  /// **'Configurado ({provider})'**
  String apiKeysConfigured(String provider);

  /// No description provided for @apiKeysNotConfigured.
  ///
  /// In es, this message translates to:
  /// **'No configurado'**
  String get apiKeysNotConfigured;

  /// No description provided for @advancedSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes avanzados'**
  String get advancedSettings;

  /// No description provided for @advancedSettingsHint.
  ///
  /// In es, this message translates to:
  /// **'Opciones para usuarios con experiencia'**
  String get advancedSettingsHint;

  /// No description provided for @bringYourOwnAi.
  ///
  /// In es, this message translates to:
  /// **'Conectar tu cuenta de IA'**
  String get bringYourOwnAi;

  /// No description provided for @bringYourOwnAiSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Usa tu propia cuenta de OpenAI, Gemini o Claude'**
  String get bringYourOwnAiSubtitle;

  /// No description provided for @apiKeysNotAvailableOnPaidPlan.
  ///
  /// In es, this message translates to:
  /// **'Tu plan ya incluye IA — no necesitas una API key propia'**
  String get apiKeysNotAvailableOnPaidPlan;

  /// No description provided for @featureGymratPlansOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo para usuarios Gymrat y Gymrat Pro'**
  String get featureGymratPlansOnly;

  /// No description provided for @featureGymratProOnly.
  ///
  /// In es, this message translates to:
  /// **'Solo para usuarios Gymrat Pro'**
  String get featureGymratProOnly;

  /// No description provided for @subscriptionTierGymrat.
  ///
  /// In es, this message translates to:
  /// **'Gymrat'**
  String get subscriptionTierGymrat;

  /// No description provided for @subscriptionTierGymratPro.
  ///
  /// In es, this message translates to:
  /// **'Gymrat Pro'**
  String get subscriptionTierGymratPro;

  /// No description provided for @hyroxMode.
  ///
  /// In es, this message translates to:
  /// **'Modo Hyrox'**
  String get hyroxMode;

  /// No description provided for @hyroxModeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Añade 3 rutinas progresivas (Prep → Build → Race). No cuentan en tu límite de rutinas.'**
  String get hyroxModeSubtitle;

  /// No description provided for @hyroxModeEnabled.
  ///
  /// In es, this message translates to:
  /// **'Modo Hyrox activado · 3 rutinas listas en Rutinas'**
  String get hyroxModeEnabled;

  /// No description provided for @hyroxModeDisabled.
  ///
  /// In es, this message translates to:
  /// **'Modo Hyrox desactivado · rutinas Hyrox eliminadas'**
  String get hyroxModeDisabled;

  /// No description provided for @hyroxRoutinePrepName.
  ///
  /// In es, this message translates to:
  /// **'Hyrox 1 · Preparación'**
  String get hyroxRoutinePrepName;

  /// No description provided for @hyroxRoutineBuildName.
  ///
  /// In es, this message translates to:
  /// **'Hyrox 2 · Progresión'**
  String get hyroxRoutineBuildName;

  /// No description provided for @hyroxRoutineRaceName.
  ///
  /// In es, this message translates to:
  /// **'Hyrox 3 · Día de carrera'**
  String get hyroxRoutineRaceName;

  /// No description provided for @hyroxRoutinePrepSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Fundamentos Hyrox (~50% distancias oficiales). Enfócate en técnica y ritmo.'**
  String get hyroxRoutinePrepSubtitle;

  /// No description provided for @hyroxRoutineBuildSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Volumen intermedio (~75%). Acerca cargas y splits al ritmo de carrera.'**
  String get hyroxRoutineBuildSubtitle;

  /// No description provided for @hyroxRoutineRaceSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Simulación Race Day a estándares oficiales (100%). Cronometra cada fase.'**
  String get hyroxRoutineRaceSubtitle;

  /// No description provided for @runnerMode.
  ///
  /// In es, this message translates to:
  /// **'Modo runner'**
  String get runnerMode;

  /// No description provided for @runnerModeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Añade Salir a correr (GPS), Salir a caminar (GPS) y Correr en cinta. No cuentan en tu límite de rutinas.'**
  String get runnerModeSubtitle;

  /// No description provided for @runnerModeEnabled.
  ///
  /// In es, this message translates to:
  /// **'Modo runner activado · 3 rutinas listas en Rutinas'**
  String get runnerModeEnabled;

  /// No description provided for @runnerModeDisabled.
  ///
  /// In es, this message translates to:
  /// **'Modo runner desactivado · rutinas runner eliminadas'**
  String get runnerModeDisabled;

  /// No description provided for @runnerSystemBadge.
  ///
  /// In es, this message translates to:
  /// **'Runner'**
  String get runnerSystemBadge;

  /// No description provided for @runnerSystemLocked.
  ///
  /// In es, this message translates to:
  /// **'Rutina del sistema runner · no se puede editar ni eliminar'**
  String get runnerSystemLocked;

  /// No description provided for @runnerStart.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get runnerStart;

  /// No description provided for @runnerStartOutdoor.
  ///
  /// In es, this message translates to:
  /// **'Salir a correr'**
  String get runnerStartOutdoor;

  /// No description provided for @runnerStartOutdoorWalk.
  ///
  /// In es, this message translates to:
  /// **'Salir a caminar'**
  String get runnerStartOutdoorWalk;

  /// No description provided for @runnerStartTreadmill.
  ///
  /// In es, this message translates to:
  /// **'Correr en cinta'**
  String get runnerStartTreadmill;

  /// No description provided for @runnerRoutineOutdoorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Carrera outdoor con GPS, ritmo, splits y desnivel.'**
  String get runnerRoutineOutdoorSubtitle;

  /// No description provided for @runnerRoutineOutdoorWalkSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Caminata outdoor con GPS, ritmo, splits y desnivel.'**
  String get runnerRoutineOutdoorWalkSubtitle;

  /// No description provided for @runnerRoutineTreadmillSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Carrera en cinta con inclinación, distancia y ritmo.'**
  String get runnerRoutineTreadmillSubtitle;

  /// No description provided for @runnerSurfaceTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde vas a correr?'**
  String get runnerSurfaceTitle;

  /// No description provided for @runnerSurfaceHint.
  ///
  /// In es, this message translates to:
  /// **'Esto ayuda a contextualizar tu sesión en el historial.'**
  String get runnerSurfaceHint;

  /// No description provided for @runnerWalkSurfaceTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde vas a caminar?'**
  String get runnerWalkSurfaceTitle;

  /// No description provided for @runnerWalkSurfaceHint.
  ///
  /// In es, this message translates to:
  /// **'Esto ayuda a contextualizar tu sesión en el historial.'**
  String get runnerWalkSurfaceHint;

  /// No description provided for @runnerSurfaceAsphalt.
  ///
  /// In es, this message translates to:
  /// **'Asfalto / calle'**
  String get runnerSurfaceAsphalt;

  /// No description provided for @runnerSurfaceAsphaltDesc.
  ///
  /// In es, this message translates to:
  /// **'Carretera, aceras urbanas o paseos pavimentados.'**
  String get runnerSurfaceAsphaltDesc;

  /// No description provided for @runnerSurfaceTrack.
  ///
  /// In es, this message translates to:
  /// **'Pista'**
  String get runnerSurfaceTrack;

  /// No description provided for @runnerSurfaceTrackDesc.
  ///
  /// In es, this message translates to:
  /// **'Pista de atletismo o superficie sintética uniforme.'**
  String get runnerSurfaceTrackDesc;

  /// No description provided for @runnerSurfaceTrail.
  ///
  /// In es, this message translates to:
  /// **'Trail / sendero'**
  String get runnerSurfaceTrail;

  /// No description provided for @runnerSurfaceTrailDesc.
  ///
  /// In es, this message translates to:
  /// **'Tierra, montaña o terreno irregular.'**
  String get runnerSurfaceTrailDesc;

  /// No description provided for @runnerAcquiringGps.
  ///
  /// In es, this message translates to:
  /// **'Obteniendo señal GPS…'**
  String get runnerAcquiringGps;

  /// No description provided for @runnerGpsDenied.
  ///
  /// In es, this message translates to:
  /// **'Activa la ubicación y concede permisos para registrar tu carrera.'**
  String get runnerGpsDenied;

  /// No description provided for @runnerBackgroundLocationTitle.
  ///
  /// In es, this message translates to:
  /// **'Ubicación en segundo plano'**
  String get runnerBackgroundLocationTitle;

  /// No description provided for @runnerBackgroundLocationBody.
  ///
  /// In es, this message translates to:
  /// **'FORGEN recoge datos de ubicación para registrar la distancia, el ritmo y la ruta de tu carrera o caminata al aire libre, incluso cuando la app está cerrada o no se está usando.'**
  String get runnerBackgroundLocationBody;

  /// No description provided for @runnerBackgroundLocationAccept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get runnerBackgroundLocationAccept;

  /// No description provided for @runnerBackgroundLocationDecline.
  ///
  /// In es, this message translates to:
  /// **'No permitir'**
  String get runnerBackgroundLocationDecline;

  /// No description provided for @runnerNoDistance.
  ///
  /// In es, this message translates to:
  /// **'No se registró distancia. Espera unos segundos con GPS activo o muévete un poco más.'**
  String get runnerNoDistance;

  /// No description provided for @runnerTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get runnerTime;

  /// No description provided for @runnerDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get runnerDistance;

  /// No description provided for @runnerPace.
  ///
  /// In es, this message translates to:
  /// **'Ritmo'**
  String get runnerPace;

  /// No description provided for @runnerPause.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get runnerPause;

  /// No description provided for @runnerResume.
  ///
  /// In es, this message translates to:
  /// **'Reanudar'**
  String get runnerResume;

  /// No description provided for @runnerFinish.
  ///
  /// In es, this message translates to:
  /// **'Finalizar'**
  String get runnerFinish;

  /// No description provided for @runnerSplitsTitle.
  ///
  /// In es, this message translates to:
  /// **'Splits por km'**
  String get runnerSplitsTitle;

  /// No description provided for @runnerSplitKm.
  ///
  /// In es, this message translates to:
  /// **'Km {km}'**
  String runnerSplitKm(int km);

  /// No description provided for @runnerInclineLabel.
  ///
  /// In es, this message translates to:
  /// **'Inclinación de la cinta'**
  String get runnerInclineLabel;

  /// No description provided for @runnerInclineHelper.
  ///
  /// In es, this message translates to:
  /// **'0% si está plana'**
  String get runnerInclineHelper;

  /// No description provided for @runnerInclineRequired.
  ///
  /// In es, this message translates to:
  /// **'Indica la inclinación (puede ser 0%)'**
  String get runnerInclineRequired;

  /// No description provided for @runnerTreadmillHint.
  ///
  /// In es, this message translates to:
  /// **'Pulsa iniciar cuando estés en la cinta. Al terminar, indica inclinación y distancia.'**
  String get runnerTreadmillHint;

  /// No description provided for @runnerSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen de carrera'**
  String get runnerSummaryTitle;

  /// No description provided for @runnerWalkSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen de caminata'**
  String get runnerWalkSummaryTitle;

  /// No description provided for @runnerRouteTitle.
  ///
  /// In es, this message translates to:
  /// **'Ruta'**
  String get runnerRouteTitle;

  /// No description provided for @runnerAvgPace.
  ///
  /// In es, this message translates to:
  /// **'Ritmo medio'**
  String get runnerAvgPace;

  /// No description provided for @runnerElevationLabel.
  ///
  /// In es, this message translates to:
  /// **'Desnivel'**
  String get runnerElevationLabel;

  /// No description provided for @runnerElevationGain.
  ///
  /// In es, this message translates to:
  /// **'Total ganado'**
  String get runnerElevationGain;

  /// No description provided for @runnerElevationLoss.
  ///
  /// In es, this message translates to:
  /// **'Total perdido'**
  String get runnerElevationLoss;

  /// No description provided for @runnerElevationNet.
  ///
  /// In es, this message translates to:
  /// **'Neto'**
  String get runnerElevationNet;

  /// No description provided for @runnerAutoStartHint.
  ///
  /// In es, this message translates to:
  /// **'¡A correr! El cronómetro y las métricas iniciarán solas al detectar movimiento.'**
  String get runnerAutoStartHint;

  /// No description provided for @runnerWalkAutoStartHint.
  ///
  /// In es, this message translates to:
  /// **'¡A caminar! El cronómetro y las métricas iniciarán solas al detectar movimiento.'**
  String get runnerWalkAutoStartHint;

  /// No description provided for @hyroxSystemBadge.
  ///
  /// In es, this message translates to:
  /// **'Hyrox'**
  String get hyroxSystemBadge;

  /// No description provided for @hyroxSystemLocked.
  ///
  /// In es, this message translates to:
  /// **'Rutina sistema Hyrox. Desactiva el modo Hyrox en Perfil para quitarla.'**
  String get hyroxSystemLocked;

  /// No description provided for @hyroxPhaseTimer.
  ///
  /// In es, this message translates to:
  /// **'Fase {phase}/{total}'**
  String hyroxPhaseTimer(int phase, int total);

  /// No description provided for @hyroxPhaseSplit.
  ///
  /// In es, this message translates to:
  /// **'Split de fase'**
  String get hyroxPhaseSplit;

  /// No description provided for @hyroxTargetDistance.
  ///
  /// In es, this message translates to:
  /// **'Objetivo: {meters} m'**
  String hyroxTargetDistance(int meters);

  /// No description provided for @hyroxStationDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho'**
  String get hyroxStationDone;

  /// No description provided for @hyroxStartRace.
  ///
  /// In es, this message translates to:
  /// **'Iniciar'**
  String get hyroxStartRace;

  /// No description provided for @hyroxReadyToStart.
  ///
  /// In es, this message translates to:
  /// **'Pulsa Iniciar cuando estés listo. El cronómetro global arranca al darle.'**
  String get hyroxReadyToStart;

  /// No description provided for @hyroxStationCompleted.
  ///
  /// In es, this message translates to:
  /// **'Completado'**
  String get hyroxStationCompleted;

  /// No description provided for @hyroxStationFixedHint.
  ///
  /// In es, this message translates to:
  /// **'Peso y distancia fijos (estándar Hyrox)'**
  String get hyroxStationFixedHint;

  /// No description provided for @hyroxSplitsSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Tiempos por estación'**
  String get hyroxSplitsSummaryTitle;

  /// No description provided for @hyroxValidationRejected.
  ///
  /// In es, this message translates to:
  /// **'Este Hyrox no cuenta para clasificación: detectamos tiempos o datos fuera de lo humanamente posible.'**
  String get hyroxValidationRejected;

  /// No description provided for @hyroxValidationSuspicious.
  ///
  /// In es, this message translates to:
  /// **'Este Hyrox quedó marcado para revisión por métricas inusuales.'**
  String get hyroxValidationSuspicious;

  /// No description provided for @workoutValidationRejected.
  ///
  /// In es, this message translates to:
  /// **'Este entreno no cuenta para leaderboards: detectamos métricas fuera de lo humanamente posible.'**
  String get workoutValidationRejected;

  /// No description provided for @workoutValidationSuspicious.
  ///
  /// In es, this message translates to:
  /// **'Este entreno quedó marcado para revisión y no sumará en leaderboards por métricas inusuales.'**
  String get workoutValidationSuspicious;

  /// No description provided for @leaderboardMetricHyrox.
  ///
  /// In es, this message translates to:
  /// **'Hyrox Race'**
  String get leaderboardMetricHyrox;

  /// No description provided for @aiCoachSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Recomendaciones personalizadas'**
  String get aiCoachSubtitle;

  /// No description provided for @proactiveAi.
  ///
  /// In es, this message translates to:
  /// **'IA proactiva'**
  String get proactiveAi;

  /// No description provided for @proactiveAiDescription.
  ///
  /// In es, this message translates to:
  /// **'Sugiere pesos, reps y tips durante el entreno sin que se lo pidas'**
  String get proactiveAiDescription;

  /// No description provided for @proactiveAiSubtitleOff.
  ///
  /// In es, this message translates to:
  /// **'La IA solo responde cuando le escribes'**
  String get proactiveAiSubtitleOff;

  /// No description provided for @proactiveAiSubtitleOn.
  ///
  /// In es, this message translates to:
  /// **'Activada'**
  String get proactiveAiSubtitleOn;

  /// No description provided for @proactiveAiEnableTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Activar IA proactiva?'**
  String get proactiveAiEnableTitle;

  /// No description provided for @proactiveAiEnableMessage.
  ///
  /// In es, this message translates to:
  /// **'FORGEN podrá enviarte sugerencias al iniciar el entreno sin que las pidas.'**
  String get proactiveAiEnableMessage;

  /// No description provided for @proactiveAiEnableConfirm.
  ///
  /// In es, this message translates to:
  /// **'Activar'**
  String get proactiveAiEnableConfirm;

  /// No description provided for @voiceAssistant.
  ///
  /// In es, this message translates to:
  /// **'Asistente de voz'**
  String get voiceAssistant;

  /// No description provided for @voiceAssistantDescription.
  ///
  /// In es, this message translates to:
  /// **'Botón flotante: tócalo y dile a Forgen qué hacer'**
  String get voiceAssistantDescription;

  /// No description provided for @voiceAssistantIntroTitle.
  ///
  /// In es, this message translates to:
  /// **'Qué puede hacer Forgen por voz (BETA)'**
  String get voiceAssistantIntroTitle;

  /// No description provided for @voiceAssistantIntroBody.
  ///
  /// In es, this message translates to:
  /// **'Toca el botón flotante del micrófono. Forgen dice «Dime» y te escucha hasta que hagas una pausa, o hasta que vuelvas a tocar el botón. Arrástralo para cambiarlo de lugar.\n\n• Crear una rutina: «crea una rutina de hombros y brazos».\n• En un entrenamiento, agregar un ejercicio: «agrega curl de bíceps con mancuernas».\n• Con el ejercicio abierto, registrar una serie: «registra 60 libras y 12 reps».\n• Series de calentamiento, dropsets o al fallo: «agrega dropsets, hice 8 reps con 150, 6 con 100 y 7 con 80».\n• En una serie normal, el RIR: «anota 80 kilos por 8 con rir 2».\n• Anotar comida: «comí 200 gramos de pollo». Si no dices desayuno, almuerzo o cena, Forgen elige según la hora.\n• Agregar o quitar series: «agrega una serie» o «quita la última serie».\n• Cambiar el descanso: «descanso de 90 segundos».\n• Preguntar cómo vas de comida o cuál es tu récord.\n\nEl micrófono solo se abre cuando tocas el botón.'**
  String get voiceAssistantIntroBody;

  /// No description provided for @voiceAssistantIntroClose.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get voiceAssistantIntroClose;

  /// No description provided for @aiCalculatingWorkoutSuggestions.
  ///
  /// In es, this message translates to:
  /// **'Calculando sugerencias de IA…'**
  String get aiCalculatingWorkoutSuggestions;

  /// No description provided for @aiWorkoutSuggestionsApplied.
  ///
  /// In es, this message translates to:
  /// **'Series sugeridas por IA según tu historial y objetivo'**
  String get aiWorkoutSuggestionsApplied;

  /// No description provided for @fitnessGoalTitle.
  ///
  /// In es, this message translates to:
  /// **'Objetivo fitness'**
  String get fitnessGoalTitle;

  /// No description provided for @fitnessGoalHint.
  ///
  /// In es, this message translates to:
  /// **'Tu objetivo ajusta cómo la IA programa tus entrenos y tu objetivo calórico diario.'**
  String get fitnessGoalHint;

  /// No description provided for @fitnessGoalTrainingLabel.
  ///
  /// In es, this message translates to:
  /// **'Entreno'**
  String get fitnessGoalTrainingLabel;

  /// No description provided for @fitnessGoalDietLabel.
  ///
  /// In es, this message translates to:
  /// **'Dieta'**
  String get fitnessGoalDietLabel;

  /// No description provided for @goalHypertrophyTraining.
  ///
  /// In es, this message translates to:
  /// **'3-5 series de trabajo, 8-12 reps, progresión de peso y volumen. Compuestos + aislamiento.'**
  String get goalHypertrophyTraining;

  /// No description provided for @goalHypertrophyDiet.
  ///
  /// In es, this message translates to:
  /// **'Ligero superávit calórico (+8%), ~2 g de proteína por kg de peso.'**
  String get goalHypertrophyDiet;

  /// No description provided for @goalStrengthTraining.
  ///
  /// In es, this message translates to:
  /// **'3-6 series, 3-6 reps con cargas altas. Aproximaciones en levantamientos compuestos.'**
  String get goalStrengthTraining;

  /// No description provided for @goalStrengthDiet.
  ///
  /// In es, this message translates to:
  /// **'Elige mantenimiento (0 %) o superávit en Presupuesto calórico. Valor inicial: +8 %.'**
  String get goalStrengthDiet;

  /// No description provided for @goalRecompositionTraining.
  ///
  /// In es, this message translates to:
  /// **'Combina fuerza progresiva y trabajo de hipertrofia con suficiente recuperación.'**
  String get goalRecompositionTraining;

  /// No description provided for @goalRecompositionDiet.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento como punto de partida y proteína ajustada a tu peso y entrenamiento.'**
  String get goalRecompositionDiet;

  /// No description provided for @goalFatLossTraining.
  ///
  /// In es, this message translates to:
  /// **'2-4 series, 12-20 reps, descansos cortos. Prioriza volumen y densidad de entreno.'**
  String get goalFatLossTraining;

  /// No description provided for @goalFatLossDiet.
  ///
  /// In es, this message translates to:
  /// **'Déficit inicial del 15 %. La proteína se adapta a tu peso, composición y entrenamiento.'**
  String get goalFatLossDiet;

  /// No description provided for @goalEnduranceTraining.
  ///
  /// In es, this message translates to:
  /// **'2-3 series, 15+ reps o cardio por tiempo/distancia. Menos carga, más repeticiones.'**
  String get goalEnduranceTraining;

  /// No description provided for @goalEnduranceDiet.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento con más carbohidratos según la carga de entrenamiento.'**
  String get goalEnduranceDiet;

  /// No description provided for @goalMaintenanceTraining.
  ///
  /// In es, this message translates to:
  /// **'Respeta tu historial reciente, sin forzar progresión agresiva.'**
  String get goalMaintenanceTraining;

  /// No description provided for @goalMaintenanceDiet.
  ///
  /// In es, this message translates to:
  /// **'Calorías de mantenimiento (TDEE), macros equilibrados (~1,6 g proteína/kg).'**
  String get goalMaintenanceDiet;

  /// No description provided for @fitnessGoalFootnote.
  ///
  /// In es, this message translates to:
  /// **'La IA proactiva y tu presupuesto calórico usan este objetivo. Puedes cambiarlo cuando quieras.'**
  String get fitnessGoalFootnote;

  /// No description provided for @experienceTitle.
  ///
  /// In es, this message translates to:
  /// **'Nivel de experiencia'**
  String get experienceTitle;

  /// No description provided for @genderMale.
  ///
  /// In es, this message translates to:
  /// **'Masculino'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In es, this message translates to:
  /// **'Femenino'**
  String get genderFemale;

  /// No description provided for @genderNonBinary.
  ///
  /// In es, this message translates to:
  /// **'No binario'**
  String get genderNonBinary;

  /// No description provided for @genderPreferNotSay.
  ///
  /// In es, this message translates to:
  /// **'Prefiero no decir'**
  String get genderPreferNotSay;

  /// No description provided for @genderTitle.
  ///
  /// In es, this message translates to:
  /// **'Género'**
  String get genderTitle;

  /// No description provided for @ageTitle.
  ///
  /// In es, this message translates to:
  /// **'Edad'**
  String get ageTitle;

  /// No description provided for @heightTitle.
  ///
  /// In es, this message translates to:
  /// **'Altura'**
  String get heightTitle;

  /// No description provided for @languageTitle.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get languageTitle;

  /// No description provided for @languageEs.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageEs;

  /// No description provided for @languageEn.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @feet.
  ///
  /// In es, this message translates to:
  /// **'Pies'**
  String get feet;

  /// No description provided for @inches.
  ///
  /// In es, this message translates to:
  /// **'Pulgadas'**
  String get inches;

  /// No description provided for @goalHypertrophy.
  ///
  /// In es, this message translates to:
  /// **'Hipertrofia'**
  String get goalHypertrophy;

  /// No description provided for @goalStrength.
  ///
  /// In es, this message translates to:
  /// **'Fuerza'**
  String get goalStrength;

  /// No description provided for @goalFatLoss.
  ///
  /// In es, this message translates to:
  /// **'Pérdida de grasa'**
  String get goalFatLoss;

  /// No description provided for @goalRecomposition.
  ///
  /// In es, this message translates to:
  /// **'Recomposición corporal'**
  String get goalRecomposition;

  /// No description provided for @goalEndurance.
  ///
  /// In es, this message translates to:
  /// **'Resistencia'**
  String get goalEndurance;

  /// No description provided for @goalMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get goalMaintenance;

  /// No description provided for @expBeginner.
  ///
  /// In es, this message translates to:
  /// **'principiante'**
  String get expBeginner;

  /// No description provided for @expIntermediate.
  ///
  /// In es, this message translates to:
  /// **'intermedio'**
  String get expIntermediate;

  /// No description provided for @expAdvanced.
  ///
  /// In es, this message translates to:
  /// **'avanzado'**
  String get expAdvanced;

  /// No description provided for @progressTitle.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get progressTitle;

  /// No description provided for @progressMyTrainerLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu entrenador personal'**
  String get progressMyTrainerLabel;

  /// No description provided for @bluegymShortsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Un short al azar'**
  String get bluegymShortsSubtitle;

  /// No description provided for @bluegymShortsAnother.
  ///
  /// In es, this message translates to:
  /// **'Otro short'**
  String get bluegymShortsAnother;

  /// No description provided for @bluegymShortsLoadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los shorts de BlueGym.'**
  String get bluegymShortsLoadFailed;

  /// No description provided for @bluegymShortsRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get bluegymShortsRetry;

  /// No description provided for @progressTotalXp.
  ///
  /// In es, this message translates to:
  /// **'{total} XP totales'**
  String progressTotalXp(String total);

  /// No description provided for @progressXpToNext.
  ///
  /// In es, this message translates to:
  /// **'Faltan {remaining} XP para nivel {level}'**
  String progressXpToNext(int remaining, int level);

  /// No description provided for @progressStatsNewPrs.
  ///
  /// In es, this message translates to:
  /// **'PRs nuevos'**
  String get progressStatsNewPrs;

  /// No description provided for @progressStatsMonthlyWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Entrenos del mes'**
  String get progressStatsMonthlyWorkouts;

  /// No description provided for @progressStatsMonthlyVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen del mes'**
  String get progressStatsMonthlyVolume;

  /// No description provided for @progressStatsMonthlyPrs.
  ///
  /// In es, this message translates to:
  /// **'PRs del mes'**
  String get progressStatsMonthlyPrs;

  /// No description provided for @progressStreakWeeks.
  ///
  /// In es, this message translates to:
  /// **'{count} sem'**
  String progressStreakWeeks(int count);

  /// No description provided for @progressRecentPrs.
  ///
  /// In es, this message translates to:
  /// **'PRs recientes'**
  String get progressRecentPrs;

  /// No description provided for @progressAllRecords.
  ///
  /// In es, this message translates to:
  /// **'Todos los récords'**
  String get progressAllRecords;

  /// No description provided for @progressNewPrBadge.
  ///
  /// In es, this message translates to:
  /// **'Nuevo'**
  String get progressNewPrBadge;

  /// No description provided for @progressVolumeTrend.
  ///
  /// In es, this message translates to:
  /// **'Tendencia de volumen'**
  String get progressVolumeTrend;

  /// No description provided for @progressTrainingCalendarTitle.
  ///
  /// In es, this message translates to:
  /// **'Constancia'**
  String get progressTrainingCalendarTitle;

  /// No description provided for @progressTrainingRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get progressTrainingRest;

  /// No description provided for @progressTrainingSession.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get progressTrainingSession;

  /// No description provided for @progressTrainingDayCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 día} other{{count} días}}'**
  String progressTrainingDayCount(int count);

  /// No description provided for @progressTrainingEmpty.
  ///
  /// In es, this message translates to:
  /// **'Completa un entreno y ese día queda marcado.'**
  String get progressTrainingEmpty;

  /// No description provided for @progressVsLastMonth.
  ///
  /// In es, this message translates to:
  /// **'{delta} vs el mes pasado'**
  String progressVsLastMonth(String delta);

  /// No description provided for @progressSameAsLastMonth.
  ///
  /// In es, this message translates to:
  /// **'Igual que el mes pasado'**
  String get progressSameAsLastMonth;

  /// No description provided for @progressExerciseCurveTitle.
  ///
  /// In es, this message translates to:
  /// **'Progreso de un ejercicio'**
  String get progressExerciseCurveTitle;

  /// No description provided for @progressExercisePickerTitle.
  ///
  /// In es, this message translates to:
  /// **'Elegir ejercicio'**
  String get progressExercisePickerTitle;

  /// No description provided for @progressExerciseCurveEmpty.
  ///
  /// In es, this message translates to:
  /// **'Cuando completes un ejercicio, aquí verás cómo cambia su peso.'**
  String get progressExerciseCurveEmpty;

  /// No description provided for @progressExerciseCurveNeedAnother.
  ///
  /// In es, this message translates to:
  /// **'Completa otra sesión de este ejercicio para ver la curva.'**
  String get progressExerciseCurveNeedAnother;

  /// No description provided for @progressExerciseCurveLatest.
  ///
  /// In es, this message translates to:
  /// **'Última sesión: {detail}'**
  String progressExerciseCurveLatest(String detail);

  /// No description provided for @progressBodyTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo'**
  String get progressBodyTitle;

  /// No description provided for @progressMilestoneNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente: {target}'**
  String progressMilestoneNext(String target);

  /// No description provided for @playerLevelTitle.
  ///
  /// In es, this message translates to:
  /// **'Nivel {level}'**
  String playerLevelTitle(int level);

  /// No description provided for @playerXpProgress.
  ///
  /// In es, this message translates to:
  /// **'{current} / {total} XP'**
  String playerXpProgress(int current, int total);

  /// No description provided for @playerLevelMax.
  ///
  /// In es, this message translates to:
  /// **'Nivel máximo alcanzado'**
  String get playerLevelMax;

  /// No description provided for @playerLevelTierMythic.
  ///
  /// In es, this message translates to:
  /// **'Mítico'**
  String get playerLevelTierMythic;

  /// No description provided for @playerLevelTierImmortal.
  ///
  /// In es, this message translates to:
  /// **'Inmortal'**
  String get playerLevelTierImmortal;

  /// No description provided for @xpEarned.
  ///
  /// In es, this message translates to:
  /// **'+{xp} XP'**
  String xpEarned(int xp);

  /// No description provided for @foodGoalXpEarned.
  ///
  /// In es, this message translates to:
  /// **'+{xp} XP por llegar al 90% de tu meta'**
  String foodGoalXpEarned(int xp);

  /// No description provided for @levelUp.
  ///
  /// In es, this message translates to:
  /// **'¡Subiste de nivel!'**
  String get levelUp;

  /// No description provided for @rankUp.
  ///
  /// In es, this message translates to:
  /// **'¡Nuevo rango!'**
  String get rankUp;

  /// No description provided for @shareRankUp.
  ///
  /// In es, this message translates to:
  /// **'⭐ ¡Ascendiste a {rank}! (Nivel {level})'**
  String shareRankUp(String rank, int level);

  /// No description provided for @streakXpBonus.
  ///
  /// In es, this message translates to:
  /// **'Bonus racha ×{multiplier}'**
  String streakXpBonus(String multiplier);

  /// No description provided for @workouts30d.
  ///
  /// In es, this message translates to:
  /// **'Entrenos (30 d)'**
  String get workouts30d;

  /// No description provided for @volume30d.
  ///
  /// In es, this message translates to:
  /// **'Volumen (30 d)'**
  String get volume30d;

  /// No description provided for @progressLast7Days.
  ///
  /// In es, this message translates to:
  /// **'Últimos 7 días'**
  String get progressLast7Days;

  /// No description provided for @progressAllTime.
  ///
  /// In es, this message translates to:
  /// **'Histórico'**
  String get progressAllTime;

  /// No description provided for @progressWorkoutsLabel.
  ///
  /// In es, this message translates to:
  /// **'Entrenos'**
  String get progressWorkoutsLabel;

  /// No description provided for @progressVolumeLabel.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get progressVolumeLabel;

  /// No description provided for @progressCaloriesLabel.
  ///
  /// In es, this message translates to:
  /// **'Calorías'**
  String get progressCaloriesLabel;

  /// No description provided for @volumePerWorkout.
  ///
  /// In es, this message translates to:
  /// **'Volumen por día'**
  String get volumePerWorkout;

  /// No description provided for @last10Days.
  ///
  /// In es, this message translates to:
  /// **'Últimos 10 días'**
  String get last10Days;

  /// No description provided for @completeWorkoutsForVolume.
  ///
  /// In es, this message translates to:
  /// **'Completa entrenamientos para ver tu volumen'**
  String get completeWorkoutsForVolume;

  /// No description provided for @milestonesTitle.
  ///
  /// In es, this message translates to:
  /// **'Medallas'**
  String get milestonesTitle;

  /// No description provided for @milestonesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Desbloquea medallas al alcanzar metas acumuladas'**
  String get milestonesSubtitle;

  /// No description provided for @milestoneCategoryReps.
  ///
  /// In es, this message translates to:
  /// **'Reps'**
  String get milestoneCategoryReps;

  /// No description provided for @milestoneCategoryVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get milestoneCategoryVolume;

  /// No description provided for @milestoneCategoryDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get milestoneCategoryDistance;

  /// No description provided for @milestoneCategoryCalories.
  ///
  /// In es, this message translates to:
  /// **'Calorías'**
  String get milestoneCategoryCalories;

  /// No description provided for @milestoneCategoryWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Entrenos'**
  String get milestoneCategoryWorkouts;

  /// No description provided for @milestoneTotal.
  ///
  /// In es, this message translates to:
  /// **'Total: {value}'**
  String milestoneTotal(String value);

  /// No description provided for @milestoneUnlockedCount.
  ///
  /// In es, this message translates to:
  /// **'{unlocked}/{total}'**
  String milestoneUnlockedCount(int unlocked, int total);

  /// No description provided for @milestoneNextTarget.
  ///
  /// In es, this message translates to:
  /// **'Siguiente meta: {target}'**
  String milestoneNextTarget(String target);

  /// No description provided for @milestoneDetailRemaining.
  ///
  /// In es, this message translates to:
  /// **'Faltan {remaining} para {target}'**
  String milestoneDetailRemaining(String remaining, String target);

  /// No description provided for @milestoneAllUnlocked.
  ///
  /// In es, this message translates to:
  /// **'¡Todas las medallas desbloqueadas!'**
  String get milestoneAllUnlocked;

  /// No description provided for @milestoneTierBronze.
  ///
  /// In es, this message translates to:
  /// **'Bronce'**
  String get milestoneTierBronze;

  /// No description provided for @milestoneTierSilver.
  ///
  /// In es, this message translates to:
  /// **'Plata'**
  String get milestoneTierSilver;

  /// No description provided for @milestoneTierGold.
  ///
  /// In es, this message translates to:
  /// **'Oro'**
  String get milestoneTierGold;

  /// No description provided for @milestoneTierPlatinum.
  ///
  /// In es, this message translates to:
  /// **'Platino'**
  String get milestoneTierPlatinum;

  /// No description provided for @milestoneTierDiamond.
  ///
  /// In es, this message translates to:
  /// **'Diamante'**
  String get milestoneTierDiamond;

  /// No description provided for @milestoneTierMaster.
  ///
  /// In es, this message translates to:
  /// **'Maestro'**
  String get milestoneTierMaster;

  /// No description provided for @milestoneTierGrandmaster.
  ///
  /// In es, this message translates to:
  /// **'Gran maestro'**
  String get milestoneTierGrandmaster;

  /// No description provided for @milestoneTierLegend.
  ///
  /// In es, this message translates to:
  /// **'Leyenda'**
  String get milestoneTierLegend;

  /// No description provided for @personalRecords.
  ///
  /// In es, this message translates to:
  /// **'Records personales'**
  String get personalRecords;

  /// No description provided for @all.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get all;

  /// No description provided for @noRecordsYet.
  ///
  /// In es, this message translates to:
  /// **'Completa entrenamientos para registrar PRs'**
  String get noRecordsYet;

  /// No description provided for @noRecordsForMuscle.
  ///
  /// In es, this message translates to:
  /// **'Sin records para {muscle}'**
  String noRecordsForMuscle(String muscle);

  /// No description provided for @oneRm.
  ///
  /// In es, this message translates to:
  /// **'1RM'**
  String get oneRm;

  /// No description provided for @exercisesTitle.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get exercisesTitle;

  /// No description provided for @searchExercises.
  ///
  /// In es, this message translates to:
  /// **'Buscar ejercicios…'**
  String get searchExercises;

  /// No description provided for @smartExerciseSearchLabel.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda inteligente'**
  String get smartExerciseSearchLabel;

  /// No description provided for @smartExerciseSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo: la parte de enfrente del hombro, con pesas'**
  String get smartExerciseSearchHint;

  /// No description provided for @smartExerciseSearching.
  ///
  /// In es, this message translates to:
  /// **'Buscando ejercicios…'**
  String get smartExerciseSearching;

  /// No description provided for @smartExerciseRecommendations.
  ///
  /// In es, this message translates to:
  /// **'Recomendaciones'**
  String get smartExerciseRecommendations;

  /// No description provided for @smartExerciseSearchEmpty.
  ///
  /// In es, this message translates to:
  /// **'No encontré ejercicios para esa descripción.'**
  String get smartExerciseSearchEmpty;

  /// No description provided for @exerciseCount.
  ///
  /// In es, this message translates to:
  /// **'{count} ejercicios'**
  String exerciseCount(int count);

  /// No description provided for @allCategories.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get allCategories;

  /// No description provided for @exerciseNotFound.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio no encontrado'**
  String get exerciseNotFound;

  /// No description provided for @exerciseDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio'**
  String get exerciseDetailTitle;

  /// No description provided for @instructions.
  ///
  /// In es, this message translates to:
  /// **'Instrucciones'**
  String get instructions;

  /// No description provided for @watchDemoVideo.
  ///
  /// In es, this message translates to:
  /// **'Ver video demostrativo'**
  String get watchDemoVideo;

  /// No description provided for @fitforgeCatalog.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio del catálogo FORGEN'**
  String get fitforgeCatalog;

  /// No description provided for @customExerciseTag.
  ///
  /// In es, this message translates to:
  /// **'Personalizado'**
  String get customExerciseTag;

  /// No description provided for @customExerciseAttribution.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio creado por ti en este dispositivo'**
  String get customExerciseAttribution;

  /// No description provided for @createCustomExercise.
  ///
  /// In es, this message translates to:
  /// **'Crear ejercicio personalizado'**
  String get createCustomExercise;

  /// No description provided for @myCustomExercises.
  ///
  /// In es, this message translates to:
  /// **'Mis ejercicios'**
  String get myCustomExercises;

  /// No description provided for @customExerciseName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del ejercicio'**
  String get customExerciseName;

  /// No description provided for @customExerciseMuscles.
  ///
  /// In es, this message translates to:
  /// **'Músculos trabajados'**
  String get customExerciseMuscles;

  /// No description provided for @customExercisePhoto.
  ///
  /// In es, this message translates to:
  /// **'Foto de la máquina (opcional)'**
  String get customExercisePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get chooseFromGallery;

  /// No description provided for @customExerciseSaved.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio personalizado guardado'**
  String get customExerciseSaved;

  /// No description provided for @customExerciseDeleted.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio personalizado eliminado'**
  String get customExerciseDeleted;

  /// No description provided for @deleteCustomExercise.
  ///
  /// In es, this message translates to:
  /// **'Eliminar ejercicio'**
  String get deleteCustomExercise;

  /// No description provided for @deleteCustomExerciseConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Eliminar este ejercicio personalizado? Las rutinas guardadas conservarán el nombre.'**
  String get deleteCustomExerciseConfirm;

  /// No description provided for @customExerciseNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para el ejercicio'**
  String get customExerciseNameRequired;

  /// No description provided for @customExerciseMusclesRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos un músculo'**
  String get customExerciseMusclesRequired;

  /// No description provided for @customExerciseLimitReached.
  ///
  /// In es, this message translates to:
  /// **'Límite de ejercicios personalizados alcanzado (100)'**
  String get customExerciseLimitReached;

  /// No description provided for @customExercisePerArmWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso por brazo'**
  String get customExercisePerArmWeight;

  /// No description provided for @customExercisePerArmWeightHint.
  ///
  /// In es, this message translates to:
  /// **'Registra el peso de cada mancuerna o lado. El volumen suma ambos brazos (×2).'**
  String get customExercisePerArmWeightHint;

  /// No description provided for @weightPerArm.
  ///
  /// In es, this message translates to:
  /// **'{unit} (por brazo)'**
  String weightPerArm(String unit);

  /// No description provided for @wgerAttribution.
  ///
  /// In es, this message translates to:
  /// **'Imágenes y videos de wger.de (CC-BY-SA)'**
  String get wgerAttribution;

  /// No description provided for @gymVisualAttribution.
  ///
  /// In es, this message translates to:
  /// **'Ilustraciones © Gym visual — gymvisual.com'**
  String get gymVisualAttribution;

  /// No description provided for @cloudCatalogSearching.
  ///
  /// In es, this message translates to:
  /// **'Buscando en catálogo extendido…'**
  String get cloudCatalogSearching;

  /// No description provided for @cloudCatalogSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe 2+ letras o elige un grupo muscular para ver más de 1100 ejercicios del catálogo extendido.'**
  String get cloudCatalogSearchHint;

  /// No description provided for @cloudCatalogLoadMore.
  ///
  /// In es, this message translates to:
  /// **'Cargar más'**
  String get cloudCatalogLoadMore;

  /// No description provided for @cloudCatalogSearchError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el catálogo extendido. Revisa tu conexión.'**
  String get cloudCatalogSearchError;

  /// No description provided for @loadingImage.
  ///
  /// In es, this message translates to:
  /// **'Cargando imagen…'**
  String get loadingImage;

  /// No description provided for @metricWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso'**
  String get metricWeight;

  /// No description provided for @metricBmi.
  ///
  /// In es, this message translates to:
  /// **'Índice de masa corporal'**
  String get metricBmi;

  /// No description provided for @metricBodyFat.
  ///
  /// In es, this message translates to:
  /// **'Grasa corporal'**
  String get metricBodyFat;

  /// No description provided for @metricSkeletalMuscle.
  ///
  /// In es, this message translates to:
  /// **'Músculo esquelético'**
  String get metricSkeletalMuscle;

  /// No description provided for @metricFatFreeMass.
  ///
  /// In es, this message translates to:
  /// **'Peso corporal sin grasa'**
  String get metricFatFreeMass;

  /// No description provided for @metricSubcutaneousFat.
  ///
  /// In es, this message translates to:
  /// **'Grasa subcutánea'**
  String get metricSubcutaneousFat;

  /// No description provided for @metricVisceralFat.
  ///
  /// In es, this message translates to:
  /// **'Grasa visceral'**
  String get metricVisceralFat;

  /// No description provided for @metricBodyWater.
  ///
  /// In es, this message translates to:
  /// **'Agua corporal'**
  String get metricBodyWater;

  /// No description provided for @metricMuscleMass.
  ///
  /// In es, this message translates to:
  /// **'Masa muscular'**
  String get metricMuscleMass;

  /// No description provided for @metricBoneMass.
  ///
  /// In es, this message translates to:
  /// **'Masa ósea'**
  String get metricBoneMass;

  /// No description provided for @metricProtein.
  ///
  /// In es, this message translates to:
  /// **'Proteína'**
  String get metricProtein;

  /// No description provided for @metricBmr.
  ///
  /// In es, this message translates to:
  /// **'Tasa metabólica basal'**
  String get metricBmr;

  /// No description provided for @metricCalculatedAutomatically.
  ///
  /// In es, this message translates to:
  /// **'Calculado automáticamente'**
  String get metricCalculatedAutomatically;

  /// No description provided for @bodyMetricColorLegendTitle.
  ///
  /// In es, this message translates to:
  /// **'Leyenda de colores'**
  String get bodyMetricColorLegendTitle;

  /// No description provided for @bodyMetricColorLegendNote.
  ///
  /// In es, this message translates to:
  /// **'Aplica a peso, IMC, grasa corporal y grasa subcutánea.'**
  String get bodyMetricColorLegendNote;

  /// No description provided for @bodyMetricHealthVeryLow.
  ///
  /// In es, this message translates to:
  /// **'Muy bajo'**
  String get bodyMetricHealthVeryLow;

  /// No description provided for @bodyMetricHealthLow.
  ///
  /// In es, this message translates to:
  /// **'Bajo'**
  String get bodyMetricHealthLow;

  /// No description provided for @bodyMetricHealthAppropriate.
  ///
  /// In es, this message translates to:
  /// **'Adecuado'**
  String get bodyMetricHealthAppropriate;

  /// No description provided for @bodyMetricHealthIdeal.
  ///
  /// In es, this message translates to:
  /// **'Ideal'**
  String get bodyMetricHealthIdeal;

  /// No description provided for @bodyMetricHealthHigh.
  ///
  /// In es, this message translates to:
  /// **'Alto'**
  String get bodyMetricHealthHigh;

  /// No description provided for @bodyMetricHealthVeryBad.
  ///
  /// In es, this message translates to:
  /// **'Muy alto'**
  String get bodyMetricHealthVeryBad;

  /// No description provided for @metricMetabolicAge.
  ///
  /// In es, this message translates to:
  /// **'Edad metabólica'**
  String get metricMetabolicAge;

  /// No description provided for @muscleChest.
  ///
  /// In es, this message translates to:
  /// **'Pecho'**
  String get muscleChest;

  /// No description provided for @muscleBack.
  ///
  /// In es, this message translates to:
  /// **'Espalda'**
  String get muscleBack;

  /// No description provided for @muscleShoulders.
  ///
  /// In es, this message translates to:
  /// **'Hombros'**
  String get muscleShoulders;

  /// No description provided for @muscleBiceps.
  ///
  /// In es, this message translates to:
  /// **'Bíceps'**
  String get muscleBiceps;

  /// No description provided for @muscleTriceps.
  ///
  /// In es, this message translates to:
  /// **'Tríceps'**
  String get muscleTriceps;

  /// No description provided for @muscleLegs.
  ///
  /// In es, this message translates to:
  /// **'Piernas'**
  String get muscleLegs;

  /// No description provided for @muscleGlutes.
  ///
  /// In es, this message translates to:
  /// **'Glúteos'**
  String get muscleGlutes;

  /// No description provided for @muscleAbs.
  ///
  /// In es, this message translates to:
  /// **'Abdominales'**
  String get muscleAbs;

  /// No description provided for @muscleForearms.
  ///
  /// In es, this message translates to:
  /// **'Antebrazos'**
  String get muscleForearms;

  /// No description provided for @muscleCardio.
  ///
  /// In es, this message translates to:
  /// **'Cardio'**
  String get muscleCardio;

  /// No description provided for @muscleCalves.
  ///
  /// In es, this message translates to:
  /// **'Pantorrillas'**
  String get muscleCalves;

  /// No description provided for @workoutTitle.
  ///
  /// In es, this message translates to:
  /// **'Entreno'**
  String get workoutTitle;

  /// No description provided for @routinesTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas'**
  String get routinesTitle;

  /// No description provided for @loginTitle.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get loginTitle;

  /// No description provided for @socialTitle.
  ///
  /// In es, this message translates to:
  /// **'Social'**
  String get socialTitle;

  /// No description provided for @socialHeroTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu círculo'**
  String get socialHeroTitle;

  /// No description provided for @socialHeroSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenad juntos, subid de nivel'**
  String get socialHeroSubtitle;

  /// No description provided for @socialHeroFriends.
  ///
  /// In es, this message translates to:
  /// **'{count} amigos'**
  String socialHeroFriends(int count);

  /// No description provided for @socialHeroPending.
  ///
  /// In es, this message translates to:
  /// **'{count} pendientes'**
  String socialHeroPending(int count);

  /// No description provided for @socialHeroRank.
  ///
  /// In es, this message translates to:
  /// **'#{rank} entre amigos'**
  String socialHeroRank(int rank);

  /// No description provided for @socialHeroRankGlobal.
  ///
  /// In es, this message translates to:
  /// **'#{rank} global'**
  String socialHeroRankGlobal(int rank);

  /// No description provided for @socialHeroNoRank.
  ///
  /// In es, this message translates to:
  /// **'Compite con tus amigos'**
  String get socialHeroNoRank;

  /// No description provided for @socialTabFriends.
  ///
  /// In es, this message translates to:
  /// **'Amigos'**
  String get socialTabFriends;

  /// No description provided for @socialTabFeed.
  ///
  /// In es, this message translates to:
  /// **'Feed'**
  String get socialTabFeed;

  /// No description provided for @socialTabLeaderboards.
  ///
  /// In es, this message translates to:
  /// **'Clasificaciones'**
  String get socialTabLeaderboards;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu feed está vacío'**
  String get feedEmptyTitle;

  /// No description provided for @feedEmptySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuando tú o tus amigos entrenen, suban de nivel, desbloqueen medallas o publiquen novedades, lo verás aquí. Las publicaciones duran una semana.'**
  String get feedEmptySubtitle;

  /// No description provided for @feedExpiryHint.
  ///
  /// In es, this message translates to:
  /// **'Solo se muestran publicaciones de la última semana.'**
  String get feedExpiryHint;

  /// No description provided for @feedLongPressToReact.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsado una publicación para reaccionar.'**
  String get feedLongPressToReact;

  /// No description provided for @feedUserPost.
  ///
  /// In es, this message translates to:
  /// **'{name}: {text}'**
  String feedUserPost(String name, String text);

  /// No description provided for @feedUserPostSelf.
  ///
  /// In es, this message translates to:
  /// **'{text}'**
  String feedUserPostSelf(String text);

  /// No description provided for @feedUserPostMedia.
  ///
  /// In es, this message translates to:
  /// **'{name} compartió una publicación'**
  String feedUserPostMedia(String name);

  /// No description provided for @feedUserPostMediaSelf.
  ///
  /// In es, this message translates to:
  /// **'Compartiste una publicación'**
  String get feedUserPostMediaSelf;

  /// No description provided for @feedComposeTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva publicación'**
  String get feedComposeTitle;

  /// No description provided for @feedComposePublish.
  ///
  /// In es, this message translates to:
  /// **'Publicar'**
  String get feedComposePublish;

  /// No description provided for @feedComposePublished.
  ///
  /// In es, this message translates to:
  /// **'Publicado en tu feed'**
  String get feedComposePublished;

  /// No description provided for @feedComposeFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo publicar: {error}'**
  String feedComposeFailed(String error);

  /// No description provided for @feedComposeEmpty.
  ///
  /// In es, this message translates to:
  /// **'Añade texto, una foto o un PR reciente'**
  String get feedComposeEmpty;

  /// No description provided for @feedComposeTextTooLong.
  ///
  /// In es, this message translates to:
  /// **'El texto debe tener 500 caracteres o menos'**
  String get feedComposeTextTooLong;

  /// No description provided for @feedComposeImageTooLarge.
  ///
  /// In es, this message translates to:
  /// **'La imagen sigue siendo demasiado grande tras comprimirla'**
  String get feedComposeImageTooLarge;

  /// No description provided for @feedComposeAddPhoto.
  ///
  /// In es, this message translates to:
  /// **'Elegir foto'**
  String get feedComposeAddPhoto;

  /// No description provided for @feedComposeTakePhoto.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get feedComposeTakePhoto;

  /// No description provided for @feedComposeAttachPr.
  ///
  /// In es, this message translates to:
  /// **'Adjuntar PR reciente'**
  String get feedComposeAttachPr;

  /// No description provided for @feedComposeNoPrs.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes récords personales registrados'**
  String get feedComposeNoPrs;

  /// No description provided for @feedComposeNoRecentPrs.
  ///
  /// In es, this message translates to:
  /// **'No hay PRs de los últimos 30 días'**
  String get feedComposeNoRecentPrs;

  /// No description provided for @feedComposeCompressionHint.
  ///
  /// In es, this message translates to:
  /// **'Las fotos se comprimen antes de subirlas para ahorrar almacenamiento.'**
  String get feedComposeCompressionHint;

  /// No description provided for @feedPostDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Publicación'**
  String get feedPostDetailTitle;

  /// No description provided for @feedPostNotFound.
  ///
  /// In es, this message translates to:
  /// **'Esta publicación ya no está disponible.'**
  String get feedPostNotFound;

  /// No description provided for @feedCommentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Comentarios ({count})'**
  String feedCommentsTitle(int count);

  /// No description provided for @feedCommentsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin comentarios aún. ¡Sé el primero!'**
  String get feedCommentsEmpty;

  /// No description provided for @feedCommentHint.
  ///
  /// In es, this message translates to:
  /// **'Escribe un comentario…'**
  String get feedCommentHint;

  /// No description provided for @feedCommentFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo comentar: {error}'**
  String feedCommentFailed(String error);

  /// No description provided for @feedCommentCount.
  ///
  /// In es, this message translates to:
  /// **'{count} comentarios'**
  String feedCommentCount(int count);

  /// No description provided for @feedCommentsUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Los comentarios no están disponibles en publicaciones antiguas.'**
  String get feedCommentsUnavailable;

  /// No description provided for @feedTapToComment.
  ///
  /// In es, this message translates to:
  /// **'Toca una publicación para ver comentarios.'**
  String get feedTapToComment;

  /// No description provided for @feedLongPressCommentToReact.
  ///
  /// In es, this message translates to:
  /// **'Mantén pulsado un comentario para reaccionar.'**
  String get feedLongPressCommentToReact;

  /// No description provided for @feedDeletePostTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar publicación'**
  String get feedDeletePostTitle;

  /// No description provided for @feedDeletePostBody.
  ///
  /// In es, this message translates to:
  /// **'Esta publicación se quitará del feed de todos.'**
  String get feedDeletePostBody;

  /// No description provided for @feedPostDeleted.
  ///
  /// In es, this message translates to:
  /// **'Publicación eliminada'**
  String get feedPostDeleted;

  /// No description provided for @feedDeleteCommentTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar comentario'**
  String get feedDeleteCommentTitle;

  /// No description provided for @feedDeleteCommentBody.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar este comentario permanentemente?'**
  String get feedDeleteCommentBody;

  /// No description provided for @feedCommentDeleted.
  ///
  /// In es, this message translates to:
  /// **'Comentario eliminado'**
  String get feedCommentDeleted;

  /// No description provided for @feedMilestoneUnlock.
  ///
  /// In es, this message translates to:
  /// **'{name} desbloqueó medalla {category} — {tier}'**
  String feedMilestoneUnlock(String name, String category, String tier);

  /// No description provided for @feedLevelUp.
  ///
  /// In es, this message translates to:
  /// **'{name} subió al nivel {level}'**
  String feedLevelUp(String name, int level);

  /// No description provided for @feedPrUnlock.
  ///
  /// In es, this message translates to:
  /// **'{name} batió un récord en {exercise}: {value}'**
  String feedPrUnlock(String name, String exercise, String value);

  /// No description provided for @feedPrUnlockSelf.
  ///
  /// In es, this message translates to:
  /// **'Batiste un récord en {exercise}: {value}'**
  String feedPrUnlockSelf(String exercise, String value);

  /// No description provided for @feedMilestoneUnlockSelf.
  ///
  /// In es, this message translates to:
  /// **'Desbloqueaste la medalla {category} — {tier}'**
  String feedMilestoneUnlockSelf(String category, String tier);

  /// No description provided for @feedLevelUpSelf.
  ///
  /// In es, this message translates to:
  /// **'Subiste al nivel {level}'**
  String feedLevelUpSelf(int level);

  /// No description provided for @feedWorkoutCompletedSelf.
  ///
  /// In es, this message translates to:
  /// **'Completaste \"{workout}\"'**
  String feedWorkoutCompletedSelf(String workout);

  /// No description provided for @feedSharePrTitle.
  ///
  /// In es, this message translates to:
  /// **'Compartir en el feed'**
  String get feedSharePrTitle;

  /// No description provided for @feedSharePrSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige qué récords quieren ver tus amigos. Se publican al cerrar.'**
  String get feedSharePrSubtitle;

  /// No description provided for @feedPrShared.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 récord compartido en el feed de tus amigos} other{{count} récords compartidos en el feed de tus amigos}}'**
  String feedPrShared(int count);

  /// No description provided for @feedPrShareFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo compartir en el feed. Inténtalo de nuevo.'**
  String get feedPrShareFailed;

  /// No description provided for @leaderboardLoadMore.
  ///
  /// In es, this message translates to:
  /// **'Ver más'**
  String get leaderboardLoadMore;

  /// No description provided for @leaderboardsTitle.
  ///
  /// In es, this message translates to:
  /// **'Clasificaciones'**
  String get leaderboardsTitle;

  /// No description provided for @leaderboardScopeFriends.
  ///
  /// In es, this message translates to:
  /// **'Amigos'**
  String get leaderboardScopeFriends;

  /// No description provided for @leaderboardScopeGlobal.
  ///
  /// In es, this message translates to:
  /// **'Global'**
  String get leaderboardScopeGlobal;

  /// No description provided for @leaderboardMetricLevel.
  ///
  /// In es, this message translates to:
  /// **'Nivel'**
  String get leaderboardMetricLevel;

  /// No description provided for @leaderboardEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay datos en este ranking.'**
  String get leaderboardEmpty;

  /// No description provided for @leaderboardYourPosition.
  ///
  /// In es, this message translates to:
  /// **'Tu posición'**
  String get leaderboardYourPosition;

  /// No description provided for @leaderboardPeriodWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get leaderboardPeriodWeek;

  /// No description provided for @leaderboardPeriodMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get leaderboardPeriodMonth;

  /// No description provided for @leaderboardPeriodAll.
  ///
  /// In es, this message translates to:
  /// **'Histórico'**
  String get leaderboardPeriodAll;

  /// No description provided for @leaderboardPeriodXp.
  ///
  /// In es, this message translates to:
  /// **'{xp} XP'**
  String leaderboardPeriodXp(int xp);

  /// No description provided for @rankYou.
  ///
  /// In es, this message translates to:
  /// **'{name} (tú)'**
  String rankYou(String name);

  /// No description provided for @loginTagline.
  ///
  /// In es, this message translates to:
  /// **'Forja tu mejor versión'**
  String get loginTagline;

  /// No description provided for @createAccount.
  ///
  /// In es, this message translates to:
  /// **'Crear cuenta'**
  String get createAccount;

  /// No description provided for @signIn.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get signIn;

  /// No description provided for @name.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get name;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In es, this message translates to:
  /// **'Las contraseñas no coinciden'**
  String get passwordsDoNotMatch;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige una contraseña segura para tu cuenta de FORGEN.'**
  String get resetPasswordSubtitle;

  /// No description provided for @newPassword.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get newPassword;

  /// No description provided for @resetPasswordAction.
  ///
  /// In es, this message translates to:
  /// **'Actualizar contraseña'**
  String get resetPasswordAction;

  /// No description provided for @resetPasswordSuccess.
  ///
  /// In es, this message translates to:
  /// **'Contraseña actualizada correctamente'**
  String get resetPasswordSuccess;

  /// No description provided for @resetPasswordFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar la contraseña. Pide un enlace nuevo e inténtalo otra vez.'**
  String get resetPasswordFailed;

  /// No description provided for @resetPasswordTooShort.
  ///
  /// In es, this message translates to:
  /// **'La contraseña debe tener al menos 6 caracteres'**
  String get resetPasswordTooShort;

  /// No description provided for @enter.
  ///
  /// In es, this message translates to:
  /// **'Entrar'**
  String get enter;

  /// No description provided for @continueWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Google'**
  String get continueWithGoogle;

  /// No description provided for @orContinueWith.
  ///
  /// In es, this message translates to:
  /// **'o continúa con'**
  String get orContinueWith;

  /// No description provided for @googleSignInCancelled.
  ///
  /// In es, this message translates to:
  /// **'Inicio de sesión con Google cancelado'**
  String get googleSignInCancelled;

  /// No description provided for @googleSignInFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo iniciar sesión con Google. Inténtalo de nuevo.'**
  String get googleSignInFailed;

  /// No description provided for @continueWithApple.
  ///
  /// In es, this message translates to:
  /// **'Continuar con Apple'**
  String get continueWithApple;

  /// No description provided for @appleSignInCancelled.
  ///
  /// In es, this message translates to:
  /// **'Inicio de sesión con Apple cancelado'**
  String get appleSignInCancelled;

  /// No description provided for @appleSignInFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo iniciar sesión con Apple. Inténtalo de nuevo.'**
  String get appleSignInFailed;

  /// No description provided for @forgotPassword.
  ///
  /// In es, this message translates to:
  /// **'¿Olvidaste tu contraseña?'**
  String get forgotPassword;

  /// No description provided for @completeSecurityVerification.
  ///
  /// In es, this message translates to:
  /// **'Completa la verificación de seguridad'**
  String get completeSecurityVerification;

  /// No description provided for @turnstileRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get turnstileRetry;

  /// No description provided for @authError.
  ///
  /// In es, this message translates to:
  /// **'Error de autenticación. Revisa tus datos e inténtalo de nuevo.'**
  String get authError;

  /// No description provided for @enterEmailFirst.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu email primero'**
  String get enterEmailFirst;

  /// No description provided for @passwordResetSent.
  ///
  /// In es, this message translates to:
  /// **'Te enviamos un enlace para restablecer la contraseña'**
  String get passwordResetSent;

  /// No description provided for @passwordResetFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar el email de recuperación'**
  String get passwordResetFailed;

  /// No description provided for @haveAccountSignIn.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta? Inicia sesión'**
  String get haveAccountSignIn;

  /// No description provided for @noAccountSignUp.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta? Regístrate'**
  String get noAccountSignUp;

  /// No description provided for @history.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get history;

  /// No description provided for @noWorkoutsYet.
  ///
  /// In es, this message translates to:
  /// **'Sin entrenamientos aún. ¡Empieza hoy!'**
  String get noWorkoutsYet;

  /// No description provided for @startToday.
  ///
  /// In es, this message translates to:
  /// **'Sin entrenamientos aún. ¡Empieza hoy!'**
  String get startToday;

  /// No description provided for @viewFullHistory.
  ///
  /// In es, this message translates to:
  /// **'Ver historial completo'**
  String get viewFullHistory;

  /// No description provided for @activeWorkout.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento en curso'**
  String get activeWorkout;

  /// No description provided for @streakLabel.
  ///
  /// In es, this message translates to:
  /// **'Racha'**
  String get streakLabel;

  /// No description provided for @streakWeekly.
  ///
  /// In es, this message translates to:
  /// **'Racha (≥4/sem)'**
  String get streakWeekly;

  /// No description provided for @streakWeeksSubtitle.
  ///
  /// In es, this message translates to:
  /// **'semanas de racha (≥4/sem)'**
  String get streakWeeksSubtitle;

  /// No description provided for @thisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get thisWeek;

  /// No description provided for @weeklyWorkoutsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'de {goal} entrenamientos esta semana'**
  String weeklyWorkoutsSubtitle(int goal);

  /// No description provided for @trainHeroReadyTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Listo para entrenar?'**
  String get trainHeroReadyTitle;

  /// No description provided for @trainHeroGoalMetTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Meta semanal cumplida!'**
  String get trainHeroGoalMetTitle;

  /// No description provided for @trainHeroStreakWeeks.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{¡Racha de 1 semana!} other{¡Racha de {count} semanas!}}'**
  String trainHeroStreakWeeks(int count);

  /// No description provided for @trainWorkoutsRemaining.
  ///
  /// In es, this message translates to:
  /// **'{remaining, plural, =1{Te falta 1 entreno esta semana} other{Te faltan {remaining} entrenos esta semana}}'**
  String trainWorkoutsRemaining(int remaining);

  /// No description provided for @trainWeeklyProgress.
  ///
  /// In es, this message translates to:
  /// **'{current} de {goal} esta semana'**
  String trainWeeklyProgress(int current, int goal);

  /// No description provided for @trainSuggestedTitle.
  ///
  /// In es, this message translates to:
  /// **'Siguiente entreno sugerido'**
  String get trainSuggestedTitle;

  /// No description provided for @trainSuggestedLastRoutine.
  ///
  /// In es, this message translates to:
  /// **'Retoma tu última rutina'**
  String get trainSuggestedLastRoutine;

  /// No description provided for @trainSuggestedRecovery.
  ///
  /// In es, this message translates to:
  /// **'Músculos listos para esta sesión'**
  String get trainSuggestedRecovery;

  /// No description provided for @trainSuggestedDefault.
  ///
  /// In es, this message translates to:
  /// **'Un buen punto de partida'**
  String get trainSuggestedDefault;

  /// No description provided for @trainStartSuggested.
  ///
  /// In es, this message translates to:
  /// **'Empezar entreno'**
  String get trainStartSuggested;

  /// No description provided for @recoveryViewDetail.
  ///
  /// In es, this message translates to:
  /// **'Ver detalle'**
  String get recoveryViewDetail;

  /// No description provided for @recoveryTopFatigued.
  ///
  /// In es, this message translates to:
  /// **'Más fatigados'**
  String get recoveryTopFatigued;

  /// No description provided for @recoveryDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Recuperación muscular'**
  String get recoveryDetailTitle;

  /// No description provided for @trainRecentWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Recientes'**
  String get trainRecentWorkouts;

  /// No description provided for @trainSwipeRepeat.
  ///
  /// In es, this message translates to:
  /// **'Repetir'**
  String get trainSwipeRepeat;

  /// No description provided for @trainVolumePr.
  ///
  /// In es, this message translates to:
  /// **'Mejor volumen'**
  String get trainVolumePr;

  /// No description provided for @startWorkout.
  ///
  /// In es, this message translates to:
  /// **'Iniciar entrenamiento'**
  String get startWorkout;

  /// No description provided for @startingWorkout.
  ///
  /// In es, this message translates to:
  /// **'Iniciando entrenamiento…'**
  String get startingWorkout;

  /// No description provided for @logPastWorkout.
  ///
  /// In es, this message translates to:
  /// **'Registrar después'**
  String get logPastWorkout;

  /// No description provided for @logPastWorkoutSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Series y duración de un entreno ya hecho'**
  String get logPastWorkoutSubtitle;

  /// No description provided for @logPastWorkoutTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar entreno'**
  String get logPastWorkoutTitle;

  /// No description provided for @logPastFreeWorkout.
  ///
  /// In es, this message translates to:
  /// **'Entreno libre (pasado)'**
  String get logPastFreeWorkout;

  /// No description provided for @logPastDurationLabel.
  ///
  /// In es, this message translates to:
  /// **'Duración (min)'**
  String get logPastDurationLabel;

  /// No description provided for @logPastDateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get logPastDateLabel;

  /// No description provided for @logPastSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar entreno'**
  String get logPastSave;

  /// No description provided for @logPastNeedCompletedSets.
  ///
  /// In es, this message translates to:
  /// **'Marca al menos una serie como completada'**
  String get logPastNeedCompletedSets;

  /// No description provided for @logPastDurationInvalid.
  ///
  /// In es, this message translates to:
  /// **'La duración debe estar entre {min} y {max} min'**
  String logPastDurationInvalid(int min, int max);

  /// No description provided for @logPastActiveWorkoutExists.
  ///
  /// In es, this message translates to:
  /// **'Finaliza el entreno en curso antes de registrar uno pasado'**
  String get logPastActiveWorkoutExists;

  /// No description provided for @logPastSaveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar: {message}'**
  String logPastSaveFailed(String message);

  /// No description provided for @logPastSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando entreno…'**
  String get logPastSaving;

  /// No description provided for @logPastAddSet.
  ///
  /// In es, this message translates to:
  /// **'Añadir serie'**
  String get logPastAddSet;

  /// No description provided for @logPastMarkAllDone.
  ///
  /// In es, this message translates to:
  /// **'Marcar toda la rutina como hecha'**
  String get logPastMarkAllDone;

  /// No description provided for @logPastNoGymRoutines.
  ///
  /// In es, this message translates to:
  /// **'No hay rutinas de gym para registrar'**
  String get logPastNoGymRoutines;

  /// No description provided for @startWorkoutError.
  ///
  /// In es, this message translates to:
  /// **'Error al iniciar entrenamiento: {message}'**
  String startWorkoutError(String message);

  /// No description provided for @freeWorkout.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento libre'**
  String get freeWorkout;

  /// No description provided for @loadingRoutines.
  ///
  /// In es, this message translates to:
  /// **'Cargando rutinas...'**
  String get loadingRoutines;

  /// No description provided for @exercisesInRoutine.
  ///
  /// In es, this message translates to:
  /// **'{count} ejercicios'**
  String exercisesInRoutine(int count);

  /// No description provided for @noWorkoutsRegistered.
  ///
  /// In es, this message translates to:
  /// **'Sin entrenamientos registrados'**
  String get noWorkoutsRegistered;

  /// No description provided for @workoutSummaryNotFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontró ese entreno.'**
  String get workoutSummaryNotFound;

  /// No description provided for @loadingWorkoutSummary.
  ///
  /// In es, this message translates to:
  /// **'Cargando resumen del entreno…'**
  String get loadingWorkoutSummary;

  /// No description provided for @shareImageFallback.
  ///
  /// In es, this message translates to:
  /// **'No se pudo generar la imagen.'**
  String get shareImageFallback;

  /// No description provided for @shareStoryNewRecords.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 récord nuevo} other{{count} récords nuevos}}'**
  String shareStoryNewRecords(int count);

  /// No description provided for @shareStoryStations.
  ///
  /// In es, this message translates to:
  /// **'Estaciones'**
  String get shareStoryStations;

  /// No description provided for @shareStoryExerciseCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 ejercicio} other{{count} ejercicios}}'**
  String shareStoryExerciseCount(int count);

  /// No description provided for @summaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get summaryTitle;

  /// No description provided for @workoutFinishPhotoSkip.
  ///
  /// In es, this message translates to:
  /// **'Omitir'**
  String get workoutFinishPhotoSkip;

  /// No description provided for @workoutFinishPhotoCapture.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get workoutFinishPhotoCapture;

  /// No description provided for @workoutFinishPhotoGallery.
  ///
  /// In es, this message translates to:
  /// **'Elegir de la galería'**
  String get workoutFinishPhotoGallery;

  /// No description provided for @workoutFinishPhotoSwitchCamera.
  ///
  /// In es, this message translates to:
  /// **'Cambiar cámara'**
  String get workoutFinishPhotoSwitchCamera;

  /// No description provided for @workoutFinishPhotoRetake.
  ///
  /// In es, this message translates to:
  /// **'Repetir'**
  String get workoutFinishPhotoRetake;

  /// No description provided for @workoutFinishPhotoUse.
  ///
  /// In es, this message translates to:
  /// **'Usar foto'**
  String get workoutFinishPhotoUse;

  /// No description provided for @workoutFinishPhotoUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la cámara. Puedes elegir una foto de la galería u omitirla.'**
  String get workoutFinishPhotoUnavailable;

  /// No description provided for @summaryWorkoutComplete.
  ///
  /// In es, this message translates to:
  /// **'¡Entreno completado!'**
  String get summaryWorkoutComplete;

  /// No description provided for @summaryVolumeUp.
  ///
  /// In es, this message translates to:
  /// **'+{percent}% volumen vs última vez'**
  String summaryVolumeUp(String percent);

  /// No description provided for @summaryMusclesTrained.
  ///
  /// In es, this message translates to:
  /// **'Músculos trabajados'**
  String get summaryMusclesTrained;

  /// No description provided for @summaryPersonalRecords.
  ///
  /// In es, this message translates to:
  /// **'Récords personales nuevos'**
  String get summaryPersonalRecords;

  /// No description provided for @summaryPersonalRecordBadge.
  ///
  /// In es, this message translates to:
  /// **'PR'**
  String get summaryPersonalRecordBadge;

  /// No description provided for @summaryExerciseImproved.
  ///
  /// In es, this message translates to:
  /// **'Mejor que la última vez'**
  String get summaryExerciseImproved;

  /// No description provided for @summaryUpdateRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualizar rutina'**
  String get summaryUpdateRoutineTitle;

  /// No description provided for @summaryUpdateRoutineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'La rutina \"{name}\" quedará como este entrenamiento: se cambian, se agregan o se quitan ejercicios. Pesos, series y reps de los que siguen se conservan.'**
  String summaryUpdateRoutineSubtitle(String name);

  /// No description provided for @summaryUpdateRoutineCheckbox.
  ///
  /// In es, this message translates to:
  /// **'Actualizar los ejercicios de mi rutina'**
  String get summaryUpdateRoutineCheckbox;

  /// No description provided for @summaryRoutineStructureUnchanged.
  ///
  /// In es, this message translates to:
  /// **'La rutina ya coincide con este entrenamiento. Pesos, series y reps ya quedan para la próxima vez.'**
  String get summaryRoutineStructureUnchanged;

  /// No description provided for @summaryCreateRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar como rutina'**
  String get summaryCreateRoutineTitle;

  /// No description provided for @summaryCreateRoutineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Convierte este entreno libre en una rutina reutilizable.'**
  String get summaryCreateRoutineSubtitle;

  /// No description provided for @summaryCreateRoutineCheckbox.
  ///
  /// In es, this message translates to:
  /// **'Crear rutina de este entrenamiento'**
  String get summaryCreateRoutineCheckbox;

  /// No description provided for @summaryRoutineUpdated.
  ///
  /// In es, this message translates to:
  /// **'Rutina \"{name}\" actualizada.'**
  String summaryRoutineUpdated(String name);

  /// No description provided for @summaryRoutineCreated.
  ///
  /// In es, this message translates to:
  /// **'Rutina creada. Puedes ajustarla en el editor.'**
  String get summaryRoutineCreated;

  /// No description provided for @summaryRoutineFromWorkoutName.
  ///
  /// In es, this message translates to:
  /// **'{name} (rutina)'**
  String summaryRoutineFromWorkoutName(String name);

  /// No description provided for @duplicate.
  ///
  /// In es, this message translates to:
  /// **'Duplicar'**
  String get duplicate;

  /// No description provided for @routineDuplicateName.
  ///
  /// In es, this message translates to:
  /// **'{name} (copia)'**
  String routineDuplicateName(String name);

  /// No description provided for @vsLastTime.
  ///
  /// In es, this message translates to:
  /// **'vs última vez ({name})'**
  String vsLastTime(String name);

  /// No description provided for @exercisesCompleted.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios realizados'**
  String get exercisesCompleted;

  /// No description provided for @setsReps.
  ///
  /// In es, this message translates to:
  /// **'{sets} series · {reps} reps'**
  String setsReps(int sets, int reps);

  /// No description provided for @best.
  ///
  /// In es, this message translates to:
  /// **'mejor: {value}'**
  String best(String value);

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get today;

  /// No description provided for @before.
  ///
  /// In es, this message translates to:
  /// **'Antes'**
  String get before;

  /// No description provided for @recordLabel.
  ///
  /// In es, this message translates to:
  /// **'Récord: {name}'**
  String recordLabel(String name);

  /// No description provided for @durationMinutesExercises.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min · {count} ejercicios'**
  String durationMinutesExercises(int minutes, int count);

  /// No description provided for @caloriesBurned.
  ///
  /// In es, this message translates to:
  /// **'Calorías'**
  String get caloriesBurned;

  /// No description provided for @caloriesKcal.
  ///
  /// In es, this message translates to:
  /// **'{value} kcal'**
  String caloriesKcal(int value);

  /// No description provided for @caloriesEstimateNote.
  ///
  /// In es, this message translates to:
  /// **'Calorías activas estimadas. Se descuenta el gasto en reposo.'**
  String get caloriesEstimateNote;

  /// No description provided for @caloriesEstimateDefaultWeight.
  ///
  /// In es, this message translates to:
  /// **'Estimación con peso de referencia (70 kg). Añade tu peso en el perfil para mayor precisión.'**
  String get caloriesEstimateDefaultWeight;

  /// No description provided for @energyConfidenceLow.
  ///
  /// In es, this message translates to:
  /// **'Confianza baja'**
  String get energyConfidenceLow;

  /// No description provided for @energyConfidenceMedium.
  ///
  /// In es, this message translates to:
  /// **'Confianza media'**
  String get energyConfidenceMedium;

  /// No description provided for @energyConfidenceHigh.
  ///
  /// In es, this message translates to:
  /// **'Confianza alta'**
  String get energyConfidenceHigh;

  /// No description provided for @training.
  ///
  /// In es, this message translates to:
  /// **'Entrenando'**
  String get training;

  /// No description provided for @finish.
  ///
  /// In es, this message translates to:
  /// **'Finalizar'**
  String get finish;

  /// No description provided for @cancelWorkout.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancelWorkout;

  /// No description provided for @cancelWorkoutTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar entrenamiento?'**
  String get cancelWorkoutTitle;

  /// No description provided for @cancelWorkoutMessage.
  ///
  /// In es, this message translates to:
  /// **'Se eliminará este entrenamiento y no aparecerá en tu historial. No se puede deshacer.'**
  String get cancelWorkoutMessage;

  /// No description provided for @cancelWorkoutConfirm.
  ///
  /// In es, this message translates to:
  /// **'Cancelar entrenamiento'**
  String get cancelWorkoutConfirm;

  /// No description provided for @cancelWorkoutBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get cancelWorkoutBack;

  /// No description provided for @workoutCancelled.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento cancelado'**
  String get workoutCancelled;

  /// No description provided for @cancelWorkoutFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cancelar el entrenamiento: {message}'**
  String cancelWorkoutFailed(String message);

  /// No description provided for @leaveActiveWorkoutTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir del entrenamiento?'**
  String get leaveActiveWorkoutTitle;

  /// No description provided for @leaveActiveWorkoutMessage.
  ///
  /// In es, this message translates to:
  /// **'Tu progreso se guarda. Puedes volver a entrar desde Entrenar.'**
  String get leaveActiveWorkoutMessage;

  /// No description provided for @leaveActiveWorkoutConfirm.
  ///
  /// In es, this message translates to:
  /// **'Salir'**
  String get leaveActiveWorkoutConfirm;

  /// No description provided for @viewList.
  ///
  /// In es, this message translates to:
  /// **'Ver lista'**
  String get viewList;

  /// No description provided for @backToMenu.
  ///
  /// In es, this message translates to:
  /// **'Menú'**
  String get backToMenu;

  /// No description provided for @exerciseList.
  ///
  /// In es, this message translates to:
  /// **'Lista de ejercicios'**
  String get exerciseList;

  /// No description provided for @noActiveWorkout.
  ///
  /// In es, this message translates to:
  /// **'No hay entrenamiento activo'**
  String get noActiveWorkout;

  /// No description provided for @addSet.
  ///
  /// In es, this message translates to:
  /// **'Añadir serie'**
  String get addSet;

  /// No description provided for @previous.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @endTraining.
  ///
  /// In es, this message translates to:
  /// **'Finalizar entreno'**
  String get endTraining;

  /// No description provided for @confirmEndTrainingMessage.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro quieres dar por finalizado este entreno?'**
  String get confirmEndTrainingMessage;

  /// No description provided for @exerciseProgress.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio {current} de {total}'**
  String exerciseProgress(int current, int total);

  /// No description provided for @exerciseAdded.
  ///
  /// In es, this message translates to:
  /// **'{name} añadido'**
  String exerciseAdded(String name);

  /// No description provided for @addingExercise.
  ///
  /// In es, this message translates to:
  /// **'Añadiendo ejercicio…'**
  String get addingExercise;

  /// No description provided for @exerciseRemoved.
  ///
  /// In es, this message translates to:
  /// **'Ejercicio eliminado'**
  String get exerciseRemoved;

  /// No description provided for @exerciseDeleteFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar: {message}'**
  String exerciseDeleteFailed(String message);

  /// No description provided for @changedTo.
  ///
  /// In es, this message translates to:
  /// **'Cambiado a {name}'**
  String changedTo(String name);

  /// No description provided for @finishFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo finalizar: {message}'**
  String finishFailed(String message);

  /// No description provided for @workoutIdlePaused.
  ///
  /// In es, this message translates to:
  /// **'Cronómetro en pausa: hace rato que no marcas series.'**
  String get workoutIdlePaused;

  /// No description provided for @workoutIdleResume.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get workoutIdleResume;

  /// No description provided for @workoutDurationTrimmed.
  ///
  /// In es, this message translates to:
  /// **'Ajustamos el tiempo a {minutes} min porque el cronómetro siguió en marcha sin series.'**
  String workoutDurationTrimmed(int minutes);

  /// No description provided for @weightRequired.
  ///
  /// In es, this message translates to:
  /// **'Indica el peso antes de marcar la serie como hecha'**
  String get weightRequired;

  /// No description provided for @weightAdditionalSuffix.
  ///
  /// In es, this message translates to:
  /// **'(+ adicional)'**
  String get weightAdditionalSuffix;

  /// No description provided for @weightPerArmSuffix.
  ///
  /// In es, this message translates to:
  /// **'(por brazo)'**
  String get weightPerArmSuffix;

  /// No description provided for @weightPerLegSuffix.
  ///
  /// In es, this message translates to:
  /// **'(por pierna)'**
  String get weightPerLegSuffix;

  /// No description provided for @loadModePerArm.
  ///
  /// In es, this message translates to:
  /// **'Por brazo'**
  String get loadModePerArm;

  /// No description provided for @loadModePerLeg.
  ///
  /// In es, this message translates to:
  /// **'Por pierna'**
  String get loadModePerLeg;

  /// No description provided for @loadModeCombinedLeg.
  ///
  /// In es, this message translates to:
  /// **'Ambas piernas'**
  String get loadModeCombinedLeg;

  /// No description provided for @loadModeCombined.
  ///
  /// In es, this message translates to:
  /// **'Conjunto'**
  String get loadModeCombined;

  /// No description provided for @loadModeToggleHint.
  ///
  /// In es, this message translates to:
  /// **'Alterna si trabajas ambos lados a la vez o por separado'**
  String get loadModeToggleHint;

  /// No description provided for @sessionUnitToggleHint.
  ///
  /// In es, this message translates to:
  /// **'Unidad de esta máquina (no cambia tu perfil)'**
  String get sessionUnitToggleHint;

  /// No description provided for @sessionUnitKg.
  ///
  /// In es, this message translates to:
  /// **'kg'**
  String get sessionUnitKg;

  /// No description provided for @sessionUnitLb.
  ///
  /// In es, this message translates to:
  /// **'lb'**
  String get sessionUnitLb;

  /// No description provided for @bodyweightLoadHint.
  ///
  /// In es, this message translates to:
  /// **'Tu peso corporal ({weight}) cuenta por defecto. El campo es carga adicional.'**
  String bodyweightLoadHint(String weight);

  /// No description provided for @bodyweightPartialLoadHint.
  ///
  /// In es, this message translates to:
  /// **'Cuenta el {percent}% de tu peso corporal ({weight}). El campo es carga adicional.'**
  String bodyweightPartialLoadHint(String weight, String percent);

  /// No description provided for @bodyweightAddedLoadHint.
  ///
  /// In es, this message translates to:
  /// **'Este ejercicio usa una porción de tu peso corporal. El campo es carga adicional opcional.'**
  String get bodyweightAddedLoadHint;

  /// No description provided for @bodyweightLoadHintNoWeight.
  ///
  /// In es, this message translates to:
  /// **'Este ejercicio usa tu peso corporal. El campo es carga adicional opcional.'**
  String get bodyweightLoadHintNoWeight;

  /// No description provided for @effectiveWeightLabel.
  ///
  /// In es, this message translates to:
  /// **'Peso total: {weight}'**
  String effectiveWeightLabel(String weight);

  /// No description provided for @reportExerciseProblem.
  ///
  /// In es, this message translates to:
  /// **'Reportar problema con este ejercicio'**
  String get reportExerciseProblem;

  /// No description provided for @exerciseReportTitle.
  ///
  /// In es, this message translates to:
  /// **'Reportar problema'**
  String get exerciseReportTitle;

  /// No description provided for @exerciseReportSubmit.
  ///
  /// In es, this message translates to:
  /// **'Enviar reporte'**
  String get exerciseReportSubmit;

  /// No description provided for @exerciseReportThanks.
  ///
  /// In es, this message translates to:
  /// **'Gracias, revisaremos tu reporte'**
  String get exerciseReportThanks;

  /// No description provided for @exerciseReportWrongMetrics.
  ///
  /// In es, this message translates to:
  /// **'Métricas incorrectas (peso/reps)'**
  String get exerciseReportWrongMetrics;

  /// No description provided for @exerciseReportWrongGif.
  ///
  /// In es, this message translates to:
  /// **'Imagen o GIF incorrecto'**
  String get exerciseReportWrongGif;

  /// No description provided for @exerciseReportWrongName.
  ///
  /// In es, this message translates to:
  /// **'Nombre o traducción incorrecta'**
  String get exerciseReportWrongName;

  /// No description provided for @exerciseReportWrongMuscles.
  ///
  /// In es, this message translates to:
  /// **'Músculos o categoría incorrecta'**
  String get exerciseReportWrongMuscles;

  /// No description provided for @exerciseReportOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get exerciseReportOther;

  /// No description provided for @exerciseReportNotes.
  ///
  /// In es, this message translates to:
  /// **'Detalles (opcional)'**
  String get exerciseReportNotes;

  /// No description provided for @repsRequired.
  ///
  /// In es, this message translates to:
  /// **'Indica las repeticiones'**
  String get repsRequired;

  /// No description provided for @distanceRequired.
  ///
  /// In es, this message translates to:
  /// **'Indica la distancia en metros'**
  String get distanceRequired;

  /// No description provided for @distanceMetersLabel.
  ///
  /// In es, this message translates to:
  /// **'m'**
  String get distanceMetersLabel;

  /// No description provided for @setDeleteFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar la serie: {message}'**
  String setDeleteFailed(String message);

  /// No description provided for @exerciseHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial del ejercicio'**
  String get exerciseHistory;

  /// No description provided for @reps.
  ///
  /// In es, this message translates to:
  /// **'Reps'**
  String get reps;

  /// No description provided for @done.
  ///
  /// In es, this message translates to:
  /// **'Hecho'**
  String get done;

  /// No description provided for @rirPickerTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántas repeticiones más pudiste haber hecho?'**
  String get rirPickerTitle;

  /// No description provided for @rirPickerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Queda guardado en la serie y no cambia el peso de la siguiente.'**
  String get rirPickerSubtitle;

  /// No description provided for @rirPickerRepsLeft.
  ///
  /// In es, this message translates to:
  /// **'reps más'**
  String get rirPickerRepsLeft;

  /// No description provided for @rirPickerSkip.
  ///
  /// In es, this message translates to:
  /// **'Omitir'**
  String get rirPickerSkip;

  /// No description provided for @setRirCaption.
  ///
  /// In es, this message translates to:
  /// **'RIR {value}'**
  String setRirCaption(String value);

  /// No description provided for @newRoutine.
  ///
  /// In es, this message translates to:
  /// **'Nueva rutina'**
  String get newRoutine;

  /// No description provided for @newRoutineGroup.
  ///
  /// In es, this message translates to:
  /// **'Nuevo grupo'**
  String get newRoutineGroup;

  /// No description provided for @routineGroupName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del grupo'**
  String get routineGroupName;

  /// No description provided for @routineGroupNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para el grupo.'**
  String get routineGroupNameRequired;

  /// No description provided for @routineGroupsRequirePlan.
  ///
  /// In es, this message translates to:
  /// **'Los grupos de rutinas están en Gymrat y Gymrat Pro.'**
  String get routineGroupsRequirePlan;

  /// No description provided for @routineGroupLimit.
  ///
  /// In es, this message translates to:
  /// **'Puedes crear hasta {max} grupos.'**
  String routineGroupLimit(int max);

  /// No description provided for @routineGroupUngrouped.
  ///
  /// In es, this message translates to:
  /// **'Sin grupo'**
  String get routineGroupUngrouped;

  /// No description provided for @routineMoveToGroup.
  ///
  /// In es, this message translates to:
  /// **'Mover a grupo'**
  String get routineMoveToGroup;

  /// No description provided for @routineGroupRename.
  ///
  /// In es, this message translates to:
  /// **'Renombrar grupo'**
  String get routineGroupRename;

  /// No description provided for @routineGroupDelete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar grupo'**
  String get routineGroupDelete;

  /// No description provided for @routineGroupDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán también las rutinas de este grupo.'**
  String get routineGroupDeleteConfirm;

  /// No description provided for @routineGroupEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay rutinas en este grupo.'**
  String get routineGroupEmpty;

  /// No description provided for @routineGroupDuplicateName.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes un grupo con ese nombre.'**
  String get routineGroupDuplicateName;

  /// No description provided for @smartRoutine.
  ///
  /// In es, this message translates to:
  /// **'Rutina inteligente'**
  String get smartRoutine;

  /// No description provided for @smartRoutineHint.
  ///
  /// In es, this message translates to:
  /// **'Elige músculos concretos. Primero entran los que ya entrenas y, si faltan, los más habituales del gym.'**
  String get smartRoutineHint;

  /// No description provided for @smartRoutineGenerate.
  ///
  /// In es, this message translates to:
  /// **'Generar rutina'**
  String get smartRoutineGenerate;

  /// No description provided for @smartRoutineNeedSelection.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos un músculo.'**
  String get smartRoutineNeedSelection;

  /// No description provided for @smartRoutineNoExercises.
  ///
  /// In es, this message translates to:
  /// **'No hay ejercicios para esa selección.'**
  String get smartRoutineNoExercises;

  /// No description provided for @generateWithAi.
  ///
  /// In es, this message translates to:
  /// **'Generar con IA'**
  String get generateWithAi;

  /// No description provided for @noRoutines.
  ///
  /// In es, this message translates to:
  /// **'Sin rutinas creadas'**
  String get noRoutines;

  /// No description provided for @createRoutine.
  ///
  /// In es, this message translates to:
  /// **'Crear rutina'**
  String get createRoutine;

  /// No description provided for @generateAiRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Generar rutina con IA'**
  String get generateAiRoutineTitle;

  /// No description provided for @targetMuscles.
  ///
  /// In es, this message translates to:
  /// **'Músculos (ej: Pecho, Tríceps)'**
  String get targetMuscles;

  /// No description provided for @durationMin.
  ///
  /// In es, this message translates to:
  /// **'Duración (min)'**
  String get durationMin;

  /// No description provided for @routineGenerated.
  ///
  /// In es, this message translates to:
  /// **'Rutina generada y guardada'**
  String get routineGenerated;

  /// No description provided for @alreadyInRoutine.
  ///
  /// In es, this message translates to:
  /// **'\"{name}\" ya está en la rutina'**
  String alreadyInRoutine(String name);

  /// No description provided for @editRoutine.
  ///
  /// In es, this message translates to:
  /// **'Editar rutina'**
  String get editRoutine;

  /// No description provided for @routineName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la rutina'**
  String get routineName;

  /// No description provided for @description.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get description;

  /// No description provided for @discard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get discard;

  /// No description provided for @routineDiscarded.
  ///
  /// In es, this message translates to:
  /// **'Rutina descartada'**
  String get routineDiscarded;

  /// No description provided for @routineSaved.
  ///
  /// In es, this message translates to:
  /// **'Rutina guardada en Mis rutinas'**
  String get routineSaved;

  /// No description provided for @routineSavedNamed.
  ///
  /// In es, this message translates to:
  /// **'\"{name}\" guardada en Rutinas'**
  String routineSavedNamed(String name);

  /// No description provided for @routineFavorite.
  ///
  /// In es, this message translates to:
  /// **'Marcar como favorita'**
  String get routineFavorite;

  /// No description provided for @routineUnfavorite.
  ///
  /// In es, this message translates to:
  /// **'Quitar de favoritas'**
  String get routineUnfavorite;

  /// No description provided for @routineFavoritesMax.
  ///
  /// In es, this message translates to:
  /// **'Solo puedes tener {max} rutinas favoritas en tu perfil'**
  String routineFavoritesMax(int max);

  /// No description provided for @friendFavoriteRoutines.
  ///
  /// In es, this message translates to:
  /// **'Rutinas favoritas'**
  String get friendFavoriteRoutines;

  /// No description provided for @noFavoriteRoutinesFriend.
  ///
  /// In es, this message translates to:
  /// **'Este usuario no tiene rutinas favoritas públicas'**
  String get noFavoriteRoutinesFriend;

  /// No description provided for @previewRoutine.
  ///
  /// In es, this message translates to:
  /// **'Previsualizar rutina'**
  String get previewRoutine;

  /// No description provided for @saveRoutine.
  ///
  /// In es, this message translates to:
  /// **'Guardar rutina'**
  String get saveRoutine;

  /// No description provided for @shareRoutine.
  ///
  /// In es, this message translates to:
  /// **'Compartir rutina'**
  String get shareRoutine;

  /// No description provided for @shareRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Enviar rutina a un amigo'**
  String get shareRoutineTitle;

  /// No description provided for @shareRoutineSelectFriend.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un amigo para enviarle esta rutina'**
  String get shareRoutineSelectFriend;

  /// No description provided for @shareRoutineSent.
  ///
  /// In es, this message translates to:
  /// **'Rutina enviada a {name}'**
  String shareRoutineSent(String name);

  /// No description provided for @shareRoutineFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo compartir: {message}'**
  String shareRoutineFailed(String message);

  /// No description provided for @shareRoutineNoFriends.
  ///
  /// In es, this message translates to:
  /// **'Agrega amigos para compartir rutinas'**
  String get shareRoutineNoFriends;

  /// No description provided for @routineShareAccepted.
  ///
  /// In es, this message translates to:
  /// **'Rutina guardada en tu biblioteca'**
  String get routineShareAccepted;

  /// No description provided for @routineShareDeclined.
  ///
  /// In es, this message translates to:
  /// **'Solicitud de rutina rechazada'**
  String get routineShareDeclined;

  /// No description provided for @routineShareUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Esta solicitud ya no está disponible'**
  String get routineShareUnavailable;

  /// No description provided for @accept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In es, this message translates to:
  /// **'Rechazar'**
  String get decline;

  /// No description provided for @saveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar: {message}'**
  String saveFailed(String message);

  /// No description provided for @moreExercises.
  ///
  /// In es, this message translates to:
  /// **'+ {count} ejercicios más'**
  String moreExercises(int count);

  /// No description provided for @exercisesSection.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios ({count})'**
  String exercisesSection(int count);

  /// No description provided for @add.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get add;

  /// No description provided for @coachTitle.
  ///
  /// In es, this message translates to:
  /// **'Coach IA'**
  String get coachTitle;

  /// No description provided for @coachWelcome.
  ///
  /// In es, this message translates to:
  /// **'Tu entrenador personal con IA'**
  String get coachWelcome;

  /// No description provided for @coachWelcomeHint.
  ///
  /// In es, this message translates to:
  /// **'Pídele una rutina y la guardarás cuando estés listo.\nConfigura tu API key en Perfil.'**
  String get coachWelcomeHint;

  /// No description provided for @coachDailyLimitReached.
  ///
  /// In es, this message translates to:
  /// **'Has alcanzado el límite diario de {limit} mensajes del Coach IA. Mejora tu plan para más.'**
  String coachDailyLimitReached(int limit);

  /// No description provided for @coachDailyLimitRemaining.
  ///
  /// In es, this message translates to:
  /// **'{remaining} de {limit} mensajes hoy'**
  String coachDailyLimitRemaining(int remaining, int limit);

  /// No description provided for @routineLimitReached.
  ///
  /// In es, this message translates to:
  /// **'Has alcanzado el límite de {limit} rutinas de tu plan. Mejora tu plan para guardar más.'**
  String routineLimitReached(int limit);

  /// No description provided for @routineLimitUsage.
  ///
  /// In es, this message translates to:
  /// **'{used} de {limit} rutinas guardadas'**
  String routineLimitUsage(int used, int limit);

  /// No description provided for @coachAskHint.
  ///
  /// In es, this message translates to:
  /// **'Pregunta o pide una rutina…'**
  String get coachAskHint;

  /// No description provided for @coachMessageCharCounter.
  ///
  /// In es, this message translates to:
  /// **'{current} de {max} caracteres'**
  String coachMessageCharCounter(int current, int max);

  /// No description provided for @inputCharLimitTrimmed.
  ///
  /// In es, this message translates to:
  /// **'Se acortó el texto al máximo de {max} caracteres.'**
  String inputCharLimitTrimmed(int max);

  /// No description provided for @coachRoutineReady.
  ///
  /// In es, this message translates to:
  /// **'Aquí tienes tu rutina. Revísala y pulsa Guardar cuando estés listo.'**
  String get coachRoutineReady;

  /// No description provided for @coachRoutinesReady.
  ///
  /// In es, this message translates to:
  /// **'Aquí tienes {count} rutinas para la semana. Revísalas y guarda las que quieras.'**
  String coachRoutinesReady(int count);

  /// No description provided for @coachRoutineTooFewExercises.
  ///
  /// In es, this message translates to:
  /// **'No pude armar una rutina variada con ejercicios del catálogo. Prueba pidiéndola de nuevo o elige músculos concretos.'**
  String get coachRoutineTooFewExercises;

  /// No description provided for @coachRoutineFailed.
  ///
  /// In es, this message translates to:
  /// **'No pude generar la rutina. Intenta ser más específico (músculos y duración).'**
  String get coachRoutineFailed;

  /// No description provided for @aiConnectionError.
  ///
  /// In es, this message translates to:
  /// **'Error en la conexión. Intenta de nuevo, por favor.'**
  String get aiConnectionError;

  /// No description provided for @coachNoRoutineToSave.
  ///
  /// In es, this message translates to:
  /// **'No hay ninguna rutina pendiente por guardar. Primero pídeme que cree una.'**
  String get coachNoRoutineToSave;

  /// No description provided for @coachSuggestion1.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo me fue en el último entreno?'**
  String get coachSuggestion1;

  /// No description provided for @coachSuggestion2.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo voy de proteína hoy?'**
  String get coachSuggestion2;

  /// No description provided for @coachSuggestion3.
  ///
  /// In es, this message translates to:
  /// **'Hazme una rutina de espalda y bíceps para guardar'**
  String get coachSuggestion3;

  /// No description provided for @coachSuggestion4.
  ///
  /// In es, this message translates to:
  /// **'¿Cuándo debería descansar cada grupo muscular?'**
  String get coachSuggestion4;

  /// No description provided for @requestSent.
  ///
  /// In es, this message translates to:
  /// **'Solicitud enviada'**
  String get requestSent;

  /// No description provided for @requestFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar: {message}'**
  String requestFailed(String message);

  /// No description provided for @searchFailed.
  ///
  /// In es, this message translates to:
  /// **'Búsqueda falló: {message}'**
  String searchFailed(String message);

  /// No description provided for @markRead.
  ///
  /// In es, this message translates to:
  /// **'Marcar leídas'**
  String get markRead;

  /// No description provided for @notifications.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notifications;

  /// No description provided for @pendingRequests.
  ///
  /// In es, this message translates to:
  /// **'Solicitudes pendientes'**
  String get pendingRequests;

  /// No description provided for @wantsToBeFriend.
  ///
  /// In es, this message translates to:
  /// **'Quiere ser tu amigo'**
  String get wantsToBeFriend;

  /// No description provided for @requestSentLabel.
  ///
  /// In es, this message translates to:
  /// **'Solicitud enviada'**
  String get requestSentLabel;

  /// No description provided for @friendsCount.
  ///
  /// In es, this message translates to:
  /// **'Amigos ({count})'**
  String friendsCount(int count);

  /// No description provided for @searchFriendsHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar por correo o nombre…'**
  String get searchFriendsHint;

  /// No description provided for @removeFriendTitle.
  ///
  /// In es, this message translates to:
  /// **'Eliminar amigo'**
  String get removeFriendTitle;

  /// No description provided for @removeFriendBody.
  ///
  /// In es, this message translates to:
  /// **'¿Quitar a {name} de tu lista?'**
  String removeFriendBody(String name);

  /// No description provided for @muteFriend.
  ///
  /// In es, this message translates to:
  /// **'Silenciar'**
  String get muteFriend;

  /// No description provided for @unmuteFriend.
  ///
  /// In es, this message translates to:
  /// **'Dejar de silenciar'**
  String get unmuteFriend;

  /// No description provided for @friendMutedLabel.
  ///
  /// In es, this message translates to:
  /// **'Silenciado'**
  String get friendMutedLabel;

  /// No description provided for @friendMuted.
  ///
  /// In es, this message translates to:
  /// **'{name} silenciado'**
  String friendMuted(String name);

  /// No description provided for @friendUnmuted.
  ///
  /// In es, this message translates to:
  /// **'{name} ya no está silenciado'**
  String friendUnmuted(String name);

  /// No description provided for @friendWorkoutNotify.
  ///
  /// In es, this message translates to:
  /// **'Cuando un amigo complete un entreno, te avisaremos aquí.'**
  String get friendWorkoutNotify;

  /// No description provided for @socialNotificationsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin notificaciones. Comentarios, reacciones, solicitudes de amistad y rutinas compartidas aparecerán aquí.'**
  String get socialNotificationsEmpty;

  /// No description provided for @friendRequestAccepted.
  ///
  /// In es, this message translates to:
  /// **'Solicitud de amistad aceptada.'**
  String get friendRequestAccepted;

  /// No description provided for @friendRequestDeclined.
  ///
  /// In es, this message translates to:
  /// **'Solicitud de amistad rechazada.'**
  String get friendRequestDeclined;

  /// No description provided for @friendRequestUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Esta solicitud ya no está pendiente.'**
  String get friendRequestUnavailable;

  /// No description provided for @noProfileAccess.
  ///
  /// In es, this message translates to:
  /// **'No tienes acceso a este perfil o no sois amigos.'**
  String get noProfileAccess;

  /// No description provided for @levelLabel.
  ///
  /// In es, this message translates to:
  /// **'Nivel: {level}'**
  String levelLabel(String level);

  /// No description provided for @noRecordsFriend.
  ///
  /// In es, this message translates to:
  /// **'Aún no tiene records registrados.'**
  String get noRecordsFriend;

  /// No description provided for @muscleRecovery.
  ///
  /// In es, this message translates to:
  /// **'Recuperación muscular'**
  String get muscleRecovery;

  /// No description provided for @recoveryHint.
  ///
  /// In es, this message translates to:
  /// **'Basado en tus entrenamientos recientes · recuperación en 48 h'**
  String get recoveryHint;

  /// No description provided for @rest.
  ///
  /// In es, this message translates to:
  /// **'Descanso'**
  String get rest;

  /// No description provided for @restRemaining.
  ///
  /// In es, this message translates to:
  /// **'{seconds}s restantes'**
  String restRemaining(int seconds);

  /// No description provided for @skip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get skip;

  /// No description provided for @minus15s.
  ///
  /// In es, this message translates to:
  /// **'-15s'**
  String get minus15s;

  /// No description provided for @plus15s.
  ///
  /// In es, this message translates to:
  /// **'+15s'**
  String get plus15s;

  /// No description provided for @customRest.
  ///
  /// In es, this message translates to:
  /// **'Descanso personalizado'**
  String get customRest;

  /// No description provided for @cardioDuration.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get cardioDuration;

  /// No description provided for @cardioSecondsShort.
  ///
  /// In es, this message translates to:
  /// **'seg'**
  String get cardioSecondsShort;

  /// No description provided for @cardioDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia'**
  String get cardioDistance;

  /// No description provided for @cardioIncline.
  ///
  /// In es, this message translates to:
  /// **'Inclinación %'**
  String get cardioIncline;

  /// No description provided for @cardioDifficulty.
  ///
  /// In es, this message translates to:
  /// **'Grado de dificultad'**
  String get cardioDifficulty;

  /// No description provided for @cardioSteps.
  ///
  /// In es, this message translates to:
  /// **'Pasos'**
  String get cardioSteps;

  /// No description provided for @cardioMetricRequired.
  ///
  /// In es, this message translates to:
  /// **'Indica al menos una métrica de cardio'**
  String get cardioMetricRequired;

  /// No description provided for @cardioSetLabel.
  ///
  /// In es, this message translates to:
  /// **'Intervalo {number}'**
  String cardioSetLabel(int number);

  /// No description provided for @cardioPrDistance.
  ///
  /// In es, this message translates to:
  /// **'Distancia máx.'**
  String get cardioPrDistance;

  /// No description provided for @cardioPrDuration.
  ///
  /// In es, this message translates to:
  /// **'Tiempo máx.'**
  String get cardioPrDuration;

  /// No description provided for @cardioPrSteps.
  ///
  /// In es, this message translates to:
  /// **'Pasos máx.'**
  String get cardioPrSteps;

  /// No description provided for @cardioPrIncline.
  ///
  /// In es, this message translates to:
  /// **'Inclinación máx.'**
  String get cardioPrIncline;

  /// No description provided for @cardioPrDifficulty.
  ///
  /// In es, this message translates to:
  /// **'Dificultad máx.'**
  String get cardioPrDifficulty;

  /// No description provided for @exerciseTypeStrength.
  ///
  /// In es, this message translates to:
  /// **'Fuerza'**
  String get exerciseTypeStrength;

  /// No description provided for @exerciseTypeCardio.
  ///
  /// In es, this message translates to:
  /// **'Cardio'**
  String get exerciseTypeCardio;

  /// No description provided for @cardioPresetTreadmill.
  ///
  /// In es, this message translates to:
  /// **'Cinta'**
  String get cardioPresetTreadmill;

  /// No description provided for @cardioPresetElliptical.
  ///
  /// In es, this message translates to:
  /// **'Elíptica'**
  String get cardioPresetElliptical;

  /// No description provided for @cardioPresetBike.
  ///
  /// In es, this message translates to:
  /// **'Bici / spinning'**
  String get cardioPresetBike;

  /// No description provided for @cardioPresetStair.
  ///
  /// In es, this message translates to:
  /// **'Escaladora'**
  String get cardioPresetStair;

  /// No description provided for @cardioPresetRowing.
  ///
  /// In es, this message translates to:
  /// **'Remo'**
  String get cardioPresetRowing;

  /// No description provided for @cardioPresetCustom.
  ///
  /// In es, this message translates to:
  /// **'Personalizado'**
  String get cardioPresetCustom;

  /// No description provided for @cardioMetricsLabel.
  ///
  /// In es, this message translates to:
  /// **'Métricas a registrar'**
  String get cardioMetricsLabel;

  /// No description provided for @secondsLabel.
  ///
  /// In es, this message translates to:
  /// **'Segundos'**
  String get secondsLabel;

  /// No description provided for @customRestChip.
  ///
  /// In es, this message translates to:
  /// **'Personalizado'**
  String get customRestChip;

  /// No description provided for @restSeconds.
  ///
  /// In es, this message translates to:
  /// **'{seconds}s'**
  String restSeconds(int seconds);

  /// No description provided for @addExercise.
  ///
  /// In es, this message translates to:
  /// **'Añadir ejercicio'**
  String get addExercise;

  /// No description provided for @reorderExercise.
  ///
  /// In es, this message translates to:
  /// **'Arrastrar para reordenar'**
  String get reorderExercise;

  /// No description provided for @superset.
  ///
  /// In es, this message translates to:
  /// **'Superserie'**
  String get superset;

  /// No description provided for @circuit.
  ///
  /// In es, this message translates to:
  /// **'Circuito'**
  String get circuit;

  /// No description provided for @supersetRound.
  ///
  /// In es, this message translates to:
  /// **'Ronda {current} de {total}'**
  String supersetRound(int current, int total);

  /// No description provided for @joinSuperset.
  ///
  /// In es, this message translates to:
  /// **'Unir con el de abajo'**
  String get joinSuperset;

  /// No description provided for @leaveSuperset.
  ///
  /// In es, this message translates to:
  /// **'Quitar de la superserie'**
  String get leaveSuperset;

  /// No description provided for @leaveCircuit.
  ///
  /// In es, this message translates to:
  /// **'Quitar del circuito'**
  String get leaveCircuit;

  /// No description provided for @supersetRounds.
  ///
  /// In es, this message translates to:
  /// **'Rondas'**
  String get supersetRounds;

  /// No description provided for @supersetRoundsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} rondas'**
  String supersetRoundsCount(int count);

  /// No description provided for @searchByMuscle.
  ///
  /// In es, this message translates to:
  /// **'Buscar por nombre, músculo o categoría…'**
  String get searchByMuscle;

  /// No description provided for @searchExercise.
  ///
  /// In es, this message translates to:
  /// **'Buscar ejercicio…'**
  String get searchExercise;

  /// No description provided for @inRoutine.
  ///
  /// In es, this message translates to:
  /// **'En rutina ({count})'**
  String inRoutine(int count);

  /// No description provided for @allGroups.
  ///
  /// In es, this message translates to:
  /// **'Todos los grupos'**
  String get allGroups;

  /// No description provided for @noSearchInRoutine.
  ///
  /// In es, this message translates to:
  /// **'Ningún ejercicio coincide con la búsqueda en tu rutina.'**
  String get noSearchInRoutine;

  /// No description provided for @noExercisesFound.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron ejercicios.'**
  String get noExercisesFound;

  /// No description provided for @noResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados'**
  String get noResults;

  /// No description provided for @swapSimilar.
  ///
  /// In es, this message translates to:
  /// **'Intercambiar por similar'**
  String get swapSimilar;

  /// No description provided for @noSimilarFound.
  ///
  /// In es, this message translates to:
  /// **'No encontramos ejercicios similares.\nPrueba añadir uno manualmente.'**
  String get noSimilarFound;

  /// No description provided for @remove.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get remove;

  /// No description provided for @noSets.
  ///
  /// In es, this message translates to:
  /// **'Sin series'**
  String get noSets;

  /// No description provided for @historyTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get historyTitle;

  /// No description provided for @noExerciseHistory.
  ///
  /// In es, this message translates to:
  /// **'Sin historial previo para este ejercicio.'**
  String get noExerciseHistory;

  /// No description provided for @exerciseHistoryLoggedAs.
  ///
  /// In es, this message translates to:
  /// **'Registrado como: {name}'**
  String exerciseHistoryLoggedAs(String name);

  /// No description provided for @loadingHistory.
  ///
  /// In es, this message translates to:
  /// **'Cargando historial…'**
  String get loadingHistory;

  /// No description provided for @lastSessionChip.
  ///
  /// In es, this message translates to:
  /// **'Última: {detail}'**
  String lastSessionChip(String detail);

  /// No description provided for @setLine.
  ///
  /// In es, this message translates to:
  /// **'Serie {n}: {detail}'**
  String setLine(int n, String detail);

  /// No description provided for @repsOnly.
  ///
  /// In es, this message translates to:
  /// **'{reps} reps'**
  String repsOnly(int reps);

  /// No description provided for @apiKeySaved.
  ///
  /// In es, this message translates to:
  /// **'API key guardada de forma segura en el dispositivo'**
  String get apiKeySaved;

  /// No description provided for @apiKeyDeleted.
  ///
  /// In es, this message translates to:
  /// **'API key eliminada'**
  String get apiKeyDeleted;

  /// No description provided for @apiKeysTitle.
  ///
  /// In es, this message translates to:
  /// **'API Keys'**
  String get apiKeysTitle;

  /// No description provided for @apiKeyPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Tu API key se guarda solo en este dispositivo (almacenamiento seguro). Nunca se envía a nuestros servidores. Las llamadas a IA van directamente a OpenAI o Google.'**
  String get apiKeyPrivacy;

  /// No description provided for @saveApiKey.
  ///
  /// In es, this message translates to:
  /// **'Guardar API Key'**
  String get saveApiKey;

  /// No description provided for @deleteApiKey.
  ///
  /// In es, this message translates to:
  /// **'Eliminar API Key'**
  String get deleteApiKey;

  /// No description provided for @openAiHint.
  ///
  /// In es, this message translates to:
  /// **'Obtén tu key en platform.openai.com'**
  String get openAiHint;

  /// No description provided for @geminiHint.
  ///
  /// In es, this message translates to:
  /// **'Obtén tu key en aistudio.google.com'**
  String get geminiHint;

  /// No description provided for @openAiKey.
  ///
  /// In es, this message translates to:
  /// **'OpenAI API Key'**
  String get openAiKey;

  /// No description provided for @geminiKey.
  ///
  /// In es, this message translates to:
  /// **'Gemini API Key'**
  String get geminiKey;

  /// No description provided for @claudeKey.
  ///
  /// In es, this message translates to:
  /// **'Claude API Key'**
  String get claudeKey;

  /// No description provided for @claudeHint.
  ///
  /// In es, this message translates to:
  /// **'Obtén tu key en console.anthropic.com (API, no Claude Pro).'**
  String get claudeHint;

  /// No description provided for @claudeApiNote.
  ///
  /// In es, this message translates to:
  /// **'La suscripción Claude Pro no incluye API key. Necesitas crear una en Anthropic Console y pagar por uso.'**
  String get claudeApiNote;

  /// No description provided for @apiGuidesTitle.
  ///
  /// In es, this message translates to:
  /// **'Guías paso a paso'**
  String get apiGuidesTitle;

  /// No description provided for @apiGuidesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Si es tu primera vez, sigue estos instructivos. También puedes abrir el PDF completo.'**
  String get apiGuidesSubtitle;

  /// No description provided for @apiGuideOpenPortal.
  ///
  /// In es, this message translates to:
  /// **'Abrir sitio oficial'**
  String get apiGuideOpenPortal;

  /// No description provided for @apiGuideOpenPdf.
  ///
  /// In es, this message translates to:
  /// **'Ver instructivo PDF'**
  String get apiGuideOpenPdf;

  /// No description provided for @openAiGuideTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo obtener tu API Key de OpenAI'**
  String get openAiGuideTitle;

  /// No description provided for @openAiGuidePortal.
  ///
  /// In es, this message translates to:
  /// **'platform.openai.com/api-keys'**
  String get openAiGuidePortal;

  /// No description provided for @openAiGuideStep1.
  ///
  /// In es, this message translates to:
  /// **'Abre platform.openai.com en tu navegador y crea una cuenta o inicia sesión con tu correo.'**
  String get openAiGuideStep1;

  /// No description provided for @openAiGuideStep2.
  ///
  /// In es, this message translates to:
  /// **'Verifica tu correo si es la primera vez. OpenAI puede pedir un número de teléfono para seguridad.'**
  String get openAiGuideStep2;

  /// No description provided for @openAiGuideStep3.
  ///
  /// In es, this message translates to:
  /// **'Entra a la sección API keys: platform.openai.com/api-keys (menú lateral → API keys).'**
  String get openAiGuideStep3;

  /// No description provided for @openAiGuideStep4.
  ///
  /// In es, this message translates to:
  /// **'Pulsa «Create new secret key». Ponle un nombre que reconozcas, por ejemplo «FORGEN».'**
  String get openAiGuideStep4;

  /// No description provided for @openAiGuideStep5.
  ///
  /// In es, this message translates to:
  /// **'Copia la clave en cuanto aparezca. Solo se muestra una vez; si la pierdes, tendrás que crear otra.'**
  String get openAiGuideStep5;

  /// No description provided for @openAiGuideStep6.
  ///
  /// In es, this message translates to:
  /// **'OpenAI puede pedir agregar un método de pago en Billing antes de usar la API (suele ser pago por uso).'**
  String get openAiGuideStep6;

  /// No description provided for @openAiGuideStep7.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a FORGEN, pega la clave en el campo de arriba, elige OpenAI y pulsa «Guardar API Key».'**
  String get openAiGuideStep7;

  /// No description provided for @geminiGuideTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo obtener tu API Key de Gemini (Google)'**
  String get geminiGuideTitle;

  /// No description provided for @geminiGuidePortal.
  ///
  /// In es, this message translates to:
  /// **'aistudio.google.com/apikey'**
  String get geminiGuidePortal;

  /// No description provided for @geminiGuideStep1.
  ///
  /// In es, this message translates to:
  /// **'Abre aistudio.google.com en tu navegador e inicia sesión con tu cuenta de Google.'**
  String get geminiGuideStep1;

  /// No description provided for @geminiGuideStep2.
  ///
  /// In es, this message translates to:
  /// **'Si es la primera vez, acepta los términos de Google AI Studio cuando te lo pida.'**
  String get geminiGuideStep2;

  /// No description provided for @geminiGuideStep3.
  ///
  /// In es, this message translates to:
  /// **'Ve a la sección de API keys: aistudio.google.com/apikey (menú «Get API key»).'**
  String get geminiGuideStep3;

  /// No description provided for @geminiGuideStep4.
  ///
  /// In es, this message translates to:
  /// **'Pulsa «Create API key». Puedes crear un proyecto nuevo de Google Cloud o usar uno existente.'**
  String get geminiGuideStep4;

  /// No description provided for @geminiGuideStep5.
  ///
  /// In es, this message translates to:
  /// **'Copia la API key generada. Guárdala en un lugar seguro; no la compartas con nadie.'**
  String get geminiGuideStep5;

  /// No description provided for @geminiGuideStep6.
  ///
  /// In es, this message translates to:
  /// **'Google ofrece un nivel gratuito con límites de uso. Revisa los límites en la consola si lo necesitas.'**
  String get geminiGuideStep6;

  /// No description provided for @geminiGuideStep7.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a FORGEN, pega la clave en el campo de arriba, elige Gemini y pulsa «Guardar API Key».'**
  String get geminiGuideStep7;

  /// No description provided for @claudeGuideTitle.
  ///
  /// In es, this message translates to:
  /// **'Cómo obtener tu API Key de Claude (Anthropic)'**
  String get claudeGuideTitle;

  /// No description provided for @claudeGuidePortal.
  ///
  /// In es, this message translates to:
  /// **'console.anthropic.com/settings/keys'**
  String get claudeGuidePortal;

  /// No description provided for @claudeGuideStep1.
  ///
  /// In es, this message translates to:
  /// **'Abre console.anthropic.com e inicia sesión (cuenta distinta a claude.ai si solo usas el chat).'**
  String get claudeGuideStep1;

  /// No description provided for @claudeGuideStep2.
  ///
  /// In es, this message translates to:
  /// **'Ve a Settings → API Keys (console.anthropic.com/settings/keys).'**
  String get claudeGuideStep2;

  /// No description provided for @claudeGuideStep3.
  ///
  /// In es, this message translates to:
  /// **'Pulsa «Create Key», ponle un nombre (ej. FORGEN) y confirma.'**
  String get claudeGuideStep3;

  /// No description provided for @claudeGuideStep4.
  ///
  /// In es, this message translates to:
  /// **'Copia la key generada. Solo se muestra una vez; guárdala en un lugar seguro.'**
  String get claudeGuideStep4;

  /// No description provided for @claudeGuideStep5.
  ///
  /// In es, this message translates to:
  /// **'Anthropic cobra por uso en la API (no usa tu suscripción Claude Pro del chat).'**
  String get claudeGuideStep5;

  /// No description provided for @claudeGuideStep6.
  ///
  /// In es, this message translates to:
  /// **'Vuelve a FORGEN, pega la clave, elige Claude y pulsa «Guardar API Key».'**
  String get claudeGuideStep6;

  /// No description provided for @setsRepsBest.
  ///
  /// In es, this message translates to:
  /// **'{sets} series · {reps} reps · mejor: {weight}'**
  String setsRepsBest(int sets, int reps, String weight);

  /// No description provided for @recordVolume.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get recordVolume;

  /// No description provided for @recordReps.
  ///
  /// In es, this message translates to:
  /// **'Repeticiones'**
  String get recordReps;

  /// No description provided for @recordMaxWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso máximo'**
  String get recordMaxWeight;

  /// No description provided for @exercisesAndMuscles.
  ///
  /// In es, this message translates to:
  /// **'{exercises} ejercicios · {muscles} músculos'**
  String exercisesAndMuscles(int exercises, int muscles);

  /// No description provided for @seriesCompleted.
  ///
  /// In es, this message translates to:
  /// **'{total} series · Completado'**
  String seriesCompleted(int total);

  /// No description provided for @seriesProgress.
  ///
  /// In es, this message translates to:
  /// **'{total} series · {done}/{total} hechas'**
  String seriesProgress(int total, int done);

  /// No description provided for @seriesWithWeight.
  ///
  /// In es, this message translates to:
  /// **'{total} series · {weight} × {reps}'**
  String seriesWithWeight(int total, String weight, int reps);

  /// No description provided for @restPeriod.
  ///
  /// In es, this message translates to:
  /// **'{seconds}s descanso'**
  String restPeriod(int seconds);

  /// No description provided for @timeNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora'**
  String get timeNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In es, this message translates to:
  /// **'Hace {n} min'**
  String timeMinutesAgo(int n);

  /// No description provided for @timeHoursAgo.
  ///
  /// In es, this message translates to:
  /// **'Hace {n} h'**
  String timeHoursAgo(int n);

  /// No description provided for @timeDaysAgo.
  ///
  /// In es, this message translates to:
  /// **'Hace {n} d'**
  String timeDaysAgo(int n);

  /// No description provided for @shareWorkoutTitle.
  ///
  /// In es, this message translates to:
  /// **'{name} — FORGEN'**
  String shareWorkoutTitle(String name);

  /// No description provided for @shareDuration.
  ///
  /// In es, this message translates to:
  /// **'⏱ {minutes} min'**
  String shareDuration(int minutes);

  /// No description provided for @shareExerciseCount.
  ///
  /// In es, this message translates to:
  /// **'🏋️ {count} ejercicios'**
  String shareExerciseCount(int count);

  /// No description provided for @shareTotalReps.
  ///
  /// In es, this message translates to:
  /// **'🔁 {reps} reps totales'**
  String shareTotalReps(int reps);

  /// No description provided for @shareMaxWeight.
  ///
  /// In es, this message translates to:
  /// **'📈 Peso máx: {value}'**
  String shareMaxWeight(String value);

  /// No description provided for @shareVolume.
  ///
  /// In es, this message translates to:
  /// **'📊 Volumen: {value}'**
  String shareVolume(String value);

  /// No description provided for @shareCalories.
  ///
  /// In es, this message translates to:
  /// **'🔥 Calorías (est.): {value}'**
  String shareCalories(String value);

  /// No description provided for @shareNewRecords.
  ///
  /// In es, this message translates to:
  /// **'🏆 ¡Nuevos récords vs última vez!'**
  String get shareNewRecords;

  /// No description provided for @shareMusclesTrained.
  ///
  /// In es, this message translates to:
  /// **'💪 Músculos: {muscles}'**
  String shareMusclesTrained(String muscles);

  /// No description provided for @sharePersonalRecords.
  ///
  /// In es, this message translates to:
  /// **'🏆 Récords personales:'**
  String get sharePersonalRecords;

  /// No description provided for @shareVolumeUp.
  ///
  /// In es, this message translates to:
  /// **'📈 +{percent}% volumen vs última vez'**
  String shareVolumeUp(String percent);

  /// No description provided for @shareAchievementsHeader.
  ///
  /// In es, this message translates to:
  /// **'🎉 ¡Logros desbloqueados!'**
  String get shareAchievementsHeader;

  /// No description provided for @shareLevelUp.
  ///
  /// In es, this message translates to:
  /// **'⭐ ¡Subiste a nivel {level}!'**
  String shareLevelUp(int level);

  /// No description provided for @shareMilestoneUnlocked.
  ///
  /// In es, this message translates to:
  /// **'🏅 Medalla {category} — {tierName}'**
  String shareMilestoneUnlocked(String category, String tierName);

  /// No description provided for @shareXpEarned.
  ///
  /// In es, this message translates to:
  /// **'⚡ +{xp} XP'**
  String shareXpEarned(int xp);

  /// No description provided for @summaryAchievementsTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Logros desbloqueados!'**
  String get summaryAchievementsTitle;

  /// No description provided for @summaryMilestoneUnlocked.
  ///
  /// In es, this message translates to:
  /// **'Nueva medalla'**
  String get summaryMilestoneUnlocked;

  /// No description provided for @summaryMilestoneDetail.
  ///
  /// In es, this message translates to:
  /// **'{category} · {tierName}'**
  String summaryMilestoneDetail(String category, String tierName);

  /// No description provided for @shareExercisesHeader.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios:'**
  String get shareExercisesHeader;

  /// No description provided for @shareExerciseLine.
  ///
  /// In es, this message translates to:
  /// **'• {name}: {sets}× · {reps} reps{weight}'**
  String shareExerciseLine(String name, int sets, int reps, String weight);

  /// No description provided for @shareHashtags.
  ///
  /// In es, this message translates to:
  /// **'#FORGEN #Entrenamiento'**
  String get shareHashtags;

  /// No description provided for @shareHyroxTitle.
  ///
  /// In es, this message translates to:
  /// **'HYROX · {name} — FORGEN'**
  String shareHyroxTitle(String name);

  /// No description provided for @shareHyroxTotalTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo total: {time}'**
  String shareHyroxTotalTime(String time);

  /// No description provided for @shareHyroxStationLine.
  ///
  /// In es, this message translates to:
  /// **'{index}. {station}: {time}'**
  String shareHyroxStationLine(int index, String station, String time);

  /// No description provided for @shareRunnerTitle.
  ///
  /// In es, this message translates to:
  /// **'RUN · {name} — FORGEN'**
  String shareRunnerTitle(String name);

  /// No description provided for @shareRunnerStats.
  ///
  /// In es, this message translates to:
  /// **'{distance} · {pace} · {time}'**
  String shareRunnerStats(String distance, String pace, String time);

  /// No description provided for @shareRunnerSurface.
  ///
  /// In es, this message translates to:
  /// **'Superficie: {surface}'**
  String shareRunnerSurface(String surface);

  /// No description provided for @shareRunnerSplitLine.
  ///
  /// In es, this message translates to:
  /// **'Km {km}: {time}'**
  String shareRunnerSplitLine(int km, String time);

  /// No description provided for @maxWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso máx'**
  String get maxWeight;

  /// No description provided for @volume.
  ///
  /// In es, this message translates to:
  /// **'Volumen'**
  String get volume;

  /// No description provided for @searchFriendsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Busca por correo o nombre para agregar amigos.'**
  String get searchFriendsEmpty;

  /// No description provided for @generatingRoutine.
  ///
  /// In es, this message translates to:
  /// **'Generando rutina…'**
  String get generatingRoutine;

  /// No description provided for @streakWeeks0.
  ///
  /// In es, this message translates to:
  /// **'0 semanas'**
  String get streakWeeks0;

  /// No description provided for @streakWeeks1.
  ///
  /// In es, this message translates to:
  /// **'1 semana'**
  String get streakWeeks1;

  /// No description provided for @streakWeeksMany.
  ///
  /// In es, this message translates to:
  /// **'{count} semanas'**
  String streakWeeksMany(int count);

  /// No description provided for @volumeShort.
  ///
  /// In es, this message translates to:
  /// **'vol.'**
  String get volumeShort;

  /// No description provided for @defaultWorkoutName.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento'**
  String get defaultWorkoutName;

  /// No description provided for @rotateBody.
  ///
  /// In es, this message translates to:
  /// **'Girar maniquí'**
  String get rotateBody;

  /// No description provided for @bodyFront.
  ///
  /// In es, this message translates to:
  /// **'Frente'**
  String get bodyFront;

  /// No description provided for @bodyBack.
  ///
  /// In es, this message translates to:
  /// **'Espalda'**
  String get bodyBack;

  /// No description provided for @chooseAvatar.
  ///
  /// In es, this message translates to:
  /// **'Elige tu avatar'**
  String get chooseAvatar;

  /// No description provided for @chooseAvatarHint.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un avatar del catálogo FORGEN'**
  String get chooseAvatarHint;

  /// No description provided for @changeAvatar.
  ///
  /// In es, this message translates to:
  /// **'Cambiar avatar'**
  String get changeAvatar;

  /// No description provided for @foodTitle.
  ///
  /// In es, this message translates to:
  /// **'Nutrición'**
  String get foodTitle;

  /// No description provided for @foodEaten.
  ///
  /// In es, this message translates to:
  /// **'Consumidas'**
  String get foodEaten;

  /// No description provided for @foodBurned.
  ///
  /// In es, this message translates to:
  /// **'Quemadas'**
  String get foodBurned;

  /// No description provided for @foodCaloriesLeft.
  ///
  /// In es, this message translates to:
  /// **'{count} kcal restantes'**
  String foodCaloriesLeft(int count);

  /// No description provided for @foodDailyBudget.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto del día'**
  String get foodDailyBudget;

  /// No description provided for @foodCaloriesAvailable.
  ///
  /// In es, this message translates to:
  /// **'kcal disponibles'**
  String get foodCaloriesAvailable;

  /// No description provided for @foodCaloriesSurplus.
  ///
  /// In es, this message translates to:
  /// **'kcal en exceso'**
  String get foodCaloriesSurplus;

  /// No description provided for @foodBudgetUsed.
  ///
  /// In es, this message translates to:
  /// **'{percent}% usado'**
  String foodBudgetUsed(int percent);

  /// No description provided for @foodBudgetGoal.
  ///
  /// In es, this message translates to:
  /// **'objetivo {goal} kcal'**
  String foodBudgetGoal(int goal);

  /// No description provided for @foodStatGoal.
  ///
  /// In es, this message translates to:
  /// **'Objetivo'**
  String get foodStatGoal;

  /// No description provided for @foodBudgetSummary.
  ///
  /// In es, this message translates to:
  /// **'{eaten} consumidas · {burned} quemadas · objetivo {goal} kcal'**
  String foodBudgetSummary(int eaten, int burned, int goal);

  /// No description provided for @foodTimelineEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin registros'**
  String get foodTimelineEmpty;

  /// No description provided for @foodEnergyOutputTitle.
  ///
  /// In es, this message translates to:
  /// **'Energía gastada'**
  String get foodEnergyOutputTitle;

  /// No description provided for @foodEnergyOutputEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin actividad registrada hoy. Añade entrenos en FORGEN o actividades manuales.'**
  String get foodEnergyOutputEmpty;

  /// No description provided for @foodAddActivity.
  ///
  /// In es, this message translates to:
  /// **'Registrar actividad'**
  String get foodAddActivity;

  /// No description provided for @foodFromFitForgeWorkout.
  ///
  /// In es, this message translates to:
  /// **'Entrenamiento FORGEN'**
  String get foodFromFitForgeWorkout;

  /// No description provided for @foodManualActivityLabel.
  ///
  /// In es, this message translates to:
  /// **'Actividad manual'**
  String get foodManualActivityLabel;

  /// No description provided for @foodWorkoutBonus.
  ///
  /// In es, this message translates to:
  /// **'+{count} kcal al presupuesto por entrenar'**
  String foodWorkoutBonus(int count);

  /// No description provided for @foodEditCalorieBudget.
  ///
  /// In es, this message translates to:
  /// **'Editar presupuesto calórico'**
  String get foodEditCalorieBudget;

  /// No description provided for @budgetCreditSummary.
  ///
  /// In es, this message translates to:
  /// **'Del gasto estimado al entrenar ({burned} kcal), se suman {credited} kcal a tu presupuesto.'**
  String budgetCreditSummary(int burned, int credited);

  /// No description provided for @budgetMethod.
  ///
  /// In es, this message translates to:
  /// **'Fórmula de gasto en reposo'**
  String get budgetMethod;

  /// No description provided for @budgetMethodMifflin.
  ///
  /// In es, this message translates to:
  /// **'Mifflin-St Jeor'**
  String get budgetMethodMifflin;

  /// No description provided for @budgetMethodKatch.
  ///
  /// In es, this message translates to:
  /// **'Katch-McArdle'**
  String get budgetMethodKatch;

  /// No description provided for @budgetMethodCunningham.
  ///
  /// In es, this message translates to:
  /// **'Cunningham'**
  String get budgetMethodCunningham;

  /// No description provided for @cardioPowerOptional.
  ///
  /// In es, this message translates to:
  /// **'W (opcional)'**
  String get cardioPowerOptional;

  /// No description provided for @budgetCompositionHint.
  ///
  /// In es, this message translates to:
  /// **'Katch-McArdle y Cunningham usan tu masa libre de grasa para estimar el gasto en reposo y ajustar la proteína. Elígelas solo si confías en tu medición.'**
  String get budgetCompositionHint;

  /// No description provided for @budgetCompositionMissing.
  ///
  /// In es, this message translates to:
  /// **'Sin un dato válido de los últimos 60 días se usa Mifflin-St Jeor. Puedes registrar tu porcentaje de grasa en Métricas corporales.'**
  String get budgetCompositionMissing;

  /// No description provided for @budgetCompositionStale.
  ///
  /// In es, this message translates to:
  /// **'No hay una medición reciente de grasa válida. Se usa Mifflin-St Jeor como fórmula de respaldo y la proteína no usa el porcentaje de grasa.'**
  String get budgetCompositionStale;

  /// No description provided for @budgetStepCount.
  ///
  /// In es, this message translates to:
  /// **'Pasos habituales al día (opcional)'**
  String get budgetStepCount;

  /// No description provided for @budgetStepsHint.
  ///
  /// In es, this message translates to:
  /// **'Excluye entrenos y actividad manual. Si lo dejas vacío, se usa el nivel de tu perfil: {level}.'**
  String budgetStepsHint(String level);

  /// No description provided for @budgetStepRange.
  ///
  /// In es, this message translates to:
  /// **'Indica entre 0 y 50 000 pasos o deja el campo vacío.'**
  String get budgetStepRange;

  /// No description provided for @budgetPhysicalWork.
  ///
  /// In es, this message translates to:
  /// **'Esfuerzo físico aparte de los pasos'**
  String get budgetPhysicalWork;

  /// No description provided for @budgetWorkNone.
  ///
  /// In es, this message translates to:
  /// **'Ninguno o ligero'**
  String get budgetWorkNone;

  /// No description provided for @budgetWorkModerate.
  ///
  /// In es, this message translates to:
  /// **'Moderado · mover cargas a ratos'**
  String get budgetWorkModerate;

  /// No description provided for @budgetWorkHeavy.
  ///
  /// In es, this message translates to:
  /// **'Alto · trabajo manual intenso'**
  String get budgetWorkHeavy;

  /// No description provided for @budgetCredit.
  ///
  /// In es, this message translates to:
  /// **'Calorías del entreno que se suman a la meta'**
  String get budgetCredit;

  /// No description provided for @budgetCreditAuto.
  ///
  /// In es, this message translates to:
  /// **'Automático según confianza y objetivo'**
  String get budgetCreditAuto;

  /// No description provided for @budgetCreditHint.
  ///
  /// In es, this message translates to:
  /// **'El gasto mostrado no cambia. En automático se suma entre el 70 % y el 100 % según los datos de cada sesión y tu objetivo.'**
  String get budgetCreditHint;

  /// No description provided for @budgetCreditLow.
  ///
  /// In es, this message translates to:
  /// **'Sumar poco o nada puede dejarte sin energía suficiente para recuperarte.'**
  String get budgetCreditLow;

  /// No description provided for @budgetStrengthHint.
  ///
  /// In es, this message translates to:
  /// **'Elige 0 % para trabajar la fuerza sin buscar un aumento de peso.'**
  String get budgetStrengthHint;

  /// No description provided for @budgetUncalibrated.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento sin entrenos'**
  String get budgetUncalibrated;

  /// No description provided for @budgetSaveFailed.
  ///
  /// In es, this message translates to:
  /// **'No se guardó el cambio. Revisa tu conexión y vuelve a intentarlo.'**
  String get budgetSaveFailed;

  /// No description provided for @adaptiveBudgetTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajuste por tendencia'**
  String get adaptiveBudgetTitle;

  /// No description provided for @adaptiveDataProgress.
  ///
  /// In es, this message translates to:
  /// **'{days} días de comida · {weights} días con pesaje · {span} días de seguimiento'**
  String adaptiveDataProgress(int days, int weights, int span);

  /// No description provided for @adaptiveDataHint.
  ///
  /// In es, this message translates to:
  /// **'Necesitamos de 21 a 28 días, al menos 14 con registros de comida suficientes y 6 con pesajes repartidos. Las fluctuaciones grandes pueden retrasar la estimación.'**
  String get adaptiveDataHint;

  /// No description provided for @adaptiveEstimate.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento estimado por tendencia: {kcal} kcal/día'**
  String adaptiveEstimate(int kcal);

  /// No description provided for @adaptiveProposal.
  ///
  /// In es, this message translates to:
  /// **'Ajuste gradual: mantenimiento de {maintenance} kcal y meta de {goal} kcal al día.'**
  String adaptiveProposal(int maintenance, int goal);

  /// No description provided for @adaptiveActivityIncluded.
  ///
  /// In es, this message translates to:
  /// **'El mantenimiento por tendencia ya incluye entrenos y actividades manuales. No se suman de nuevo.'**
  String get adaptiveActivityIncluded;

  /// No description provided for @adaptiveCooldown.
  ///
  /// In es, this message translates to:
  /// **'Puedes aplicar otro ajuste pasados 7 días desde el último cambio.'**
  String get adaptiveCooldown;

  /// No description provided for @adaptiveApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar ajuste'**
  String get adaptiveApply;

  /// No description provided for @adaptiveActive.
  ///
  /// In es, this message translates to:
  /// **'Usar mantenimiento por tendencia'**
  String get adaptiveActive;

  /// No description provided for @adaptiveDisable.
  ///
  /// In es, this message translates to:
  /// **'Desactívalo y guarda para volver a la fórmula y sumar actividad por separado.'**
  String get adaptiveDisable;

  /// No description provided for @calorieBudgetEditorTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto calórico'**
  String get calorieBudgetEditorTitle;

  /// No description provided for @calorieBudgetCurrentGoal.
  ///
  /// In es, this message translates to:
  /// **'Tu objetivo actual'**
  String get calorieBudgetCurrentGoal;

  /// No description provided for @calorieBudgetEditorSubtitleDeficit.
  ///
  /// In es, this message translates to:
  /// **'Sube el déficit para bajar calorías; bájalo para comer un poco más manteniendo la pérdida de grasa.'**
  String get calorieBudgetEditorSubtitleDeficit;

  /// No description provided for @calorieBudgetEditorSubtitleSurplus.
  ///
  /// In es, this message translates to:
  /// **'Sube el superávit para aumentar calorías y favorecer ganancia muscular.'**
  String get calorieBudgetEditorSubtitleSurplus;

  /// No description provided for @calorieBudgetEditorSubtitleMaintenance.
  ///
  /// In es, this message translates to:
  /// **'Ajusta ligeramente arriba o abajo del mantenimiento según cómo te sientas.'**
  String get calorieBudgetEditorSubtitleMaintenance;

  /// No description provided for @calorieBudgetTdeeLabel.
  ///
  /// In es, this message translates to:
  /// **'Gasto diario estimado (TDEE)'**
  String get calorieBudgetTdeeLabel;

  /// No description provided for @calorieBudgetDeficitSliderTitle.
  ///
  /// In es, this message translates to:
  /// **'Intensidad del déficit'**
  String get calorieBudgetDeficitSliderTitle;

  /// No description provided for @calorieBudgetSurplusSliderTitle.
  ///
  /// In es, this message translates to:
  /// **'Intensidad del superávit'**
  String get calorieBudgetSurplusSliderTitle;

  /// No description provided for @calorieBudgetMaintenanceSliderTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajuste fino'**
  String get calorieBudgetMaintenanceSliderTitle;

  /// No description provided for @calorieBudgetSliderLessCalories.
  ///
  /// In es, this message translates to:
  /// **'Menos kcal'**
  String get calorieBudgetSliderLessCalories;

  /// No description provided for @calorieBudgetSliderMoreCalories.
  ///
  /// In es, this message translates to:
  /// **'Más kcal'**
  String get calorieBudgetSliderMoreCalories;

  /// No description provided for @calorieBudgetSliderLessDeficit.
  ///
  /// In es, this message translates to:
  /// **'Menos déficit'**
  String get calorieBudgetSliderLessDeficit;

  /// No description provided for @calorieBudgetSliderMoreDeficit.
  ///
  /// In es, this message translates to:
  /// **'Más déficit'**
  String get calorieBudgetSliderMoreDeficit;

  /// No description provided for @calorieBudgetSliderLessSurplus.
  ///
  /// In es, this message translates to:
  /// **'Menos superávit'**
  String get calorieBudgetSliderLessSurplus;

  /// No description provided for @calorieBudgetSliderMoreSurplus.
  ///
  /// In es, this message translates to:
  /// **'Más superávit'**
  String get calorieBudgetSliderMoreSurplus;

  /// No description provided for @calorieBudgetDeficitIntensity.
  ///
  /// In es, this message translates to:
  /// **'{percent}% déficit'**
  String calorieBudgetDeficitIntensity(int percent);

  /// No description provided for @calorieBudgetSurplusIntensity.
  ///
  /// In es, this message translates to:
  /// **'{percent}% superávit'**
  String calorieBudgetSurplusIntensity(int percent);

  /// No description provided for @calorieBudgetCaloriesRemoved.
  ///
  /// In es, this message translates to:
  /// **'−{kcal} kcal bajo tu TDEE'**
  String calorieBudgetCaloriesRemoved(int kcal);

  /// No description provided for @calorieBudgetCaloriesAdded.
  ///
  /// In es, this message translates to:
  /// **'+{kcal} kcal sobre tu TDEE'**
  String calorieBudgetCaloriesAdded(int kcal);

  /// No description provided for @calorieBudgetMaintenanceDelta.
  ///
  /// In es, this message translates to:
  /// **'{signed} kcal vs mantenimiento'**
  String calorieBudgetMaintenanceDelta(String signed);

  /// No description provided for @calorieBudgetAdjustmentLabel.
  ///
  /// In es, this message translates to:
  /// **'Ajuste'**
  String get calorieBudgetAdjustmentLabel;

  /// No description provided for @calorieBudgetResultLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu presupuesto base'**
  String get calorieBudgetResultLabel;

  /// No description provided for @calorieBudgetDeficitMode.
  ///
  /// In es, this message translates to:
  /// **'Déficit calórico'**
  String get calorieBudgetDeficitMode;

  /// No description provided for @calorieBudgetSurplusMode.
  ///
  /// In es, this message translates to:
  /// **'Superávit calórico'**
  String get calorieBudgetSurplusMode;

  /// No description provided for @calorieBudgetMaintenanceMode.
  ///
  /// In es, this message translates to:
  /// **'Mantenimiento'**
  String get calorieBudgetMaintenanceMode;

  /// No description provided for @calorieBudgetKcalDelta.
  ///
  /// In es, this message translates to:
  /// **'{kcal} kcal'**
  String calorieBudgetKcalDelta(int kcal);

  /// No description provided for @calorieBudgetPercentLabel.
  ///
  /// In es, this message translates to:
  /// **'{percent}%'**
  String calorieBudgetPercentLabel(int percent);

  /// No description provided for @calorieBudgetResetRecommended.
  ///
  /// In es, this message translates to:
  /// **'Restaurar recomendado ({label})'**
  String calorieBudgetResetRecommended(String label);

  /// No description provided for @calorieBudgetSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar presupuesto'**
  String get calorieBudgetSave;

  /// No description provided for @calorieBudgetBmrRequired.
  ///
  /// In es, this message translates to:
  /// **'Completa peso, altura, edad y género en tu perfil para calcular tu presupuesto.'**
  String get calorieBudgetBmrRequired;

  /// No description provided for @calorieBudgetWarnWrongDirectionDeficit.
  ///
  /// In es, this message translates to:
  /// **'Para pérdida de grasa necesitas un déficit (porcentaje negativo).'**
  String get calorieBudgetWarnWrongDirectionDeficit;

  /// No description provided for @calorieBudgetWarnDeficitTooSmall.
  ///
  /// In es, this message translates to:
  /// **'El déficit es muy pequeño ({kcal} kcal). Se recomienda al menos 100 kcal/día para ver progreso.'**
  String calorieBudgetWarnDeficitTooSmall(int kcal);

  /// No description provided for @calorieBudgetWarnDeficitTooAggressive.
  ///
  /// In es, this message translates to:
  /// **'Déficit muy agresivo. Puede afectar energía y recuperación.'**
  String get calorieBudgetWarnDeficitTooAggressive;

  /// No description provided for @calorieBudgetWarnWrongDirectionSurplus.
  ///
  /// In es, this message translates to:
  /// **'El ajuste está fuera del rango de tu objetivo.'**
  String get calorieBudgetWarnWrongDirectionSurplus;

  /// No description provided for @calorieBudgetWarnSurplusTooSmall.
  ///
  /// In es, this message translates to:
  /// **'El superávit es muy pequeño ({kcal} kcal). Se recomienda al menos 100 kcal/día.'**
  String calorieBudgetWarnSurplusTooSmall(int kcal);

  /// No description provided for @calorieBudgetWarnSurplusTooHigh.
  ///
  /// In es, this message translates to:
  /// **'Superávit elevado. Un exceso grande puede aumentar grasa corporal.'**
  String get calorieBudgetWarnSurplusTooHigh;

  /// No description provided for @calorieBudgetWarnMaintenanceDrift.
  ///
  /// In es, this message translates to:
  /// **'Estás lejos del mantenimiento. Considera alinear con tu objetivo actual.'**
  String get calorieBudgetWarnMaintenanceDrift;

  /// No description provided for @foodMealsTitle.
  ///
  /// In es, this message translates to:
  /// **'Comidas del día'**
  String get foodMealsTitle;

  /// No description provided for @foodWaterTitle.
  ///
  /// In es, this message translates to:
  /// **'Agua'**
  String get foodWaterTitle;

  /// No description provided for @foodWaterAddGlass.
  ///
  /// In es, this message translates to:
  /// **'Agregar vaso ({amount})'**
  String foodWaterAddGlass(String amount);

  /// No description provided for @foodWaterAddCustom.
  ///
  /// In es, this message translates to:
  /// **'Agregar cantidad personalizada'**
  String get foodWaterAddCustom;

  /// No description provided for @foodWaterCustomTitle.
  ///
  /// In es, this message translates to:
  /// **'Cantidad de agua'**
  String get foodWaterCustomTitle;

  /// No description provided for @foodWaterCustomHint.
  ///
  /// In es, this message translates to:
  /// **'ml'**
  String get foodWaterCustomHint;

  /// No description provided for @foodWaterCustomHintOz.
  ///
  /// In es, this message translates to:
  /// **'oz'**
  String get foodWaterCustomHintOz;

  /// No description provided for @foodWaterCustomInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ingresa entre 1 y 5000 ml.'**
  String get foodWaterCustomInvalid;

  /// No description provided for @foodWaterCustomInvalidOz.
  ///
  /// In es, this message translates to:
  /// **'Ingresa entre 0.1 y 169 oz.'**
  String get foodWaterCustomInvalidOz;

  /// No description provided for @foodWaterCustomConfirm.
  ///
  /// In es, this message translates to:
  /// **'Agregar'**
  String get foodWaterCustomConfirm;

  /// No description provided for @foodWaterUnitLiters.
  ///
  /// In es, this message translates to:
  /// **'L'**
  String get foodWaterUnitLiters;

  /// No description provided for @foodWaterUnitOz.
  ///
  /// In es, this message translates to:
  /// **'oz'**
  String get foodWaterUnitOz;

  /// No description provided for @foodWaterUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer último vaso'**
  String get foodWaterUndo;

  /// No description provided for @foodWaterOfGoal.
  ///
  /// In es, this message translates to:
  /// **'de {goal}'**
  String foodWaterOfGoal(String goal);

  /// No description provided for @foodWaterGlassesLogged.
  ///
  /// In es, this message translates to:
  /// **'{count} vasos'**
  String foodWaterGlassesLogged(int count);

  /// No description provided for @foodWaterGoalHint.
  ///
  /// In es, this message translates to:
  /// **'Meta según tu peso y perfil.'**
  String get foodWaterGoalHint;

  /// No description provided for @foodWaterGoalFallbackHint.
  ///
  /// In es, this message translates to:
  /// **'Añade tu peso en Perfil para una meta personalizada.'**
  String get foodWaterGoalFallbackHint;

  /// No description provided for @foodActivitiesTitle.
  ///
  /// In es, this message translates to:
  /// **'Actividades del día'**
  String get foodActivitiesTitle;

  /// No description provided for @foodActivityManual.
  ///
  /// In es, this message translates to:
  /// **'Actividades manuales'**
  String get foodActivityManual;

  /// No description provided for @foodActivityAdd.
  ///
  /// In es, this message translates to:
  /// **'Agregar actividad'**
  String get foodActivityAdd;

  /// No description provided for @foodActivityAddHint.
  ///
  /// In es, this message translates to:
  /// **'Registra entrenos u otras actividades que no hayas documentado en FORGEN.'**
  String get foodActivityAddHint;

  /// No description provided for @foodActivityName.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la actividad'**
  String get foodActivityName;

  /// No description provided for @foodActivityNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Caminata, yoga, fútbol…'**
  String get foodActivityNameHint;

  /// No description provided for @foodActivityNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para la actividad.'**
  String get foodActivityNameRequired;

  /// No description provided for @foodActivityCalories.
  ///
  /// In es, this message translates to:
  /// **'Calorías quemadas'**
  String get foodActivityCalories;

  /// No description provided for @foodActivityCaloriesHint.
  ///
  /// In es, this message translates to:
  /// **'150'**
  String get foodActivityCaloriesHint;

  /// No description provided for @foodActivityCaloriesInvalid.
  ///
  /// In es, this message translates to:
  /// **'Indica calorías entre 1 y 9999.'**
  String get foodActivityCaloriesInvalid;

  /// No description provided for @foodActivitySave.
  ///
  /// In es, this message translates to:
  /// **'Guardar actividad'**
  String get foodActivitySave;

  /// No description provided for @foodManualActivityBonus.
  ///
  /// In es, this message translates to:
  /// **'+{count} kcal por actividades manuales'**
  String foodManualActivityBonus(int count);

  /// No description provided for @mealBreakfast.
  ///
  /// In es, this message translates to:
  /// **'Desayuno'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In es, this message translates to:
  /// **'Almuerzo'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In es, this message translates to:
  /// **'Cena'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In es, this message translates to:
  /// **'Otros'**
  String get mealSnack;

  /// No description provided for @foodBmrMissingHint.
  ///
  /// In es, this message translates to:
  /// **'Completa tu peso y datos en Perfil para calcular tu objetivo calórico personalizado.'**
  String get foodBmrMissingHint;

  /// No description provided for @foodSearchHint.
  ///
  /// In es, this message translates to:
  /// **'Filtrar alimentos registrados'**
  String get foodSearchHint;

  /// No description provided for @foodModeBarcode.
  ///
  /// In es, this message translates to:
  /// **'Código'**
  String get foodModeBarcode;

  /// No description provided for @foodModeSearch.
  ///
  /// In es, this message translates to:
  /// **'Buscar'**
  String get foodModeSearch;

  /// No description provided for @foodModePhoto.
  ///
  /// In es, this message translates to:
  /// **'Foto'**
  String get foodModePhoto;

  /// No description provided for @foodModeQuick.
  ///
  /// In es, this message translates to:
  /// **'Rápido'**
  String get foodModeQuick;

  /// No description provided for @foodModeManual.
  ///
  /// In es, this message translates to:
  /// **'Manual'**
  String get foodModeManual;

  /// No description provided for @foodRecentSearches.
  ///
  /// In es, this message translates to:
  /// **'Alimentos recientes'**
  String get foodRecentSearches;

  /// No description provided for @foodNoRecent.
  ///
  /// In es, this message translates to:
  /// **'Aún no has registrado alimentos.'**
  String get foodNoRecent;

  /// No description provided for @foodCatalogSection.
  ///
  /// In es, this message translates to:
  /// **'Catálogo FORGEN'**
  String get foodCatalogSection;

  /// No description provided for @foodCatalogNoResults.
  ///
  /// In es, this message translates to:
  /// **'Sin resultados. Prueba con otro nombre o usa Rápido con IA.'**
  String get foodCatalogNoResults;

  /// No description provided for @foodPackagedSection.
  ///
  /// In es, this message translates to:
  /// **'Productos empacados'**
  String get foodPackagedSection;

  /// No description provided for @foodAiFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo estimar el alimento. Revisa tu API key o intenta de nuevo.'**
  String get foodAiFailed;

  /// No description provided for @foodBarcodeNotFound.
  ///
  /// In es, this message translates to:
  /// **'Producto no encontrado en la base de datos.'**
  String get foodBarcodeNotFound;

  /// No description provided for @foodBarcodeRegisterOffer.
  ///
  /// In es, this message translates to:
  /// **'Puedes registrarlo con una foto de la tabla nutricional y otra del frente. Las fotos solo se usan para comprobar los datos y no se guardan.'**
  String get foodBarcodeRegisterOffer;

  /// No description provided for @foodBarcodeRegisterAction.
  ///
  /// In es, this message translates to:
  /// **'Registrar producto'**
  String get foodBarcodeRegisterAction;

  /// No description provided for @foodBarcodeRegisterTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar producto'**
  String get foodBarcodeRegisterTitle;

  /// No description provided for @foodBarcodeRegisterHint.
  ///
  /// In es, this message translates to:
  /// **'FORGEN toma el nombre de la foto del frente y comprueba que la tabla nutricional se lea bien.'**
  String get foodBarcodeRegisterHint;

  /// No description provided for @foodBarcodeRegisterName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del producto'**
  String get foodBarcodeRegisterName;

  /// No description provided for @foodBarcodeRegisterNutrition.
  ///
  /// In es, this message translates to:
  /// **'Tabla nutricional'**
  String get foodBarcodeRegisterNutrition;

  /// No description provided for @foodBarcodeRegisterFront.
  ///
  /// In es, this message translates to:
  /// **'Frente del producto'**
  String get foodBarcodeRegisterFront;

  /// No description provided for @foodBarcodeRegisterRetake.
  ///
  /// In es, this message translates to:
  /// **'Tomar otra foto'**
  String get foodBarcodeRegisterRetake;

  /// No description provided for @foodBarcodeRegisterReading.
  ///
  /// In es, this message translates to:
  /// **'FORGEN está revisando las fotos…'**
  String get foodBarcodeRegisterReading;

  /// No description provided for @foodBarcodeRegisterMissing.
  ///
  /// In es, this message translates to:
  /// **'Toma las dos fotos.'**
  String get foodBarcodeRegisterMissing;

  /// No description provided for @foodBarcodeRegisterUnreadable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer la tabla nutricional. Tómala de cerca, con luz y sin recortar los números.'**
  String get foodBarcodeRegisterUnreadable;

  /// No description provided for @foodBarcodeRegisterFrontUnread.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el nombre en el frente del producto.'**
  String get foodBarcodeRegisterFrontUnread;

  /// No description provided for @foodBarcodeRegisterNameMismatch.
  ///
  /// In es, this message translates to:
  /// **'El nombre no coincide con el que se lee en el frente del empaque.'**
  String get foodBarcodeRegisterNameMismatch;

  /// No description provided for @foodBarcodeRegisterRejected.
  ///
  /// In es, this message translates to:
  /// **'Ese nombre no se puede usar.'**
  String get foodBarcodeRegisterRejected;

  /// No description provided for @foodBarcodeRegisterFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el producto. Inténtalo de nuevo.'**
  String get foodBarcodeRegisterFailed;

  /// No description provided for @foodBarcodeHint.
  ///
  /// In es, this message translates to:
  /// **'Apunta la cámara al código de barras del empaque.'**
  String get foodBarcodeHint;

  /// No description provided for @foodBarcodeCameraDenied.
  ///
  /// In es, this message translates to:
  /// **'Se necesita permiso de cámara para escanear códigos.'**
  String get foodBarcodeCameraDenied;

  /// No description provided for @foodBarcodeUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Este dispositivo no tiene cámara compatible con el escáner.'**
  String get foodBarcodeUnsupported;

  /// No description provided for @foodBarcodeGenericError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la cámara. Revisa permisos o prueba en un dispositivo físico.'**
  String get foodBarcodeGenericError;

  /// No description provided for @foodBarcodeRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get foodBarcodeRetry;

  /// No description provided for @foodBarcodeOpenSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes de la app'**
  String get foodBarcodeOpenSettings;

  /// No description provided for @foodBarcodePhotoAction.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get foodBarcodePhotoAction;

  /// No description provided for @foodBarcodeGalleryAction.
  ///
  /// In es, this message translates to:
  /// **'Galería'**
  String get foodBarcodeGalleryAction;

  /// No description provided for @foodBarcodePhotoFallback.
  ///
  /// In es, this message translates to:
  /// **'Si el visor en vivo no arranca, escanea desde una foto o la galería.'**
  String get foodBarcodePhotoFallback;

  /// No description provided for @foodBarcodeNotDetectedInPhoto.
  ///
  /// In es, this message translates to:
  /// **'No se detectó código de barras en la imagen. Acerca más el empaque e intenta de nuevo.'**
  String get foodBarcodeNotDetectedInPhoto;

  /// No description provided for @foodBarcodeLookupFailed.
  ///
  /// In es, this message translates to:
  /// **'Error al consultar el código. Revisa tu conexión.'**
  String get foodBarcodeLookupFailed;

  /// No description provided for @foodPer100gNote.
  ///
  /// In es, this message translates to:
  /// **'Los valores nutricionales se calculan por cada 100 g/ml.'**
  String get foodPer100gNote;

  /// No description provided for @foodQuickAddHint.
  ///
  /// In es, this message translates to:
  /// **'Describe lo que estás comiendo y la IA calculará calorías y macros.'**
  String get foodQuickAddHint;

  /// No description provided for @foodQuickAddSpecificityHint.
  ///
  /// In es, this message translates to:
  /// **'Entre más específico seas, más precisa será la IA.'**
  String get foodQuickAddSpecificityHint;

  /// No description provided for @foodQuickAddPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Ej.: 2 huevos revueltos con 2 cucharadas de queso cottage y una rebanada de pan integral\n\nEj2.: 120 g de pechuga de pollo a la parrilla y 50 g de arroz blanco con cebolla'**
  String get foodQuickAddPlaceholder;

  /// No description provided for @foodQuickAddAction.
  ///
  /// In es, this message translates to:
  /// **'Estimar con IA'**
  String get foodQuickAddAction;

  /// No description provided for @foodQuickAddDictate.
  ///
  /// In es, this message translates to:
  /// **'Dictar'**
  String get foodQuickAddDictate;

  /// No description provided for @foodQuickAddDictateListening.
  ///
  /// In es, this message translates to:
  /// **'Te estoy escuchando… Habla ahora.'**
  String get foodQuickAddDictateListening;

  /// No description provided for @foodQuickAddDictatePreparing.
  ///
  /// In es, this message translates to:
  /// **'Preparando micrófono…'**
  String get foodQuickAddDictatePreparing;

  /// No description provided for @foodQuickAddDictateStop.
  ///
  /// In es, this message translates to:
  /// **'Detener dictado'**
  String get foodQuickAddDictateStop;

  /// No description provided for @foodQuickAddDictateUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El dictado no está disponible en este dispositivo.'**
  String get foodQuickAddDictateUnavailable;

  /// No description provided for @foodQuickAddDictateLocaleUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No hay reconocimiento de voz en español en el teléfono. Instala el paquete de idioma en Ajustes del sistema o dicta con el teclado Samsung.'**
  String get foodQuickAddDictateLocaleUnavailable;

  /// No description provided for @foodQuickAddDictatePermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Activa el permiso de micrófono para dictar.'**
  String get foodQuickAddDictatePermissionDenied;

  /// No description provided for @foodQuickAddVoiceNote.
  ///
  /// In es, this message translates to:
  /// **'Nota de voz'**
  String get foodQuickAddVoiceNote;

  /// No description provided for @foodQuickAddVoiceNoteHint.
  ///
  /// In es, this message translates to:
  /// **'Graba hasta 15 s y la IA transcribirá tu comida.'**
  String get foodQuickAddVoiceNoteHint;

  /// No description provided for @foodQuickAddVoiceNoteRecording.
  ///
  /// In es, this message translates to:
  /// **'Grabando… {seconds}s / 15 s'**
  String foodQuickAddVoiceNoteRecording(int seconds);

  /// No description provided for @foodQuickAddVoiceNoteStop.
  ///
  /// In es, this message translates to:
  /// **'Detener y enviar'**
  String get foodQuickAddVoiceNoteStop;

  /// No description provided for @foodQuickAddVoiceNoteProcessing.
  ///
  /// In es, this message translates to:
  /// **'Transcribiendo nota de voz…'**
  String get foodQuickAddVoiceNoteProcessing;

  /// No description provided for @foodQuickAddVoiceNoteFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo transcribir la nota de voz. Intenta de nuevo o escribe la comida.'**
  String get foodQuickAddVoiceNoteFailed;

  /// No description provided for @foodQuickAddVoiceNoteUnavailable.
  ///
  /// In es, this message translates to:
  /// **'La nota de voz no está disponible en este dispositivo.'**
  String get foodQuickAddVoiceNoteUnavailable;

  /// No description provided for @foodQuickAddVoiceNoteUnsupportedProvider.
  ///
  /// In es, this message translates to:
  /// **'Las notas de voz requieren OpenAI o Gemini configurado en tu perfil.'**
  String get foodQuickAddVoiceNoteUnsupportedProvider;

  /// No description provided for @foodManualAddHint.
  ///
  /// In es, this message translates to:
  /// **'Introduce los datos de una porción. Se guardará en tu dispositivo para reutilizarlo.'**
  String get foodManualAddHint;

  /// No description provided for @foodManualAddAction.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get foodManualAddAction;

  /// No description provided for @foodManualSavedFoods.
  ///
  /// In es, this message translates to:
  /// **'Guardados en este dispositivo'**
  String get foodManualSavedFoods;

  /// No description provided for @foodManualNoSaved.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes alimentos manuales guardados.'**
  String get foodManualNoSaved;

  /// No description provided for @foodManualNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre del alimento.'**
  String get foodManualNameRequired;

  /// No description provided for @foodManualCaloriesRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce calorías mayores que cero.'**
  String get foodManualCaloriesRequired;

  /// No description provided for @foodManualGramsLabel.
  ///
  /// In es, this message translates to:
  /// **'gramos totales (g)'**
  String get foodManualGramsLabel;

  /// No description provided for @foodPortionUnit.
  ///
  /// In es, this message translates to:
  /// **'porción'**
  String get foodPortionUnit;

  /// No description provided for @foodManualQuantityHint.
  ///
  /// In es, this message translates to:
  /// **'Ajusta las porciones; calorías y macros se recalculan solos.'**
  String get foodManualQuantityHint;

  /// No description provided for @foodPhotoHint.
  ///
  /// In es, this message translates to:
  /// **'Toma una foto de tu plato. La IA identificará los alimentos y sugerirá los macros.'**
  String get foodPhotoHint;

  /// No description provided for @foodPhotoAction.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto'**
  String get foodPhotoAction;

  /// No description provided for @foodPhotoGalleryAction.
  ///
  /// In es, this message translates to:
  /// **'Elegir de galería'**
  String get foodPhotoGalleryAction;

  /// No description provided for @foodPhotoReferenceCaption.
  ///
  /// In es, this message translates to:
  /// **'Esta foto se usa al recalcular con IA'**
  String get foodPhotoReferenceCaption;

  /// No description provided for @foodPhotoTapToExpand.
  ///
  /// In es, this message translates to:
  /// **'Toca para ampliar'**
  String get foodPhotoTapToExpand;

  /// No description provided for @foodPhotoContextTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Quieres añadir contexto?'**
  String get foodPhotoContextTitle;

  /// No description provided for @foodPhotoContextHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional. Por ejemplo: aceite, salsa, el peso exacto o un ingrediente que no se ve bien.'**
  String get foodPhotoContextHint;

  /// No description provided for @foodPhotoContextPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Ej.: lleva 1 cucharada de aceite y el pollo era a la plancha'**
  String get foodPhotoContextPlaceholder;

  /// No description provided for @foodPhotoContextAnalyze.
  ///
  /// In es, this message translates to:
  /// **'Analizar'**
  String get foodPhotoContextAnalyze;

  /// No description provided for @foodQuantityLabel.
  ///
  /// In es, this message translates to:
  /// **'Cantidad ({unit})'**
  String foodQuantityLabel(String unit);

  /// No description provided for @foodNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get foodNameLabel;

  /// No description provided for @foodNameHint.
  ///
  /// In es, this message translates to:
  /// **'ej. Pechuga a la plancha con arroz y brócoli'**
  String get foodNameHint;

  /// No description provided for @foodMacrosAutoHint.
  ///
  /// In es, this message translates to:
  /// **'Ajusta los gramos; calorías y macros se recalculan solos.'**
  String get foodMacrosAutoHint;

  /// No description provided for @foodAiCorrectionHint.
  ///
  /// In es, this message translates to:
  /// **'¿La IA se equivocó?'**
  String get foodAiCorrectionHint;

  /// No description provided for @foodAiCorrectionPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Ej.: eran 3 tortillas, no 2, y cada una tiene 56 kcal'**
  String get foodAiCorrectionPlaceholder;

  /// No description provided for @foodAiCorrectionAction.
  ///
  /// In es, this message translates to:
  /// **'Recalcular con IA'**
  String get foodAiCorrectionAction;

  /// No description provided for @foodAnalyzing.
  ///
  /// In es, this message translates to:
  /// **'Analizando…'**
  String get foodAnalyzing;

  /// No description provided for @foodDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Detalle nutricional'**
  String get foodDetailTitle;

  /// No description provided for @foodAddThis.
  ///
  /// In es, this message translates to:
  /// **'Añadir alimento'**
  String get foodAddThis;

  /// No description provided for @foodServingLabel.
  ///
  /// In es, this message translates to:
  /// **'Porción'**
  String get foodServingLabel;

  /// No description provided for @foodCaloriesLabel.
  ///
  /// In es, this message translates to:
  /// **'Calorías (kcal)'**
  String get foodCaloriesLabel;

  /// No description provided for @foodIngredients.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get foodIngredients;

  /// No description provided for @foodIngredientBreakdownHint.
  ///
  /// In es, this message translates to:
  /// **'Peso estimado por componente — corrige abajo si algo no cuadra'**
  String get foodIngredientBreakdownHint;

  /// No description provided for @foodIngredientGrams.
  ///
  /// In es, this message translates to:
  /// **'~{grams} g'**
  String foodIngredientGrams(String grams);

  /// No description provided for @foodIngredientTotalGrams.
  ///
  /// In es, this message translates to:
  /// **'Total estimado · ~{grams} g'**
  String foodIngredientTotalGrams(String grams);

  /// No description provided for @macroProtein.
  ///
  /// In es, this message translates to:
  /// **'Proteína'**
  String get macroProtein;

  /// No description provided for @macroFat.
  ///
  /// In es, this message translates to:
  /// **'Grasa'**
  String get macroFat;

  /// No description provided for @macroCarbs.
  ///
  /// In es, this message translates to:
  /// **'Carbohidratos'**
  String get macroCarbs;

  /// No description provided for @macroFiber.
  ///
  /// In es, this message translates to:
  /// **'Fibra'**
  String get macroFiber;

  /// No description provided for @foodMealGoalPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'{eaten} / {goal} kcal'**
  String foodMealGoalPlaceholder(int eaten, int goal);

  /// No description provided for @routineExerciseSets.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get routineExerciseSets;

  /// No description provided for @routineExerciseWeight.
  ///
  /// In es, this message translates to:
  /// **'Peso ({unit})'**
  String routineExerciseWeight(String unit);

  /// No description provided for @routineAddSet.
  ///
  /// In es, this message translates to:
  /// **'Añadir serie'**
  String get routineAddSet;

  /// No description provided for @routineSetNumber.
  ///
  /// In es, this message translates to:
  /// **'Ser. {number}'**
  String routineSetNumber(int number);

  /// No description provided for @dailyTipOfDayTitle.
  ///
  /// In es, this message translates to:
  /// **'Tip del día'**
  String get dailyTipOfDayTitle;

  /// No description provided for @dailyTipCategoryTip.
  ///
  /// In es, this message translates to:
  /// **'Consejo'**
  String get dailyTipCategoryTip;

  /// No description provided for @dailyTipCategoryMyth.
  ///
  /// In es, this message translates to:
  /// **'Mito desmentido'**
  String get dailyTipCategoryMyth;

  /// No description provided for @dailyTipGotIt.
  ///
  /// In es, this message translates to:
  /// **'Entendido'**
  String get dailyTipGotIt;

  /// No description provided for @dailyTip_general_doms.
  ///
  /// In es, this message translates to:
  /// **'Sentir el músculo resentido al día siguiente no dice si el entrenamiento fue bueno. Puedes mejorar sin ese dolor intenso.'**
  String get dailyTip_general_doms;

  /// No description provided for @dailyTip_general_sweat.
  ///
  /// In es, this message translates to:
  /// **'Sudar más no quema más grasa. El sudor es sobre todo agua y sales; importa el esfuerzo y tu balance calórico.'**
  String get dailyTip_general_sweat;

  /// No description provided for @dailyTip_general_sleep.
  ///
  /// In es, this message translates to:
  /// **'Dormir entre 7 y 9 horas ayuda a recuperar músculo, regular el apetito y rendir mejor.'**
  String get dailyTip_general_sleep;

  /// No description provided for @dailyTip_general_spot.
  ///
  /// In es, this message translates to:
  /// **'No puedes quemar grasa solo en el abdomen haciendo abdominales. La grasa baja en todo el cuerpo según genética y déficit calórico.'**
  String get dailyTip_general_spot;

  /// No description provided for @dailyTip_general_progressive.
  ///
  /// In es, this message translates to:
  /// **'La sobrecarga progresiva — más peso, repeticiones o series con el tiempo — es la base para mejorar.'**
  String get dailyTip_general_progressive;

  /// No description provided for @dailyTip_general_bulky.
  ///
  /// In es, this message translates to:
  /// **'Levantar pesas no hace que la mayoría de mujeres se vean muy musculosas de la noche a la mañana. Ganar mucho músculo lleva años y mucho volumen.'**
  String get dailyTip_general_bulky;

  /// No description provided for @dailyTip_general_warmup.
  ///
  /// In es, this message translates to:
  /// **'Calentar 5–10 minutos con movimientos específicos reduce lesiones y mejora la calidad de tus series.'**
  String get dailyTip_general_warmup;

  /// No description provided for @dailyTip_general_carbs_night.
  ///
  /// In es, this message translates to:
  /// **'Los carbohidratos por la noche no engordan por la hora. Lo que cuenta es el total de calorías del día.'**
  String get dailyTip_general_carbs_night;

  /// No description provided for @dailyTip_general_hydration.
  ///
  /// In es, this message translates to:
  /// **'Incluso una deshidratación leve puede bajar tu fuerza y concentración. Bebe agua durante el día, no solo en el gimnasio.'**
  String get dailyTip_general_hydration;

  /// No description provided for @dailyTip_general_stretch_cold.
  ///
  /// In es, this message translates to:
  /// **'Estirar en frío antes de levantar peso no protege mejor que un calentamiento activo con movimiento.'**
  String get dailyTip_general_stretch_cold;

  /// No description provided for @dailyTip_general_scale_daily.
  ///
  /// In es, this message translates to:
  /// **'El peso en la báscula varía por agua, sal y digestión. Fíjate en la tendencia semanal, no en un solo día.'**
  String get dailyTip_general_scale_daily;

  /// No description provided for @dailyTip_general_meal_timing.
  ///
  /// In es, this message translates to:
  /// **'No hace falta comer cada 3 horas para perder grasa o ganar músculo. Importa el total diario de calorías y proteína.'**
  String get dailyTip_general_meal_timing;

  /// No description provided for @dailyTip_general_detox.
  ///
  /// In es, this message translates to:
  /// **'Tu hígado y riñones ya depuran el cuerpo. Los jugos detox o tés milagro no reemplazan buena alimentación y descanso.'**
  String get dailyTip_general_detox;

  /// No description provided for @dailyTip_general_rest_days.
  ///
  /// In es, this message translates to:
  /// **'Los días de descanso no son tiempo perdido: ahí el cuerpo asimila gran parte del entrenamiento.'**
  String get dailyTip_general_rest_days;

  /// No description provided for @dailyTip_general_form_first.
  ///
  /// In es, this message translates to:
  /// **'Subir peso con mala técnica frena el progreso y aumenta el riesgo de lesión.'**
  String get dailyTip_general_form_first;

  /// No description provided for @dailyTip_general_steps.
  ///
  /// In es, this message translates to:
  /// **'Camina más en el día a día: esa actividad extra puede ayudar tanto como añadir cardio formal.'**
  String get dailyTip_general_steps;

  /// No description provided for @dailyTip_general_fasted_cardio.
  ///
  /// In es, this message translates to:
  /// **'Entrenar en ayunas no quema más grasa por arte de magia. Lo que importa es el déficit calórico total del día.'**
  String get dailyTip_general_fasted_cardio;

  /// No description provided for @dailyTip_general_bcaa.
  ///
  /// In es, this message translates to:
  /// **'Si ya comes suficiente proteína, los BCAA aportan poco extra. Prioriza comidas completas antes que suplementos sueltos.'**
  String get dailyTip_general_bcaa;

  /// No description provided for @dailyTip_general_creatine.
  ///
  /// In es, this message translates to:
  /// **'La creatina monohidrato está muy estudiada: suele mejorar fuerza y rendimiento en series repetidas, con buen perfil de seguridad.'**
  String get dailyTip_general_creatine;

  /// No description provided for @dailyTip_general_pain_vs_soreness.
  ///
  /// In es, this message translates to:
  /// **'La molestia muscular al día siguiente es normal; el dolor agudo, punzante o en la articulación no lo es. Aprende a distinguirlos.'**
  String get dailyTip_general_pain_vs_soreness;

  /// No description provided for @dailyTip_general_consistency.
  ///
  /// In es, this message translates to:
  /// **'Tres entrenamientos buenos por semana, todo el año, superan un mes perfecto que luego abandonas.'**
  String get dailyTip_general_consistency;

  /// No description provided for @dailyTip_general_track_progress.
  ///
  /// In es, this message translates to:
  /// **'Anotar pesos, repeticiones o tiempos te muestra progreso real cuando el espejo no cambia de un día para otro.'**
  String get dailyTip_general_track_progress;

  /// No description provided for @dailyTip_general_fiber.
  ///
  /// In es, this message translates to:
  /// **'Más fibra mejora la saciedad y la digestión. Frutas, legumbres y verduras ayudan a cumplir tus metas sin pasar hambre.'**
  String get dailyTip_general_fiber;

  /// No description provided for @dailyTip_general_toning_machines.
  ///
  /// In es, this message translates to:
  /// **'Las máquinas vibratorias de tonificar no sustituyen entrenar con carga progresiva y buena alimentación.'**
  String get dailyTip_general_toning_machines;

  /// No description provided for @dailyTip_general_sweat_detox.
  ///
  /// In es, this message translates to:
  /// **'Sudar en sauna o con chaleco no elimina toxinas ni grasa: solo pierdes agua que recuperarás al hidratarte.'**
  String get dailyTip_general_sweat_detox;

  /// No description provided for @dailyTip_hypertrophy_failure.
  ///
  /// In es, this message translates to:
  /// **'No hace falta llegar al fallo en cada serie. Dejar 1–3 repeticiones en reserva suele bastar para ganar músculo.'**
  String get dailyTip_hypertrophy_failure;

  /// No description provided for @dailyTip_hypertrophy_confusion.
  ///
  /// In es, this message translates to:
  /// **'No necesitas cambiar todos los ejercicios cada semana para confundir al músculo. Constancia y progresión importan más.'**
  String get dailyTip_hypertrophy_confusion;

  /// No description provided for @dailyTip_hypertrophy_protein.
  ///
  /// In es, this message translates to:
  /// **'La proteína total del día importa más que tomarla justo después del entreno.'**
  String get dailyTip_hypertrophy_protein;

  /// No description provided for @dailyTip_hypertrophy_compounds.
  ///
  /// In es, this message translates to:
  /// **'Prioriza ejercicios compuestos (sentadilla, peso muerto, press) y añade aislamiento donde haga falta.'**
  String get dailyTip_hypertrophy_compounds;

  /// No description provided for @dailyTip_hypertrophy_volume.
  ///
  /// In es, this message translates to:
  /// **'La mayoría progresa bien con unas 10–20 series efectivas por grupo muscular a la semana, bien repartidas.'**
  String get dailyTip_hypertrophy_volume;

  /// No description provided for @dailyTip_hypertrophy_tempo.
  ///
  /// In es, this message translates to:
  /// **'Las repeticiones ultra lentas no son obligatorias para ganar músculo. Controla el movimiento, pero no renuncies a subir carga.'**
  String get dailyTip_hypertrophy_tempo;

  /// No description provided for @dailyTip_hypertrophy_pump.
  ///
  /// In es, this message translates to:
  /// **'La congestión muscular se siente bien, pero no es la única señal de un buen entreno. Fuerza y volumen progresivo también cuentan.'**
  String get dailyTip_hypertrophy_pump;

  /// No description provided for @dailyTip_hypertrophy_frequency.
  ///
  /// In es, this message translates to:
  /// **'Trabajar cada músculo 2 veces por semana suele ser más eficiente que una sola sesión muy larga.'**
  String get dailyTip_hypertrophy_frequency;

  /// No description provided for @dailyTip_hypertrophy_eccentric.
  ///
  /// In es, this message translates to:
  /// **'La fase de bajada importa: controla el peso al bajar en lugar de dejar caer la barra.'**
  String get dailyTip_hypertrophy_eccentric;

  /// No description provided for @dailyTip_hypertrophy_mind_muscle.
  ///
  /// In es, this message translates to:
  /// **'Pensar en el músculo que trabajas puede ayudar en aislamiento, pero no reemplaza mover cargas suficientes en compuestos pesados.'**
  String get dailyTip_hypertrophy_mind_muscle;

  /// No description provided for @dailyTip_hypertrophy_deload.
  ///
  /// In es, this message translates to:
  /// **'Una semana con menos volumen cada 4–8 semanas puede ayudarte a superar estancamientos.'**
  String get dailyTip_hypertrophy_deload;

  /// No description provided for @dailyTip_hypertrophy_sleep_growth.
  ///
  /// In es, this message translates to:
  /// **'Gran parte de la recuperación muscular ocurre mientras duermes. Dormir poco frena tus ganancias aunque entrenes duro.'**
  String get dailyTip_hypertrophy_sleep_growth;

  /// No description provided for @dailyTip_strength_rest.
  ///
  /// In es, this message translates to:
  /// **'En series pesadas (3–6 repeticiones), descansar 2–4 minutos suele dar mejor resultado que apresurarse.'**
  String get dailyTip_strength_rest;

  /// No description provided for @dailyTip_strength_failure.
  ///
  /// In es, this message translates to:
  /// **'No hace falta entrenar siempre al fallo para ganar fuerza. Primero van la técnica y subir carga con progresión.'**
  String get dailyTip_strength_failure;

  /// No description provided for @dailyTip_strength_technique.
  ///
  /// In es, this message translates to:
  /// **'Subir peso sin perder técnica es más seguro y sostenible que forzar repeticiones mal hechas.'**
  String get dailyTip_strength_technique;

  /// No description provided for @dailyTip_strength_specificity.
  ///
  /// In es, this message translates to:
  /// **'Para sentadilla más pesada, necesitas practicar sentadillas con carga de forma regular, no solo accesorios.'**
  String get dailyTip_strength_specificity;

  /// No description provided for @dailyTip_strength_belt.
  ///
  /// In es, this message translates to:
  /// **'Un cinturón de levantamiento no debilita el abdomen si lo usas en series muy pesadas y sigues entrenando sin él en accesorios.'**
  String get dailyTip_strength_belt;

  /// No description provided for @dailyTip_strength_warmup_sets.
  ///
  /// In es, this message translates to:
  /// **'Series de aproximación graduales preparan la técnica y el sistema nervioso antes del trabajo pesado.'**
  String get dailyTip_strength_warmup_sets;

  /// No description provided for @dailyTip_strength_cns.
  ///
  /// In es, this message translates to:
  /// **'Las sesiones muy pesadas cansan el sistema nervioso. Alterna días duros con días moderados o técnicos.'**
  String get dailyTip_strength_cns;

  /// No description provided for @dailyTip_strength_accessories.
  ///
  /// In es, this message translates to:
  /// **'Accesorios bien elegidos (espalda, tríceps, abdomen) corrigen puntos débiles que limitan tus levantamientos principales.'**
  String get dailyTip_strength_accessories;

  /// No description provided for @dailyTip_strength_1rm_test.
  ///
  /// In es, this message translates to:
  /// **'Probar tu máximo de una repetición cada semana suma fatiga y riesgo. Usa series submáximas y estima el progreso.'**
  String get dailyTip_strength_1rm_test;

  /// No description provided for @dailyTip_strength_grip.
  ///
  /// In es, this message translates to:
  /// **'Un agarre débil puede limitar peso muerto y remos antes que espalda o piernas. Vale la pena entrenarlo.'**
  String get dailyTip_strength_grip;

  /// No description provided for @dailyTip_strength_leg_drive.
  ///
  /// In es, this message translates to:
  /// **'Empujar con las piernas y tensar la espalda en press banca transmite más fuerza que empujar solo con brazos.'**
  String get dailyTip_strength_leg_drive;

  /// No description provided for @dailyTip_strength_program_hopping.
  ///
  /// In es, this message translates to:
  /// **'Cambiar de rutina cada dos semanas impide adaptarte. Dale tiempo a un plan antes de cambiarlo.'**
  String get dailyTip_strength_program_hopping;

  /// No description provided for @dailyTip_fatloss_cardio.
  ///
  /// In es, this message translates to:
  /// **'El cardio ayuda, pero combinarlo con fuerza y déficit calórico preserva músculo y mejora tu composición corporal.'**
  String get dailyTip_fatloss_cardio;

  /// No description provided for @dailyTip_fatloss_strength.
  ///
  /// In es, this message translates to:
  /// **'Sigue entrenando fuerza en déficit: ayuda a conservar masa muscular.'**
  String get dailyTip_fatloss_strength;

  /// No description provided for @dailyTip_fatloss_starve.
  ///
  /// In es, this message translates to:
  /// **'Comer demasiado poco frena el progreso, aumenta el hambre y puede hacerte perder músculo.'**
  String get dailyTip_fatloss_starve;

  /// No description provided for @dailyTip_fatloss_scale.
  ///
  /// In es, this message translates to:
  /// **'En déficit es normal retener agua algunos días. Confía en la tendencia, medidas y rendimiento, no en una sola pesada.'**
  String get dailyTip_fatloss_scale;

  /// No description provided for @dailyTip_fatloss_cheat_meal.
  ///
  /// In es, this message translates to:
  /// **'Una comida libre no acelera el metabolismo varios días. Puede ayudarte a nivel mental si encaja en tus calorías semanales.'**
  String get dailyTip_fatloss_cheat_meal;

  /// No description provided for @dailyTip_fatloss_protein.
  ///
  /// In es, this message translates to:
  /// **'Más proteína en déficit reduce el hambre y protege músculo. Apunta a unos 1,6–2,2 g por kg de peso, según lo que puedas sostener.'**
  String get dailyTip_fatloss_protein;

  /// No description provided for @dailyTip_fatloss_neat.
  ///
  /// In es, this message translates to:
  /// **'Camina más, usa escaleras y muévete fuera del gimnasio. Ese gasto extra del día a día suma mucho en una etapa de definición.'**
  String get dailyTip_fatloss_neat;

  /// No description provided for @dailyTip_fatloss_fat_burn_zone.
  ///
  /// In es, this message translates to:
  /// **'Existe la zona de quema de grasa, pero quemar más grasa por minuto no sirve si el gasto total de la semana es menor.'**
  String get dailyTip_fatloss_fat_burn_zone;

  /// No description provided for @dailyTip_fatloss_slow_cut.
  ///
  /// In es, this message translates to:
  /// **'Déficits moderados (unos 300–500 kcal) suelen preservar más músculo y energía que cortes muy agresivos.'**
  String get dailyTip_fatloss_slow_cut;

  /// No description provided for @dailyTip_fatloss_liquids.
  ///
  /// In es, this message translates to:
  /// **'Refrescos, alcohol y cafés con crema suman calorías sin llenarte. Revisar lo que bebes es un cambio fácil y efectivo.'**
  String get dailyTip_fatloss_liquids;

  /// No description provided for @dailyTip_fatloss_steps.
  ///
  /// In es, this message translates to:
  /// **'Apuntar a 8–10 mil pasos al día en definición mejora la adherencia sin horas extra de cardio.'**
  String get dailyTip_fatloss_steps;

  /// No description provided for @dailyTip_fatloss_sleep.
  ///
  /// In es, this message translates to:
  /// **'Dormir poco aumenta el hambre y cuesta más seguir la dieta. El descanso también forma parte del déficit.'**
  String get dailyTip_fatloss_sleep;

  /// No description provided for @dailyTip_endurance_easy.
  ///
  /// In es, this message translates to:
  /// **'La mayoría de tus carreras o sesiones deberían ser a ritmo cómodo, donde puedas hablar, para construir base.'**
  String get dailyTip_endurance_easy;

  /// No description provided for @dailyTip_endurance_more.
  ///
  /// In es, this message translates to:
  /// **'Más kilometraje no siempre es mejor. Entrenar de más empeora tiempos y sube el riesgo de lesión.'**
  String get dailyTip_endurance_more;

  /// No description provided for @dailyTip_endurance_8020.
  ///
  /// In es, this message translates to:
  /// **'Regla 80/20: unos 80 % del volumen a ritmo fácil y un 20 % intenso. Así construyes base sin agotarte.'**
  String get dailyTip_endurance_8020;

  /// No description provided for @dailyTip_endurance_strength.
  ///
  /// In es, this message translates to:
  /// **'La fuerza de piernas y abdomen mejora la economía de carrera y reduce lesiones por sobrecarga.'**
  String get dailyTip_endurance_strength;

  /// No description provided for @dailyTip_endurance_shoes.
  ///
  /// In es, this message translates to:
  /// **'Rotar zapatillas y no acumular demasiados kilómetros en un solo par alarga su vida útil y protege las articulaciones.'**
  String get dailyTip_endurance_shoes;

  /// No description provided for @dailyTip_endurance_hydration.
  ///
  /// In es, this message translates to:
  /// **'En sesiones largas, hidratarte antes y durante evita bajones bruscos de ritmo por sed o calor.'**
  String get dailyTip_endurance_hydration;

  /// No description provided for @dailyTip_endurance_intervals.
  ///
  /// In es, this message translates to:
  /// **'Los intervalos bien planificados mejoran tu capacidad aeróbica, pero no reemplazan el volumen fácil de base.'**
  String get dailyTip_endurance_intervals;

  /// No description provided for @dailyTip_endurance_recovery.
  ///
  /// In es, this message translates to:
  /// **'Dormir, comer bien e hidratarte después de una sesión larga importan tanto como el entrenamiento en sí.'**
  String get dailyTip_endurance_recovery;

  /// No description provided for @dailyTip_endurance_taper.
  ///
  /// In es, this message translates to:
  /// **'Bajar el volumen 1–2 semanas antes de una carrera importante deja las piernas frescas sin perder forma.'**
  String get dailyTip_endurance_taper;

  /// No description provided for @dailyTip_endurance_only_cardio.
  ///
  /// In es, this message translates to:
  /// **'Correr solo, sin fuerza, puede aumentar el riesgo de tendinitis. Incluye 1–2 sesiones de fuerza por semana.'**
  String get dailyTip_endurance_only_cardio;

  /// No description provided for @dailyTip_maintenance_consistency.
  ///
  /// In es, this message translates to:
  /// **'Entrenar 3–4 días por semana de forma constante supera ciclos perfectos que acabas abandonando.'**
  String get dailyTip_maintenance_consistency;

  /// No description provided for @dailyTip_maintenance_deload.
  ///
  /// In es, this message translates to:
  /// **'Una semana más ligera cada 4–8 semanas puede ayudarte a recuperar y mantener el progreso.'**
  String get dailyTip_maintenance_deload;

  /// No description provided for @dailyTip_maintenance_variety.
  ///
  /// In es, this message translates to:
  /// **'Pequeños cambios de ejercicios cada mes mantienen la motivación sin echar por tierra tu progresión.'**
  String get dailyTip_maintenance_variety;

  /// No description provided for @dailyTip_maintenance_microcycles.
  ///
  /// In es, this message translates to:
  /// **'Alternar semanas más duras y más ligeras evita estancarte sin tener que dejar de entrenar.'**
  String get dailyTip_maintenance_microcycles;

  /// No description provided for @dailyTip_maintenance_mobility.
  ///
  /// In es, this message translates to:
  /// **'Unos 10 minutos de movilidad, 2–3 veces por semana, mejoran tu rango de movimiento y comodidad al entrenar.'**
  String get dailyTip_maintenance_mobility;

  /// No description provided for @dailyTip_maintenance_perfect_week.
  ///
  /// In es, this message translates to:
  /// **'No necesitas una semana perfecta para mantenerte en forma. Un 80 % de adherencia constante basta.'**
  String get dailyTip_maintenance_perfect_week;

  /// No description provided for @dailyTip_maintenance_habits.
  ///
  /// In es, this message translates to:
  /// **'Enlaza el entreno a una hora fija (después del trabajo, antes de cenar) para que cueste menos saltártelo.'**
  String get dailyTip_maintenance_habits;

  /// No description provided for @dailyTip_maintenance_social.
  ///
  /// In es, this message translates to:
  /// **'Las comidas sociales caben en mantenimiento: equilibra el día o la semana en lugar de compensar con ayunos extremos.'**
  String get dailyTip_maintenance_social;

  /// No description provided for @dailyTip_maintenance_health.
  ///
  /// In es, this message translates to:
  /// **'Presión arterial, energía diaria y calidad del sueño son señales tan válidas como el peso en la báscula.'**
  String get dailyTip_maintenance_health;

  /// No description provided for @dailyTip_maintenance_enjoy.
  ///
  /// In es, this message translates to:
  /// **'El plan que disfrutas es el que mantendrás años. Elige entrenamientos que quieras repetir.'**
  String get dailyTip_maintenance_enjoy;

  /// No description provided for @offlineModeBanner.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión — solo Entrenar y Perfil están disponibles. Tus rutinas y entrenos se guardan en el dispositivo'**
  String get offlineModeBanner;

  /// No description provided for @offlineProfileUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No hay datos de perfil guardados. Conéctate a internet al menos una vez para usar el perfil offline.'**
  String get offlineProfileUnavailable;

  /// No description provided for @offlinePendingSyncBanner.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 entrenamiento pendiente de subir} other{{count} entrenamientos pendientes de subir}}'**
  String offlinePendingSyncBanner(int count);

  /// No description provided for @offlineSyncNow.
  ///
  /// In es, this message translates to:
  /// **'Subir ahora'**
  String get offlineSyncNow;

  /// No description provided for @offlineDismissPending.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get offlineDismissPending;

  /// No description provided for @offlineDismissPendingTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar la subida pendiente?'**
  String get offlineDismissPendingTitle;

  /// No description provided for @offlineDismissPendingBody.
  ///
  /// In es, this message translates to:
  /// **'El aviso desaparecerá y no se volverá a intentar subir. El entrenamiento se queda en este dispositivo si ya estaba guardado.'**
  String get offlineDismissPendingBody;

  /// No description provided for @offlineSyncFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo subir el entrenamiento. Prueba de nuevo o cancela el aviso.'**
  String get offlineSyncFailed;

  /// No description provided for @offlineSyncNeedSignIn.
  ///
  /// In es, this message translates to:
  /// **'Inicia sesión para subir el entrenamiento.'**
  String get offlineSyncNeedSignIn;

  /// No description provided for @offlinePrepareTitle.
  ///
  /// In es, this message translates to:
  /// **'Preparar modo offline'**
  String get offlinePrepareTitle;

  /// No description provided for @offlinePrepareSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Descarga rutinas y series previas para entrenar sin señal'**
  String get offlinePrepareSubtitle;

  /// No description provided for @offlinePrepareDone.
  ///
  /// In es, this message translates to:
  /// **'Listo: {routines} rutinas y {sets} ejercicios con historial guardados'**
  String offlinePrepareDone(int routines, int sets);

  /// No description provided for @offlinePrepareFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo preparar el modo offline: {message}'**
  String offlinePrepareFailed(String message);

  /// No description provided for @offlineDownloadExercisesTitle.
  ///
  /// In es, this message translates to:
  /// **'Descargar ejercicios del cloud'**
  String get offlineDownloadExercisesTitle;

  /// No description provided for @offlineDownloadExercisesSubtitleEmpty.
  ///
  /// In es, this message translates to:
  /// **'Guarda el catálogo extendido (~1100 ejercicios) con GIFs en tu dispositivo'**
  String get offlineDownloadExercisesSubtitleEmpty;

  /// No description provided for @offlineDownloadExercisesSubtitleDone.
  ///
  /// In es, this message translates to:
  /// **'{count} ejercicios guardados en el dispositivo'**
  String offlineDownloadExercisesSubtitleDone(int count);

  /// No description provided for @offlineDownloadExercisesProgress.
  ///
  /// In es, this message translates to:
  /// **'Descargando datos: {downloaded} de {total} ejercicios…'**
  String offlineDownloadExercisesProgress(int downloaded, int total);

  /// No description provided for @offlineDownloadExercisesProgressUnknown.
  ///
  /// In es, this message translates to:
  /// **'Descargando datos: {downloaded} ejercicios…'**
  String offlineDownloadExercisesProgressUnknown(int downloaded);

  /// No description provided for @offlineDownloadExercisesProgressMedia.
  ///
  /// In es, this message translates to:
  /// **'Descargando GIFs: {downloaded} de {total} ilustraciones…'**
  String offlineDownloadExercisesProgressMedia(int downloaded, int total);

  /// No description provided for @offlineDownloadExercisesProgressMediaUnknown.
  ///
  /// In es, this message translates to:
  /// **'Descargando GIFs: {downloaded} ilustraciones…'**
  String offlineDownloadExercisesProgressMediaUnknown(int downloaded);

  /// No description provided for @offlineDownloadExercisesDone.
  ///
  /// In es, this message translates to:
  /// **'Catálogo descargado: {count} ejercicios, {media} con GIF'**
  String offlineDownloadExercisesDone(int count, int media);

  /// No description provided for @offlineDownloadExercisesFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo descargar el catálogo: {message}'**
  String offlineDownloadExercisesFailed(String message);

  /// No description provided for @offlineDownloadExercisesUpToDate.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes el catálogo completo: {count} ejercicios, {media} con GIF. No hay nada nuevo.'**
  String offlineDownloadExercisesUpToDate(int count, int media);

  /// No description provided for @offlineDownloadExercisesConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Actualizar catálogo'**
  String get offlineDownloadExercisesConfirmTitle;

  /// No description provided for @offlineDownloadExercisesConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Ya tienes {local} ejercicios guardados. Hay {missing} ejercicios nuevos y {media} GIFs pendientes. ¿Descargar solo lo faltante?'**
  String offlineDownloadExercisesConfirmBody(int local, int missing, int media);

  /// No description provided for @offlineDownloadExercisesConfirmAction.
  ///
  /// In es, this message translates to:
  /// **'Descargar faltantes'**
  String get offlineDownloadExercisesConfirmAction;

  /// No description provided for @offlineDownloadExercisesSubtitleUpToDate.
  ///
  /// In es, this message translates to:
  /// **'{count} ejercicios · todo al día'**
  String offlineDownloadExercisesSubtitleUpToDate(int count);

  /// No description provided for @offlineDownloadExercisesSubtitleUpdates.
  ///
  /// In es, this message translates to:
  /// **'{count} ejercicios · {pending} actualizaciones disponibles'**
  String offlineDownloadExercisesSubtitleUpdates(int count, int pending);

  /// No description provided for @offlineDownloadExercisesDoneIncremental.
  ///
  /// In es, this message translates to:
  /// **'Actualizado: {count} ejercicios ({newExercises} nuevos), {media} con GIF ({newMedia} descargados)'**
  String offlineDownloadExercisesDoneIncremental(
      int count, int media, int newExercises, int newMedia);

  /// No description provided for @offlineRecentWorkoutsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión — conecta para ver tu historial completo. Los entrenos hechos offline aparecerán aquí.'**
  String get offlineRecentWorkoutsEmpty;

  /// No description provided for @trainRecentWorkoutsUnavailable.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el historial reciente.'**
  String get trainRecentWorkoutsUnavailable;

  /// No description provided for @offlineSetSavedLocally.
  ///
  /// In es, this message translates to:
  /// **'Serie guardada localmente — se subirá al reconectar'**
  String get offlineSetSavedLocally;

  /// No description provided for @healthIntegrationTitle.
  ///
  /// In es, this message translates to:
  /// **'Apple Salud / Health Connect'**
  String get healthIntegrationTitle;

  /// No description provided for @healthIntegrationSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Importa peso y grasa corporal de los últimos 30 días y, si lo activas, guarda en Health Connect los entrenos que completes en FORGEN.'**
  String get healthIntegrationSubtitle;

  /// No description provided for @healthIntegrationDisclaimer.
  ///
  /// In es, this message translates to:
  /// **'Solo leemos peso y grasa recientes; no pedimos historial antiguo. Los entrenos exportados incluyen ejercicio, calorías activas y distancia. El presupuesto de comida sigue usando solo datos de FORGEN.'**
  String get healthIntegrationDisclaimer;

  /// No description provided for @healthIntegrationConnect.
  ///
  /// In es, this message translates to:
  /// **'Conectar'**
  String get healthIntegrationConnect;

  /// No description provided for @healthIntegrationDisconnect.
  ///
  /// In es, this message translates to:
  /// **'Desconectar'**
  String get healthIntegrationDisconnect;

  /// No description provided for @healthIntegrationSyncNow.
  ///
  /// In es, this message translates to:
  /// **'Sincronizar métricas'**
  String get healthIntegrationSyncNow;

  /// No description provided for @healthIntegrationImportWeight.
  ///
  /// In es, this message translates to:
  /// **'Importar peso'**
  String get healthIntegrationImportWeight;

  /// No description provided for @healthIntegrationImportBodyFat.
  ///
  /// In es, this message translates to:
  /// **'Importar grasa corporal'**
  String get healthIntegrationImportBodyFat;

  /// No description provided for @healthIntegrationExportWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Exportar entrenamientos'**
  String get healthIntegrationExportWorkouts;

  /// No description provided for @healthIntegrationExportWorkoutsHint.
  ///
  /// In es, this message translates to:
  /// **'Guarda las sesiones completadas en Salud para que otras apps las vean.'**
  String get healthIntegrationExportWorkoutsHint;

  /// No description provided for @healthIntegrationConnected.
  ///
  /// In es, this message translates to:
  /// **'Conectado'**
  String get healthIntegrationConnected;

  /// No description provided for @healthIntegrationNotConnected.
  ///
  /// In es, this message translates to:
  /// **'No conectado'**
  String get healthIntegrationNotConnected;

  /// No description provided for @healthIntegrationLastSync.
  ///
  /// In es, this message translates to:
  /// **'Última sync: {when}'**
  String healthIntegrationLastSync(String when);

  /// No description provided for @healthIntegrationNeverSynced.
  ///
  /// In es, this message translates to:
  /// **'Aún no se ha sincronizado'**
  String get healthIntegrationNeverSynced;

  /// No description provided for @healthIntegrationHealthConnectMissing.
  ///
  /// In es, this message translates to:
  /// **'Instala Health Connect para importar métricas en Android.'**
  String get healthIntegrationHealthConnectMissing;

  /// No description provided for @healthIntegrationInstallHealthConnect.
  ///
  /// In es, this message translates to:
  /// **'Instalar Health Connect'**
  String get healthIntegrationInstallHealthConnect;

  /// No description provided for @healthIntegrationUnsupported.
  ///
  /// In es, this message translates to:
  /// **'Disponible solo en iPhone y Android.'**
  String get healthIntegrationUnsupported;

  /// No description provided for @healthIntegrationPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Permiso denegado. Actívalo en Ajustes de salud.'**
  String get healthIntegrationPermissionDenied;

  /// No description provided for @healthIntegrationSyncFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo sincronizar con salud.'**
  String get healthIntegrationSyncFailed;

  /// No description provided for @healthIntegrationImportWeightTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo peso en Salud'**
  String get healthIntegrationImportWeightTitle;

  /// No description provided for @healthIntegrationImportBodyFatTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva grasa corporal en Salud'**
  String get healthIntegrationImportBodyFatTitle;

  /// No description provided for @healthIntegrationImportConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Actualizar tu perfil con {value}?'**
  String healthIntegrationImportConfirm(String value);

  /// No description provided for @healthIntegrationImportApply.
  ///
  /// In es, this message translates to:
  /// **'Actualizar perfil'**
  String get healthIntegrationImportApply;

  /// No description provided for @healthIntegrationImportDismiss.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get healthIntegrationImportDismiss;

  /// No description provided for @healthIntegrationNoUpdates.
  ///
  /// In es, this message translates to:
  /// **'No hay métricas nuevas para importar.'**
  String get healthIntegrationNoUpdates;

  /// No description provided for @deleteAccountSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Zona peligrosa'**
  String get deleteAccountSectionTitle;

  /// No description provided for @deleteAccountSectionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elimina permanentemente tu cuenta de FORGEN y todos los datos asociados.'**
  String get deleteAccountSectionSubtitle;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar tu cuenta?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In es, this message translates to:
  /// **'Se borrarán para siempre tu perfil, entrenos, rutinas, comida y datos sociales. Esta acción no se puede deshacer.'**
  String get deleteAccountWarning;

  /// No description provided for @deleteAccountContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get deleteAccountContinue;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Estás completamente seguro?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In es, this message translates to:
  /// **'Tus datos se eliminarán de los servidores de FORGEN y no se podrán recuperar.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @deleteAccountUnderstand.
  ///
  /// In es, this message translates to:
  /// **'Entiendo que esta acción es permanente'**
  String get deleteAccountUnderstand;

  /// No description provided for @deleteAccountTypeTitle.
  ///
  /// In es, this message translates to:
  /// **'Escribe BORRAR o DELETE'**
  String get deleteAccountTypeTitle;

  /// No description provided for @deleteAccountTypeMessage.
  ///
  /// In es, this message translates to:
  /// **'Para confirmar, escribe BORRAR o DELETE en el campo de abajo.'**
  String get deleteAccountTypeMessage;

  /// No description provided for @deleteAccountTypeHint.
  ///
  /// In es, this message translates to:
  /// **'Palabra de confirmación'**
  String get deleteAccountTypeHint;

  /// No description provided for @deleteAccountPasswordHint.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu contraseña para confirmar que eres tú.'**
  String get deleteAccountPasswordHint;

  /// No description provided for @deleteAccountAction.
  ///
  /// In es, this message translates to:
  /// **'Borrar cuenta'**
  String get deleteAccountAction;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In es, this message translates to:
  /// **'Tu cuenta ha sido eliminada.'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo borrar la cuenta: {message}'**
  String deleteAccountFailed(String message);

  /// No description provided for @dateOfBirthTitle.
  ///
  /// In es, this message translates to:
  /// **'Fecha de nacimiento'**
  String get dateOfBirthTitle;

  /// No description provided for @dateOfBirthHint.
  ///
  /// In es, this message translates to:
  /// **'Selecciona tu fecha de nacimiento'**
  String get dateOfBirthHint;

  /// No description provided for @dateOfBirthInvalid.
  ///
  /// In es, this message translates to:
  /// **'Indica una fecha de nacimiento válida (13–119 años).'**
  String get dateOfBirthInvalid;

  /// No description provided for @dateOfBirthAgePreview.
  ///
  /// In es, this message translates to:
  /// **'Tienes {age} años'**
  String dateOfBirthAgePreview(int age);

  /// No description provided for @dateOfBirthSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{date} · {age} años'**
  String dateOfBirthSubtitle(String date, int age);

  /// No description provided for @onboardingOfflineTitle.
  ///
  /// In es, this message translates to:
  /// **'Catálogo offline'**
  String get onboardingOfflineTitle;

  /// No description provided for @onboardingOfflineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Descarga ~1100 ejercicios con GIFs para entrenar sin internet. Puedes hacerlo después en Perfil.'**
  String get onboardingOfflineSubtitle;

  /// No description provided for @onboardingOfflineSize.
  ///
  /// In es, this message translates to:
  /// **'Peso estimado: 400–800 MB según tu red'**
  String get onboardingOfflineSize;

  /// No description provided for @onboardingOfflineBenefit1.
  ///
  /// In es, this message translates to:
  /// **'Busca y empieza rutinas sin conexión'**
  String get onboardingOfflineBenefit1;

  /// No description provided for @onboardingOfflineBenefit2.
  ///
  /// In es, this message translates to:
  /// **'GIFs e ilustraciones disponibles al instante'**
  String get onboardingOfflineBenefit2;

  /// No description provided for @onboardingOfflineBenefit3.
  ///
  /// In es, this message translates to:
  /// **'Ideal si viajas o tienes datos limitados'**
  String get onboardingOfflineBenefit3;

  /// No description provided for @onboardingOfflineDownload.
  ///
  /// In es, this message translates to:
  /// **'Descargar ahora'**
  String get onboardingOfflineDownload;

  /// No description provided for @onboardingOfflineSkip.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get onboardingOfflineSkip;

  /// No description provided for @onboardingOfflineDownloading.
  ///
  /// In es, this message translates to:
  /// **'Descargando en segundo plano…'**
  String get onboardingOfflineDownloading;

  /// No description provided for @onboardingOfflineContinue.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get onboardingOfflineContinue;

  /// No description provided for @onboardingPlanTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige tu plan'**
  String get onboardingPlanTitle;

  /// No description provided for @onboardingPlanSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza gratis. Puedes mejorar cuando quieras.'**
  String get onboardingPlanSubtitle;

  /// No description provided for @onboardingPlanFree.
  ///
  /// In es, this message translates to:
  /// **'Gratuito'**
  String get onboardingPlanFree;

  /// No description provided for @onboardingPlanFreePrice.
  ///
  /// In es, this message translates to:
  /// **'\$0'**
  String get onboardingPlanFreePrice;

  /// No description provided for @onboardingPlanPerMonth.
  ///
  /// In es, this message translates to:
  /// **'/mes'**
  String get onboardingPlanPerMonth;

  /// No description provided for @onboardingPlanDiscount.
  ///
  /// In es, this message translates to:
  /// **'Oferta de lanzamiento'**
  String get onboardingPlanDiscount;

  /// No description provided for @onboardingPlanRecommended.
  ///
  /// In es, this message translates to:
  /// **'Recomendado'**
  String get onboardingPlanRecommended;

  /// No description provided for @onboardingPlanSelectFree.
  ///
  /// In es, this message translates to:
  /// **'Empezar gratis'**
  String get onboardingPlanSelectFree;

  /// No description provided for @onboardingPlanSelectGymrat.
  ///
  /// In es, this message translates to:
  /// **'Elegir Gymrat'**
  String get onboardingPlanSelectGymrat;

  /// No description provided for @onboardingPlanSelectGymratPro.
  ///
  /// In es, this message translates to:
  /// **'Elegir Gymrat Pro'**
  String get onboardingPlanSelectGymratPro;

  /// No description provided for @onboardingPlanBenefitFree1.
  ///
  /// In es, this message translates to:
  /// **'10 rutinas guardadas'**
  String get onboardingPlanBenefitFree1;

  /// No description provided for @onboardingPlanBenefitFree2.
  ///
  /// In es, this message translates to:
  /// **'5 mensajes diarios del Coach IA'**
  String get onboardingPlanBenefitFree2;

  /// No description provided for @onboardingPlanBenefitFree3.
  ///
  /// In es, this message translates to:
  /// **'Entrenos, comida y progreso'**
  String get onboardingPlanBenefitFree3;

  /// No description provided for @onboardingPlanBenefitGymrat1.
  ///
  /// In es, this message translates to:
  /// **'20 rutinas guardadas'**
  String get onboardingPlanBenefitGymrat1;

  /// No description provided for @onboardingPlanBenefitGymrat2.
  ///
  /// In es, this message translates to:
  /// **'30 mensajes diarios del Coach IA'**
  String get onboardingPlanBenefitGymrat2;

  /// No description provided for @onboardingPlanBenefitGymrat3.
  ///
  /// In es, this message translates to:
  /// **'IA proactiva al entrenar'**
  String get onboardingPlanBenefitGymrat3;

  /// No description provided for @onboardingPlanBenefitGymrat4.
  ///
  /// In es, this message translates to:
  /// **'Código de barras + color de acento'**
  String get onboardingPlanBenefitGymrat4;

  /// No description provided for @onboardingPlanBenefitGymrat5.
  ///
  /// In es, this message translates to:
  /// **'Chef IA'**
  String get onboardingPlanBenefitGymrat5;

  /// No description provided for @onboardingPlanBenefitPro1.
  ///
  /// In es, this message translates to:
  /// **'50 rutinas guardadas'**
  String get onboardingPlanBenefitPro1;

  /// No description provided for @onboardingPlanBenefitPro2.
  ///
  /// In es, this message translates to:
  /// **'Coach IA ilimitado'**
  String get onboardingPlanBenefitPro2;

  /// No description provided for @onboardingPlanBenefitPro3.
  ///
  /// In es, this message translates to:
  /// **'Foto de comida con IA + código de barras'**
  String get onboardingPlanBenefitPro3;

  /// No description provided for @onboardingPlanBenefitPro4.
  ///
  /// In es, this message translates to:
  /// **'Modo entrenador (alumnos)'**
  String get onboardingPlanBenefitPro4;

  /// No description provided for @onboardingPlanBenefitPro5.
  ///
  /// In es, this message translates to:
  /// **'Asistente de voz Hey Forgen'**
  String get onboardingPlanBenefitPro5;

  /// No description provided for @onboardingPlanBenefitPro6.
  ///
  /// In es, this message translates to:
  /// **'Chef IA'**
  String get onboardingPlanBenefitPro6;

  /// No description provided for @onboardingPlanPaidSoon.
  ///
  /// In es, this message translates to:
  /// **'El pago in-app llega pronto. Por ahora entras en el plan gratuito; tu elección queda guardada.'**
  String get onboardingPlanPaidSoon;

  /// No description provided for @onboardingPlanPurchaseCancelled.
  ///
  /// In es, this message translates to:
  /// **'Sigues en el plan gratuito. Puedes suscribirte cuando quieras en Perfil.'**
  String get onboardingPlanPurchaseCancelled;

  /// No description provided for @onboardingProTrialTitle.
  ///
  /// In es, this message translates to:
  /// **'7 días de Gymrat Pro'**
  String get onboardingProTrialTitle;

  /// No description provided for @onboardingProTrialNoCharge.
  ///
  /// In es, this message translates to:
  /// **'Al terminar los 7 días no se te cobrará nada. Vuelves al plan Gratuito.'**
  String get onboardingProTrialNoCharge;

  /// No description provided for @onboardingProTrialWhere.
  ///
  /// In es, this message translates to:
  /// **'Siempre podrás adquirir el plan en {profile}, sección {section}.'**
  String onboardingProTrialWhere(String profile, String section);

  /// No description provided for @onboardingProTrialAccept.
  ///
  /// In es, this message translates to:
  /// **'Probar 7 días'**
  String get onboardingProTrialAccept;

  /// No description provided for @onboardingProTrialDecline.
  ///
  /// In es, this message translates to:
  /// **'Seguir en gratuito'**
  String get onboardingProTrialDecline;

  /// No description provided for @onboardingProTrialFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo activar la prueba. Inténtalo de nuevo.'**
  String get onboardingProTrialFailed;

  /// No description provided for @profileHubPlanTitle.
  ///
  /// In es, this message translates to:
  /// **'Plan'**
  String get profileHubPlanTitle;

  /// No description provided for @profileHubPlanSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Suscripción, mejoras y restaurar compras'**
  String get profileHubPlanSubtitle;

  /// No description provided for @subscriptionCurrentPlan.
  ///
  /// In es, this message translates to:
  /// **'Plan actual'**
  String get subscriptionCurrentPlan;

  /// No description provided for @subscriptionCourtesy.
  ///
  /// In es, this message translates to:
  /// **'Cortesía'**
  String get subscriptionCourtesy;

  /// No description provided for @subscriptionRestore.
  ///
  /// In es, this message translates to:
  /// **'Restaurar compras'**
  String get subscriptionRestore;

  /// No description provided for @subscriptionRestoreSuccess.
  ///
  /// In es, this message translates to:
  /// **'Compras restauradas'**
  String get subscriptionRestoreSuccess;

  /// No description provided for @subscriptionRestoreNone.
  ///
  /// In es, this message translates to:
  /// **'No hay compras para restaurar en esta cuenta'**
  String get subscriptionRestoreNone;

  /// No description provided for @subscriptionPurchaseFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la compra. Inténtalo de nuevo.'**
  String get subscriptionPurchaseFailed;

  /// No description provided for @subscriptionPurchaseSuccess.
  ///
  /// In es, this message translates to:
  /// **'Plan actualizado'**
  String get subscriptionPurchaseSuccess;

  /// No description provided for @subscriptionNotAvailable.
  ///
  /// In es, this message translates to:
  /// **'Las compras in-app no están disponibles en este dispositivo'**
  String get subscriptionNotAvailable;

  /// No description provided for @subscriptionUpgradeGymrat.
  ///
  /// In es, this message translates to:
  /// **'Pasar a Gymrat'**
  String get subscriptionUpgradeGymrat;

  /// No description provided for @subscriptionUpgradePro.
  ///
  /// In es, this message translates to:
  /// **'Pasar a Gymrat Pro'**
  String get subscriptionUpgradePro;

  /// No description provided for @subscriptionSeePlans.
  ///
  /// In es, this message translates to:
  /// **'Ver planes'**
  String get subscriptionSeePlans;

  /// No description provided for @planUpgradeSheetSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Compara lo que incluye cada plan. Puedes suscribirte sin salir de esta pantalla.'**
  String get planUpgradeSheetSubtitle;

  /// No description provided for @planUpgradeCurrentBadge.
  ///
  /// In es, this message translates to:
  /// **'Tu plan'**
  String get planUpgradeCurrentBadge;

  /// No description provided for @trialEndedTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu Gymrat Pro terminó'**
  String get trialEndedTitle;

  /// No description provided for @trialEndedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Volviste al plan gratis. Sigue con Gymrat Pro para no perder el Coach IA ilimitado, la foto de comida con IA y el asistente Hey Forgen.'**
  String get trialEndedSubtitle;

  /// No description provided for @trialEndedSubtitleWorkouts.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{Con Pro completaste 1 entrenamiento.} other{Con Pro completaste {count} entrenamientos.}} Sigue con Gymrat Pro para no perder el Coach IA ilimitado, la foto de comida con IA y el asistente Hey Forgen.'**
  String trialEndedSubtitleWorkouts(int count);

  /// No description provided for @planUpgradeCoachFree.
  ///
  /// In es, this message translates to:
  /// **'Has alcanzado el límite diario de {limit} mensajes del Coach IA. Pasa a Gymrat para 30 al día, o a Gymrat Pro para ilimitados.'**
  String planUpgradeCoachFree(int limit);

  /// No description provided for @planUpgradeCoachGymrat.
  ///
  /// In es, this message translates to:
  /// **'Has alcanzado el límite diario de {limit} mensajes. Pasa a Gymrat Pro para Coach IA ilimitado.'**
  String planUpgradeCoachGymrat(int limit);

  /// No description provided for @planUpgradeRoutinesFree.
  ///
  /// In es, this message translates to:
  /// **'Has alcanzado el límite de {limit} rutinas. Pasa a Gymrat para guardar 20, o a Gymrat Pro para 50.'**
  String planUpgradeRoutinesFree(int limit);

  /// No description provided for @planUpgradeRoutinesGymrat.
  ///
  /// In es, this message translates to:
  /// **'Has alcanzado el límite de {limit} rutinas. Pasa a Gymrat Pro para guardar hasta 50.'**
  String planUpgradeRoutinesGymrat(int limit);

  /// No description provided for @planUpgradeRoutinesMax.
  ///
  /// In es, this message translates to:
  /// **'Has alcanzado el máximo de {limit} rutinas de tu plan.'**
  String planUpgradeRoutinesMax(int limit);

  /// No description provided for @subscriptionManageHint.
  ///
  /// In es, this message translates to:
  /// **'La suscripción se gestiona en Google Play o App Store. Restaurar recupera un plan ya pagado en este usuario.'**
  String get subscriptionManageHint;

  /// No description provided for @subscriptionManageHintIos.
  ///
  /// In es, this message translates to:
  /// **'La suscripción se compra y gestiona en App Store. Restaurar recupera un plan ya pagado en este Apple ID.'**
  String get subscriptionManageHintIos;

  /// No description provided for @subscriptionManageHintAndroid.
  ///
  /// In es, this message translates to:
  /// **'La suscripción se compra y gestiona en Google Play. Restaurar recupera un plan ya pagado en esta cuenta.'**
  String get subscriptionManageHintAndroid;

  /// No description provided for @subscriptionManageInStoreIos.
  ///
  /// In es, this message translates to:
  /// **'Gestionar en App Store'**
  String get subscriptionManageInStoreIos;

  /// No description provided for @subscriptionManageInStoreAndroid.
  ///
  /// In es, this message translates to:
  /// **'Gestionar en Google Play'**
  String get subscriptionManageInStoreAndroid;

  /// No description provided for @subscriptionManageFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la tienda.'**
  String get subscriptionManageFailed;

  /// No description provided for @profileHubTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu espacio'**
  String get profileHubTitle;

  /// No description provided for @profileHubSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Todo lo que define cómo entrenas y progresas'**
  String get profileHubSubtitle;

  /// No description provided for @profileSocialFollow.
  ///
  /// In es, this message translates to:
  /// **'Síguenos'**
  String get profileSocialFollow;

  /// No description provided for @profileHubAccount.
  ///
  /// In es, this message translates to:
  /// **'Cuenta'**
  String get profileHubAccount;

  /// No description provided for @profileHubPersonalSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Nombre, edad, género e idioma'**
  String get profileHubPersonalSubtitle;

  /// No description provided for @profileHubBodySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Peso, medidas e integraciones de salud'**
  String get profileHubBodySubtitle;

  /// No description provided for @profileHubGoalsTitle.
  ///
  /// In es, this message translates to:
  /// **'Objetivos'**
  String get profileHubGoalsTitle;

  /// No description provided for @profileHubGoalsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Meta fitness, experiencia y actividad diaria'**
  String get profileHubGoalsSubtitle;

  /// No description provided for @profileHubNutritionTitle.
  ///
  /// In es, this message translates to:
  /// **'Nutrición'**
  String get profileHubNutritionTitle;

  /// No description provided for @profileHubNutritionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto calórico y de agua diarios'**
  String get profileHubNutritionSubtitle;

  /// No description provided for @profileNutritionCaloriesTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto calórico'**
  String get profileNutritionCaloriesTitle;

  /// No description provided for @profileNutritionCaloriesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ajusta tu meta diaria de calorías'**
  String get profileNutritionCaloriesSubtitle;

  /// No description provided for @profileNutritionWaterTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto de agua'**
  String get profileNutritionWaterTitle;

  /// No description provided for @profileNutritionWaterSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ajusta tu meta diaria de agua'**
  String get profileNutritionWaterSubtitle;

  /// No description provided for @profileNutritionWaterCurrent.
  ///
  /// In es, this message translates to:
  /// **'Meta actual: {amount}'**
  String profileNutritionWaterCurrent(String amount);

  /// No description provided for @profileNutritionWaterSuggested.
  ///
  /// In es, this message translates to:
  /// **'Sugerida: {amount}'**
  String profileNutritionWaterSuggested(String amount);

  /// No description provided for @waterBudgetEditorTitle.
  ///
  /// In es, this message translates to:
  /// **'Meta diaria de agua'**
  String get waterBudgetEditorTitle;

  /// No description provided for @waterBudgetEditorSubtitle.
  ///
  /// In es, this message translates to:
  /// **'El valor predeterminado es la sugerencia de FORGEN según tus métricas. Puedes cambiarla cuando quieras.'**
  String get waterBudgetEditorSubtitle;

  /// No description provided for @waterBudgetSuggestedLabel.
  ///
  /// In es, this message translates to:
  /// **'Sugerencia de la app'**
  String get waterBudgetSuggestedLabel;

  /// No description provided for @waterBudgetYourGoalLabel.
  ///
  /// In es, this message translates to:
  /// **'Tu meta'**
  String get waterBudgetYourGoalLabel;

  /// No description provided for @waterBudgetSliderTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustar meta'**
  String get waterBudgetSliderTitle;

  /// No description provided for @waterBudgetResetRecommended.
  ///
  /// In es, this message translates to:
  /// **'Usar meta recomendada'**
  String get waterBudgetResetRecommended;

  /// No description provided for @waterBudgetSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar meta de agua'**
  String get waterBudgetSave;

  /// No description provided for @waterGoalWarnTooLow.
  ///
  /// In es, this message translates to:
  /// **'Esta cantidad parece baja para tus métricas. Una hidratación insuficiente puede afectar energía y recuperación.'**
  String get waterGoalWarnTooLow;

  /// No description provided for @waterGoalWarnTooHigh.
  ///
  /// In es, this message translates to:
  /// **'Esta cantidad parece alta para tus métricas. Beber mucho más de lo necesario no suele aportar beneficios.'**
  String get waterGoalWarnTooHigh;

  /// No description provided for @profileHubTrainingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Modos Hyrox/Runner, entrenador y descanso'**
  String get profileHubTrainingSubtitle;

  /// No description provided for @profileHubPreferencesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'IA proactiva, Coach y color de acento'**
  String get profileHubPreferencesSubtitle;

  /// No description provided for @profileHubAppearanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Apariencia e IA'**
  String get profileHubAppearanceTitle;

  /// No description provided for @profileHubAppearanceSubtitle.
  ///
  /// In es, this message translates to:
  /// **'IA proactiva y color de acento de la app'**
  String get profileHubAppearanceSubtitle;

  /// No description provided for @tutorialsTitle.
  ///
  /// In es, this message translates to:
  /// **'Tutoriales'**
  String get tutorialsTitle;

  /// No description provided for @tutorialsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Aprende a usar FORGEN paso a paso'**
  String get tutorialsSubtitle;

  /// No description provided for @tutorialsHubSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tours básicos y avanzados de Entrenar, Comida y Progreso'**
  String get tutorialsHubSubtitle;

  /// No description provided for @tutorialStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar'**
  String get tutorialStart;

  /// No description provided for @tutorialReplay.
  ///
  /// In es, this message translates to:
  /// **'Repetir'**
  String get tutorialReplay;

  /// No description provided for @tutorialFinish.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get tutorialFinish;

  /// No description provided for @tutorialDone.
  ///
  /// In es, this message translates to:
  /// **'Hecho'**
  String get tutorialDone;

  /// No description provided for @tutorialTrainTitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenar'**
  String get tutorialTrainTitle;

  /// No description provided for @tutorialTrainSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza una sesión y encuentra tus rutinas'**
  String get tutorialTrainSubtitle;

  /// No description provided for @tutorialTrainNavTitle.
  ///
  /// In es, this message translates to:
  /// **'Aquí se entrena'**
  String get tutorialTrainNavTitle;

  /// No description provided for @tutorialTrainNavBody.
  ///
  /// In es, this message translates to:
  /// **'La pestaña Entrenar es el punto de partida de cada sesión.'**
  String get tutorialTrainNavBody;

  /// No description provided for @tutorialTrainStartTitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza el entreno'**
  String get tutorialTrainStartTitle;

  /// No description provided for @tutorialTrainStartBody.
  ///
  /// In es, this message translates to:
  /// **'Pulsa aquí para elegir una rutina o continuar una sesión en curso.'**
  String get tutorialTrainStartBody;

  /// No description provided for @tutorialTrainRoutinesTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus rutinas'**
  String get tutorialTrainRoutinesTitle;

  /// No description provided for @tutorialTrainRoutinesBody.
  ///
  /// In es, this message translates to:
  /// **'En Rutinas creas, editas y unes ejercicios en superseries o circuitos.'**
  String get tutorialTrainRoutinesBody;

  /// No description provided for @tutorialFoodTitle.
  ///
  /// In es, this message translates to:
  /// **'Comida'**
  String get tutorialFoodTitle;

  /// No description provided for @tutorialFoodSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto del día y cómo registrar comidas'**
  String get tutorialFoodSubtitle;

  /// No description provided for @tutorialFoodNavTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu diario'**
  String get tutorialFoodNavTitle;

  /// No description provided for @tutorialFoodNavBody.
  ///
  /// In es, this message translates to:
  /// **'En Comida ves calorías, macros y el registro del día.'**
  String get tutorialFoodNavBody;

  /// No description provided for @tutorialFoodBudgetTitle.
  ///
  /// In es, this message translates to:
  /// **'Presupuesto diario'**
  String get tutorialFoodBudgetTitle;

  /// No description provided for @tutorialFoodBudgetBody.
  ///
  /// In es, this message translates to:
  /// **'Este número es lo que te queda (o el excedente) según tu meta.'**
  String get tutorialFoodBudgetBody;

  /// No description provided for @tutorialFoodAddTitle.
  ///
  /// In es, this message translates to:
  /// **'Añade una comida'**
  String get tutorialFoodAddTitle;

  /// No description provided for @tutorialFoodAddBody.
  ///
  /// In es, this message translates to:
  /// **'El + de cada comida abre búsqueda, foto, código de barras o Quick add.'**
  String get tutorialFoodAddBody;

  /// No description provided for @tutorialProgressTitle.
  ///
  /// In es, this message translates to:
  /// **'Progreso'**
  String get tutorialProgressTitle;

  /// No description provided for @tutorialProgressSubtitle.
  ///
  /// In es, this message translates to:
  /// **'XP, racha y récords de tu entrenamiento'**
  String get tutorialProgressSubtitle;

  /// No description provided for @tutorialProgressNavTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu evolución'**
  String get tutorialProgressNavTitle;

  /// No description provided for @tutorialProgressNavBody.
  ///
  /// In es, this message translates to:
  /// **'Progreso resume el trabajo de las últimas semanas.'**
  String get tutorialProgressNavBody;

  /// No description provided for @tutorialProgressHeroTitle.
  ///
  /// In es, this message translates to:
  /// **'Nivel y XP'**
  String get tutorialProgressHeroTitle;

  /// No description provided for @tutorialProgressHeroBody.
  ///
  /// In es, this message translates to:
  /// **'Cada entreno suma XP. El distintivo cambia al subir de nivel.'**
  String get tutorialProgressHeroBody;

  /// No description provided for @tutorialProgressStatsTitle.
  ///
  /// In es, this message translates to:
  /// **'Números del mes'**
  String get tutorialProgressStatsTitle;

  /// No description provided for @tutorialProgressStatsBody.
  ///
  /// In es, this message translates to:
  /// **'Entrenamientos, volumen y récords del mes, más tu racha semanal.'**
  String get tutorialProgressStatsBody;

  /// No description provided for @tutorialsAdvancedTitle.
  ///
  /// In es, this message translates to:
  /// **'Avanzado'**
  String get tutorialsAdvancedTitle;

  /// No description provided for @tutorialsAdvancedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas, rutina inteligente, superseries, el entreno en vivo, cómo registrar comidas y el programa de referidos'**
  String get tutorialsAdvancedSubtitle;

  /// No description provided for @tutorialReferralsTitle.
  ///
  /// In es, this message translates to:
  /// **'Programa de referidos'**
  String get tutorialReferralsTitle;

  /// No description provided for @tutorialReferralsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Comparte tu código y consigue Gymrat o Gymrat Pro'**
  String get tutorialReferralsSubtitle;

  /// No description provided for @tutorialReferralsEntryTitle.
  ///
  /// In es, this message translates to:
  /// **'Está en tu perfil'**
  String get tutorialReferralsEntryTitle;

  /// No description provided for @tutorialReferralsEntryBody.
  ///
  /// In es, this message translates to:
  /// **'Entra en Referidos para ver tu código, cuántos invitados siguen activos y si el plan de referidos está vigente.'**
  String get tutorialReferralsEntryBody;

  /// No description provided for @tutorialReferralsCodeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu código'**
  String get tutorialReferralsCodeTitle;

  /// No description provided for @tutorialReferralsCodeBody.
  ///
  /// In es, this message translates to:
  /// **'Compártelo con quien quieras invitar. Esa persona lo escribe al crear su cuenta. Tócalo para copiarlo.'**
  String get tutorialReferralsCodeBody;

  /// No description provided for @tutorialReferralsProgressTitle.
  ///
  /// In es, this message translates to:
  /// **'Los que cuentan'**
  String get tutorialReferralsProgressTitle;

  /// No description provided for @tutorialReferralsProgressBody.
  ///
  /// In es, this message translates to:
  /// **'Con 3 referidos activos tienes Gymrat. Con 5, Gymrat Pro. La barra se llena hasta 5.'**
  String get tutorialReferralsProgressBody;

  /// No description provided for @tutorialReferralsRulesTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuándo siguen activos'**
  String get tutorialReferralsRulesTitle;

  /// No description provided for @tutorialReferralsRulesBody.
  ///
  /// In es, this message translates to:
  /// **'La primera semana en la app siempre cuenta. Desde la segunda, necesitan al menos 2 entrenos en la semana anterior, de lunes a domingo. Si bajas de 3 o de 5, el plan baja o se quita. Una compra en la tienda no cambia.'**
  String get tutorialReferralsRulesBody;

  /// No description provided for @tutorialReferralsListTitle.
  ///
  /// In es, this message translates to:
  /// **'Cada invitado'**
  String get tutorialReferralsListTitle;

  /// No description provided for @tutorialReferralsListBody.
  ///
  /// In es, this message translates to:
  /// **'Activo suma para el plan. Inactivo ya usó tu código, pero esta semana no cumple los entrenos.'**
  String get tutorialReferralsListBody;

  /// No description provided for @tutorialRoutinesTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear una rutina'**
  String get tutorialRoutinesTitle;

  /// No description provided for @tutorialRoutinesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Nómbrala, añade ejercicios y guárdala'**
  String get tutorialRoutinesSubtitle;

  /// No description provided for @tutorialRoutinesTabTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu biblioteca de rutinas'**
  String get tutorialRoutinesTabTitle;

  /// No description provided for @tutorialRoutinesTabBody.
  ///
  /// In es, this message translates to:
  /// **'Aquí viven las rutinas. Ábrela para editarla o crea una nueva.'**
  String get tutorialRoutinesTabBody;

  /// No description provided for @tutorialRoutinesCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva rutina'**
  String get tutorialRoutinesCreateTitle;

  /// No description provided for @tutorialRoutinesCreateBody.
  ///
  /// In es, this message translates to:
  /// **'El + abre el editor en blanco para armar la sesión tú.'**
  String get tutorialRoutinesCreateBody;

  /// No description provided for @tutorialRoutinesAiTitle.
  ///
  /// In es, this message translates to:
  /// **'Generar con Coach'**
  String get tutorialRoutinesAiTitle;

  /// No description provided for @tutorialRoutinesAiBody.
  ///
  /// In es, this message translates to:
  /// **'Si no quieres partir de cero, la IA propone una rutina según músculos y duración.'**
  String get tutorialRoutinesAiBody;

  /// No description provided for @tutorialRoutinesNameTitle.
  ///
  /// In es, this message translates to:
  /// **'Ponle un nombre'**
  String get tutorialRoutinesNameTitle;

  /// No description provided for @tutorialRoutinesNameBody.
  ///
  /// In es, this message translates to:
  /// **'Un nombre claro (Push A, Piernas, Hyrox…) ayuda a elegirla el día del entreno.'**
  String get tutorialRoutinesNameBody;

  /// No description provided for @tutorialRoutinesAddTitle.
  ///
  /// In es, this message translates to:
  /// **'Añade ejercicios'**
  String get tutorialRoutinesAddTitle;

  /// No description provided for @tutorialRoutinesAddBody.
  ///
  /// In es, this message translates to:
  /// **'Busca en el catálogo. En cada uno defines series, reps y descanso.'**
  String get tutorialRoutinesAddBody;

  /// No description provided for @tutorialRoutinesSaveTitle.
  ///
  /// In es, this message translates to:
  /// **'Guarda la rutina'**
  String get tutorialRoutinesSaveTitle;

  /// No description provided for @tutorialRoutinesSaveBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando esté lista, pulsa Guardar. Luego aparece en esta pestaña para lanzar el entreno.'**
  String get tutorialRoutinesSaveBody;

  /// No description provided for @tutorialSmartRoutineTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutina inteligente'**
  String get tutorialSmartRoutineTitle;

  /// No description provided for @tutorialSmartRoutineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige músculos y deja que la app arme la sesión'**
  String get tutorialSmartRoutineSubtitle;

  /// No description provided for @tutorialSmartRoutineTabTitle.
  ///
  /// In es, this message translates to:
  /// **'Entra en Rutinas'**
  String get tutorialSmartRoutineTabTitle;

  /// No description provided for @tutorialSmartRoutineTabBody.
  ///
  /// In es, this message translates to:
  /// **'La rutina inteligente está en esta pestaña, junto a crear una rutina a mano.'**
  String get tutorialSmartRoutineTabBody;

  /// No description provided for @tutorialSmartRoutineButtonTitle.
  ///
  /// In es, this message translates to:
  /// **'Abre Rutina inteligente'**
  String get tutorialSmartRoutineButtonTitle;

  /// No description provided for @tutorialSmartRoutineButtonBody.
  ///
  /// In es, this message translates to:
  /// **'Arma la sesión con los músculos que marques. Primero usa lo que ya entrenaste y, si falta, los básicos del gym.'**
  String get tutorialSmartRoutineButtonBody;

  /// No description provided for @tutorialSmartRoutineMusclesTitle.
  ///
  /// In es, this message translates to:
  /// **'Marca músculos concretos'**
  String get tutorialSmartRoutineMusclesTitle;

  /// No description provided for @tutorialSmartRoutineMusclesBody.
  ///
  /// In es, this message translates to:
  /// **'Puedes ser específico: pecho superior, dorsales o deltoides lateral. El orden en que los tocas reparte los ejercicios.'**
  String get tutorialSmartRoutineMusclesBody;

  /// No description provided for @tutorialSmartRoutineGenerateTitle.
  ///
  /// In es, this message translates to:
  /// **'Genera y revisa'**
  String get tutorialSmartRoutineGenerateTitle;

  /// No description provided for @tutorialSmartRoutineGenerateBody.
  ///
  /// In es, this message translates to:
  /// **'Generar propone la rutina. En la vista previa puedes cambiar un ejercicio por otro del mismo músculo y luego guardarla.'**
  String get tutorialSmartRoutineGenerateBody;

  /// No description provided for @tutorialSupersetTitle.
  ///
  /// In es, this message translates to:
  /// **'Superseries y circuitos'**
  String get tutorialSupersetTitle;

  /// No description provided for @tutorialSupersetSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Une ejercicios y define las rondas'**
  String get tutorialSupersetSubtitle;

  /// No description provided for @tutorialSupersetTabTitle.
  ///
  /// In es, this message translates to:
  /// **'Dentro de una rutina'**
  String get tutorialSupersetTabTitle;

  /// No description provided for @tutorialSupersetTabBody.
  ///
  /// In es, this message translates to:
  /// **'Las superseries se arman en el editor de la rutina, no durante el entreno.'**
  String get tutorialSupersetTabBody;

  /// No description provided for @tutorialSupersetCreateTitle.
  ///
  /// In es, this message translates to:
  /// **'Abre el editor'**
  String get tutorialSupersetCreateTitle;

  /// No description provided for @tutorialSupersetCreateBody.
  ///
  /// In es, this message translates to:
  /// **'Crea o edita una rutina. Ahora verás cómo agrupar ejercicios.'**
  String get tutorialSupersetCreateBody;

  /// No description provided for @tutorialSupersetJoinTitle.
  ///
  /// In es, this message translates to:
  /// **'Une con el de abajo'**
  String get tutorialSupersetJoinTitle;

  /// No description provided for @tutorialSupersetJoinBody.
  ///
  /// In es, this message translates to:
  /// **'Eso agrupa dos ejercicios en una superserie: se hacen seguidos y el descanso va al terminar el par.'**
  String get tutorialSupersetJoinBody;

  /// No description provided for @tutorialSupersetKindTitle.
  ///
  /// In es, this message translates to:
  /// **'Superserie o circuito'**
  String get tutorialSupersetKindTitle;

  /// No description provided for @tutorialSupersetKindBody.
  ///
  /// In es, this message translates to:
  /// **'Dos ejercicios son superserie. Si unes un tercero, se convierte en circuito.'**
  String get tutorialSupersetKindBody;

  /// No description provided for @tutorialSupersetRoundsTitle.
  ///
  /// In es, this message translates to:
  /// **'Rondas del grupo'**
  String get tutorialSupersetRoundsTitle;

  /// No description provided for @tutorialSupersetRoundsBody.
  ///
  /// In es, this message translates to:
  /// **'Las rondas son las vueltas al grupo. El descanso va al terminar cada ronda, no entre ejercicios.'**
  String get tutorialSupersetRoundsBody;

  /// No description provided for @tutorialFoodLogTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar y editar comidas'**
  String get tutorialFoodLogTitle;

  /// No description provided for @tutorialFoodLogSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cambia el día, edita el presupuesto y ajusta un alimento antes de guardar'**
  String get tutorialFoodLogSubtitle;

  /// No description provided for @tutorialFoodLogWeekTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambia de día'**
  String get tutorialFoodLogWeekTitle;

  /// No description provided for @tutorialFoodLogWeekBody.
  ///
  /// In es, this message translates to:
  /// **'La tira de la semana abre otro día del diario. No puedes adelantar al futuro.'**
  String get tutorialFoodLogWeekBody;

  /// No description provided for @tutorialFoodLogBudgetTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar la meta'**
  String get tutorialFoodLogBudgetTitle;

  /// No description provided for @tutorialFoodLogBudgetBody.
  ///
  /// In es, this message translates to:
  /// **'Aquí cambias el presupuesto calórico del día y cómo se reparte entre comidas.'**
  String get tutorialFoodLogBudgetBody;

  /// No description provided for @tutorialFoodLogAddTitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir a una comida'**
  String get tutorialFoodLogAddTitle;

  /// No description provided for @tutorialFoodLogAddBody.
  ///
  /// In es, this message translates to:
  /// **'El + de desayuno, comida, cena o snack abre el registro de ese bloque.'**
  String get tutorialFoodLogAddBody;

  /// No description provided for @tutorialFoodLogSearchTitle.
  ///
  /// In es, this message translates to:
  /// **'Busca el alimento'**
  String get tutorialFoodLogSearchTitle;

  /// No description provided for @tutorialFoodLogSearchBody.
  ///
  /// In es, this message translates to:
  /// **'Escribe el nombre. Al elegirlo, la siguiente pantalla deja cambiar gramos, nombre y macros antes de guardar.'**
  String get tutorialFoodLogSearchBody;

  /// No description provided for @tutorialFoodLogModesTitle.
  ///
  /// In es, this message translates to:
  /// **'Otras formas de registrar'**
  String get tutorialFoodLogModesTitle;

  /// No description provided for @tutorialFoodLogModesBody.
  ///
  /// In es, this message translates to:
  /// **'Rápido describe el plato con IA. Foto y código de barras están en planes de pago. Manual es por macros.'**
  String get tutorialFoodLogModesBody;

  /// No description provided for @tutorialMealPlannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Menú 7 días y Chef IA'**
  String get tutorialMealPlannerTitle;

  /// No description provided for @tutorialMealPlannerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Arma la semana, la lista del súper y un plato con lo que ya tienes'**
  String get tutorialMealPlannerSubtitle;

  /// No description provided for @tutorialMealPlannerEntryTitle.
  ///
  /// In es, this message translates to:
  /// **'Abre el menú y el chef'**
  String get tutorialMealPlannerEntryTitle;

  /// No description provided for @tutorialMealPlannerEntryBody.
  ///
  /// In es, this message translates to:
  /// **'Este botón entra al plan de 7 días y al chef que cocina con lo que hay en tu despensa.'**
  String get tutorialMealPlannerEntryBody;

  /// No description provided for @tutorialMealPlannerTabsTitle.
  ///
  /// In es, this message translates to:
  /// **'Dos modos'**
  String get tutorialMealPlannerTabsTitle;

  /// No description provided for @tutorialMealPlannerTabsBody.
  ///
  /// In es, this message translates to:
  /// **'Menú 7 días arma la semana y la lista del súper. Chef con mi despensa improvisa un plato con lo que ya tienes.'**
  String get tutorialMealPlannerTabsBody;

  /// No description provided for @tutorialMealPlannerTargetTitle.
  ///
  /// In es, this message translates to:
  /// **'Usa tu meta de hoy'**
  String get tutorialMealPlannerTargetTitle;

  /// No description provided for @tutorialMealPlannerTargetBody.
  ///
  /// In es, this message translates to:
  /// **'El menú se calcula con tus calorías y tu proteína. Si cambias la meta en Comida, el siguiente menú sale con esos números.'**
  String get tutorialMealPlannerTargetBody;

  /// No description provided for @tutorialMealPlannerPrefsTitle.
  ///
  /// In es, this message translates to:
  /// **'Gustos y restricciones'**
  String get tutorialMealPlannerPrefsTitle;

  /// No description provided for @tutorialMealPlannerPrefsBody.
  ///
  /// In es, this message translates to:
  /// **'Es opcional. Puedes pedir sin lactosa, económico, comida casera o sin pescado. Si lo dejas vacío, propone un menú general.'**
  String get tutorialMealPlannerPrefsBody;

  /// No description provided for @tutorialMealPlannerGenerateTitle.
  ///
  /// In es, this message translates to:
  /// **'Genera la semana'**
  String get tutorialMealPlannerGenerateTitle;

  /// No description provided for @tutorialMealPlannerGenerateBody.
  ///
  /// In es, this message translates to:
  /// **'Crea 7 días de comidas y la lista del súper. No las anota solas en el diario. Si ya tienes un menú, este botón lo reemplaza. En el plan gratis hace falta tu propia clave de IA.'**
  String get tutorialMealPlannerGenerateBody;

  /// No description provided for @tutorialMealPlannerDayTitle.
  ///
  /// In es, this message translates to:
  /// **'Los días y sus comidas'**
  String get tutorialMealPlannerDayTitle;

  /// No description provided for @tutorialMealPlannerDayBody.
  ///
  /// In es, this message translates to:
  /// **'Cada día lista sus platos con calorías y proteína. Si todavía no generaste el tuyo, ves un ejemplo con el mismo formato.'**
  String get tutorialMealPlannerDayBody;

  /// No description provided for @tutorialMealPlannerRecipeTitle.
  ///
  /// In es, this message translates to:
  /// **'Ver la receta'**
  String get tutorialMealPlannerRecipeTitle;

  /// No description provided for @tutorialMealPlannerRecipeBody.
  ///
  /// In es, this message translates to:
  /// **'Ver detalles abre ingredientes y pasos. La primera vez los pide a la IA y después quedan guardados en ese menú.'**
  String get tutorialMealPlannerRecipeBody;

  /// No description provided for @tutorialMealPlannerLogTitle.
  ///
  /// In es, this message translates to:
  /// **'Registrar en el día'**
  String get tutorialMealPlannerLogTitle;

  /// No description provided for @tutorialMealPlannerLogBody.
  ///
  /// In es, this message translates to:
  /// **'El + anota ese plato en el diario de hoy, en el desayuno, la comida, la cena o el snack que le corresponde.'**
  String get tutorialMealPlannerLogBody;

  /// No description provided for @tutorialMealPlannerShoppingTitle.
  ///
  /// In es, this message translates to:
  /// **'Lista del súper'**
  String get tutorialMealPlannerShoppingTitle;

  /// No description provided for @tutorialMealPlannerShoppingBody.
  ///
  /// In es, this message translates to:
  /// **'Agrupa lo que hay que comprar. Márcalo mientras armas el súper. Esas marcas se borran al salir o al regenerar el menú.'**
  String get tutorialMealPlannerShoppingBody;

  /// No description provided for @tutorialMealPlannerChefTitle.
  ///
  /// In es, this message translates to:
  /// **'Chef con tu despensa'**
  String get tutorialMealPlannerChefTitle;

  /// No description provided for @tutorialMealPlannerChefBody.
  ///
  /// In es, this message translates to:
  /// **'Úsalo cuando no quieres la semana completa, sino un plato con lo que ya tienes en el refri o la alacena.'**
  String get tutorialMealPlannerChefBody;

  /// No description provided for @tutorialMealPlannerPantryTitle.
  ///
  /// In es, this message translates to:
  /// **'Escribe lo que tienes'**
  String get tutorialMealPlannerPantryTitle;

  /// No description provided for @tutorialMealPlannerPantryBody.
  ///
  /// In es, this message translates to:
  /// **'Lista ingredientes sueltos: atún, huevos, tortillas, aguacate. Mientras más concreto, mejor sale la receta.'**
  String get tutorialMealPlannerPantryBody;

  /// No description provided for @tutorialMealPlannerCookTitle.
  ///
  /// In es, this message translates to:
  /// **'Crea la receta'**
  String get tutorialMealPlannerCookTitle;

  /// No description provided for @tutorialMealPlannerCookBody.
  ///
  /// In es, this message translates to:
  /// **'Propone un plato que cabe en las calorías que te faltan hoy y apunta a una buena porción de proteína.'**
  String get tutorialMealPlannerCookBody;

  /// No description provided for @tutorialMealPlannerSaveTitle.
  ///
  /// In es, this message translates to:
  /// **'Guárdalo en el diario'**
  String get tutorialMealPlannerSaveTitle;

  /// No description provided for @tutorialMealPlannerSaveBody.
  ///
  /// In es, this message translates to:
  /// **'Registrar este plato hoy lo anota como comida. Puedes volver a pedirle al chef cuando cambien los ingredientes.'**
  String get tutorialMealPlannerSaveBody;

  /// No description provided for @tutorialWorkoutSessionTitle.
  ///
  /// In es, this message translates to:
  /// **'Durante el entreno'**
  String get tutorialWorkoutSessionTitle;

  /// No description provided for @tutorialWorkoutSessionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza desde una rutina y edita la sesión'**
  String get tutorialWorkoutSessionSubtitle;

  /// No description provided for @tutorialWorkoutSessionNeedsRoutine.
  ///
  /// In es, this message translates to:
  /// **'Crea al menos una rutina con ejercicios antes de este tutorial'**
  String get tutorialWorkoutSessionNeedsRoutine;

  /// No description provided for @tutorialWorkoutSessionStartTitle.
  ///
  /// In es, this message translates to:
  /// **'Empieza desde una rutina'**
  String get tutorialWorkoutSessionStartTitle;

  /// No description provided for @tutorialWorkoutSessionStartBody.
  ///
  /// In es, this message translates to:
  /// **'Desde aquí eliges una rutina ya creada y lanzas el entreno. Si no hay uno en curso, abrimos una sesión de práctica y la cancelamos al terminar el tutorial.'**
  String get tutorialWorkoutSessionStartBody;

  /// No description provided for @tutorialWorkoutSessionAddTitle.
  ///
  /// In es, this message translates to:
  /// **'Añade ejercicios'**
  String get tutorialWorkoutSessionAddTitle;

  /// No description provided for @tutorialWorkoutSessionAddBody.
  ///
  /// In es, this message translates to:
  /// **'Si en el momento quieres algo que no estaba en la rutina, añádelo aquí. No cambia la rutina guardada.'**
  String get tutorialWorkoutSessionAddBody;

  /// No description provided for @tutorialWorkoutSessionSwapTitle.
  ///
  /// In es, this message translates to:
  /// **'Intercambia un ejercicio'**
  String get tutorialWorkoutSessionSwapTitle;

  /// No description provided for @tutorialWorkoutSessionSwapBody.
  ///
  /// In es, this message translates to:
  /// **'El menú ⋯ permite cambiarlo por uno similar o quitarlo. Solo afecta a este entreno.'**
  String get tutorialWorkoutSessionSwapBody;

  /// No description provided for @tutorialWorkoutSessionReorderTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambia el orden'**
  String get tutorialWorkoutSessionReorderTitle;

  /// No description provided for @tutorialWorkoutSessionReorderBody.
  ///
  /// In es, this message translates to:
  /// **'Arrastra el asa para reordenar. El orden de esta sesión no modifica la rutina.'**
  String get tutorialWorkoutSessionReorderBody;

  /// No description provided for @tutorialWorkoutSessionRestTitle.
  ///
  /// In es, this message translates to:
  /// **'Tiempo de descanso'**
  String get tutorialWorkoutSessionRestTitle;

  /// No description provided for @tutorialWorkoutSessionRestBody.
  ///
  /// In es, this message translates to:
  /// **'Aquí eliges cuánto descansar entre series. El temporizador arranca al completar una serie.'**
  String get tutorialWorkoutSessionRestBody;

  /// No description provided for @tutorialWorkoutSessionAddSetTitle.
  ///
  /// In es, this message translates to:
  /// **'Añade series'**
  String get tutorialWorkoutSessionAddSetTitle;

  /// No description provided for @tutorialWorkoutSessionAddSetBody.
  ///
  /// In es, this message translates to:
  /// **'Si necesitas una serie extra, pulsa aquí. Las series de más solo valen para este entreno.'**
  String get tutorialWorkoutSessionAddSetBody;

  /// No description provided for @tutorialWorkoutSessionRemoveSetTitle.
  ///
  /// In es, this message translates to:
  /// **'Quita una serie'**
  String get tutorialWorkoutSessionRemoveSetTitle;

  /// No description provided for @tutorialWorkoutSessionRemoveSetBody.
  ///
  /// In es, this message translates to:
  /// **'Desliza la serie hacia la izquierda para eliminarla si te pasaste o no la vas a hacer.'**
  String get tutorialWorkoutSessionRemoveSetBody;

  /// No description provided for @tutorialSetTypeStartTitle.
  ///
  /// In es, this message translates to:
  /// **'Abre el entreno'**
  String get tutorialSetTypeStartTitle;

  /// No description provided for @tutorialSetTypeStartBody.
  ///
  /// In es, this message translates to:
  /// **'Desde aquí se lanza la sesión. Si no hay un entreno en curso, abrimos uno de práctica con una rutina tuya y lo cancelamos al terminar.'**
  String get tutorialSetTypeStartBody;

  /// No description provided for @tutorialSetWarmupTitle.
  ///
  /// In es, this message translates to:
  /// **'Series de aproximación'**
  String get tutorialSetWarmupTitle;

  /// No description provided for @tutorialSetWarmupSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Prepara el músculo antes del peso de trabajo'**
  String get tutorialSetWarmupSubtitle;

  /// No description provided for @tutorialSetWarmupBadgeTitle.
  ///
  /// In es, this message translates to:
  /// **'El círculo con W'**
  String get tutorialSetWarmupBadgeTitle;

  /// No description provided for @tutorialSetWarmupBadgeBody.
  ///
  /// In es, this message translates to:
  /// **'Toca el círculo de la serie hasta que muestre W. También puedes usar + Series de aproximación para insertar dos series más ligeras delante. Si las marcas hechas, entran al volumen. No cuentan para el rango ni para las series de la semana.'**
  String get tutorialSetWarmupBadgeBody;

  /// No description provided for @tutorialSetDropsetTitle.
  ///
  /// In es, this message translates to:
  /// **'Dropsets'**
  String get tutorialSetDropsetTitle;

  /// No description provided for @tutorialSetDropsetSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cada bajada de peso va en su propia serie'**
  String get tutorialSetDropsetSubtitle;

  /// No description provided for @tutorialSetDropsetBadgeTitle.
  ///
  /// In es, this message translates to:
  /// **'El círculo con D'**
  String get tutorialSetDropsetBadgeTitle;

  /// No description provided for @tutorialSetDropsetBadgeBody.
  ///
  /// In es, this message translates to:
  /// **'Toca el círculo hasta que muestre D. Anota cada bajada con el peso y las repeticiones que hiciste. Cuenta en el volumen. La app no baja el peso sola.'**
  String get tutorialSetDropsetBadgeBody;

  /// No description provided for @tutorialSetFailureTitle.
  ///
  /// In es, this message translates to:
  /// **'Series al fallo'**
  String get tutorialSetFailureTitle;

  /// No description provided for @tutorialSetFailureSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuando no sale ni una repetición más'**
  String get tutorialSetFailureSubtitle;

  /// No description provided for @tutorialSetFailureBadgeTitle.
  ///
  /// In es, this message translates to:
  /// **'El círculo con F'**
  String get tutorialSetFailureBadgeTitle;

  /// No description provided for @tutorialSetFailureBadgeBody.
  ///
  /// In es, this message translates to:
  /// **'Toca el círculo hasta que muestre F y márcala hecha. No pide repeticiones en reserva: queda en 0. Cuenta en el volumen y la recuperación la trata como la serie más exigente.'**
  String get tutorialSetFailureBadgeBody;

  /// No description provided for @tutorialWorkoutDemoName.
  ///
  /// In es, this message translates to:
  /// **'Entreno de práctica'**
  String get tutorialWorkoutDemoName;

  /// No description provided for @tutorialPendingNudgeLabel.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, one{1 tutorial pendiente} other{{count} tutoriales pendientes}}'**
  String tutorialPendingNudgeLabel(int count);

  /// No description provided for @tutorialPendingNudgeSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Tutoriales pendientes'**
  String get tutorialPendingNudgeSheetTitle;

  /// No description provided for @tutorialPendingNudgeSheetBody.
  ///
  /// In es, this message translates to:
  /// **'Puedes marcarlos todos como hechos o te recordamos este aviso mañana.'**
  String get tutorialPendingNudgeSheetBody;

  /// No description provided for @tutorialPendingNudgeMarkAll.
  ///
  /// In es, this message translates to:
  /// **'Marcar todos los tutoriales como terminados'**
  String get tutorialPendingNudgeMarkAll;

  /// No description provided for @tutorialPendingNudgeRemindLater.
  ///
  /// In es, this message translates to:
  /// **'Recordarme más tarde'**
  String get tutorialPendingNudgeRemindLater;

  /// No description provided for @profileHubOfflineSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Catálogo de ejercicios sin conexión'**
  String get profileHubOfflineSubtitle;

  /// No description provided for @profileHubAccountSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Alumnos, seguridad y eliminar cuenta'**
  String get profileHubAccountSubtitle;

  /// No description provided for @profileHubStudents.
  ///
  /// In es, this message translates to:
  /// **'Mis alumnos'**
  String get profileHubStudents;

  /// No description provided for @profileHubStudentsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Gestiona tu roster de atletas'**
  String get profileHubStudentsSubtitle;

  /// No description provided for @emptyRoutinesTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu biblioteca está vacía'**
  String get emptyRoutinesTitle;

  /// No description provided for @emptyRoutinesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Crea tu primera rutina o genera una con el Coach IA.'**
  String get emptyRoutinesSubtitle;

  /// No description provided for @emptyRoutinesAction.
  ///
  /// In es, this message translates to:
  /// **'Crear rutina'**
  String get emptyRoutinesAction;

  /// No description provided for @emptyWorkoutsTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay entrenos'**
  String get emptyWorkoutsTitle;

  /// No description provided for @emptyWorkoutsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuando completes una sesión, aparecerá aquí tu historial.'**
  String get emptyWorkoutsSubtitle;

  /// No description provided for @emptyFeedTitle.
  ///
  /// In es, this message translates to:
  /// **'El feed está en silencio'**
  String get emptyFeedTitle;

  /// No description provided for @emptyFeedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Entrena, comparte un PR o añade amigos para ver actividad.'**
  String get emptyFeedSubtitle;

  /// No description provided for @coachWelcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu coach personal'**
  String get coachWelcomeTitle;

  /// No description provided for @coachWelcomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Pregunta por rutinas, nutrición o técnica. Empieza con una sugerencia.'**
  String get coachWelcomeSubtitle;

  /// No description provided for @progressRecordsSection.
  ///
  /// In es, this message translates to:
  /// **'Récords personales'**
  String get progressRecordsSection;

  /// No description provided for @progressOverviewSection.
  ///
  /// In es, this message translates to:
  /// **'Resumen'**
  String get progressOverviewSection;

  /// No description provided for @feedReactAction.
  ///
  /// In es, this message translates to:
  /// **'Reaccionar'**
  String get feedReactAction;

  /// No description provided for @feedCommentAction.
  ///
  /// In es, this message translates to:
  /// **'Comentar'**
  String get feedCommentAction;

  /// No description provided for @feedEmptyCreatePost.
  ///
  /// In es, this message translates to:
  /// **'Crear publicación'**
  String get feedEmptyCreatePost;

  /// No description provided for @feedEmptyFindFriends.
  ///
  /// In es, this message translates to:
  /// **'Buscar amigos'**
  String get feedEmptyFindFriends;

  /// No description provided for @friendStatusAdd.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get friendStatusAdd;

  /// No description provided for @friendStatusPending.
  ///
  /// In es, this message translates to:
  /// **'Pendiente'**
  String get friendStatusPending;

  /// No description provided for @friendStatusFriends.
  ///
  /// In es, this message translates to:
  /// **'Amigos'**
  String get friendStatusFriends;

  /// No description provided for @leaderboardFilterScope.
  ///
  /// In es, this message translates to:
  /// **'Alcance'**
  String get leaderboardFilterScope;

  /// No description provided for @leaderboardFilterPeriod.
  ///
  /// In es, this message translates to:
  /// **'Período'**
  String get leaderboardFilterPeriod;

  /// No description provided for @leaderboardFilterMetric.
  ///
  /// In es, this message translates to:
  /// **'Métrica'**
  String get leaderboardFilterMetric;

  /// No description provided for @socialHeroInvite.
  ///
  /// In es, this message translates to:
  /// **'Invitar amigo'**
  String get socialHeroInvite;

  /// No description provided for @feedComposePhoto.
  ///
  /// In es, this message translates to:
  /// **'Foto'**
  String get feedComposePhoto;

  /// No description provided for @feedComposeCamera.
  ///
  /// In es, this message translates to:
  /// **'Cámara'**
  String get feedComposeCamera;

  /// No description provided for @feedComposePr.
  ///
  /// In es, this message translates to:
  /// **'Récord'**
  String get feedComposePr;

  /// No description provided for @profileHubReferralsTitle.
  ///
  /// In es, this message translates to:
  /// **'Referidos'**
  String get profileHubReferralsTitle;

  /// No description provided for @profileHubReferralsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu código, amigos invitados y planes gratis'**
  String get profileHubReferralsSubtitle;

  /// No description provided for @referralYourCode.
  ///
  /// In es, this message translates to:
  /// **'Tu código'**
  String get referralYourCode;

  /// No description provided for @referralCodeCopied.
  ///
  /// In es, this message translates to:
  /// **'Código copiado'**
  String get referralCodeCopied;

  /// No description provided for @referralProgressTitle.
  ///
  /// In es, this message translates to:
  /// **'Referidos activos'**
  String get referralProgressTitle;

  /// No description provided for @referralProgressSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{active} de {needed} activos · Gymrat a los 3, Pro a los 5'**
  String referralProgressSubtitle(int active, int needed);

  /// No description provided for @referralConditionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Condiciones'**
  String get referralConditionsTitle;

  /// No description provided for @referralConditionsBody.
  ///
  /// In es, this message translates to:
  /// **'Un referido cuenta como activo durante su primera semana en la app. A partir de la segunda, necesita al menos 2 entrenos completados en la semana anterior (lunes a domingo). Con 3 referidos activos tienes Gymrat gratis; con 5, Gymrat Pro. Si bajas de esos números, el plan de referidos se ajusta o se pierde. Una compra en la tienda no se toca.'**
  String get referralConditionsBody;

  /// No description provided for @referralListTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus referidos'**
  String get referralListTitle;

  /// No description provided for @referralListEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no has invitado a nadie. Comparte tu código.'**
  String get referralListEmpty;

  /// No description provided for @referralStatusActive.
  ///
  /// In es, this message translates to:
  /// **'Activo'**
  String get referralStatusActive;

  /// No description provided for @referralStatusInactive.
  ///
  /// In es, this message translates to:
  /// **'Inactivo'**
  String get referralStatusInactive;

  /// No description provided for @subscriptionReferral.
  ///
  /// In es, this message translates to:
  /// **'Referidos'**
  String get subscriptionReferral;

  /// No description provided for @onboardingDiscoveryTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te enteraste de FORGEN?'**
  String get onboardingDiscoveryTitle;

  /// No description provided for @onboardingDiscoverySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige una opción. Nos ayuda a saber qué está funcionando.'**
  String get onboardingDiscoverySubtitle;

  /// No description provided for @onboardingDiscoveryRequired.
  ///
  /// In es, this message translates to:
  /// **'Elige cómo te enteraste de FORGEN.'**
  String get onboardingDiscoveryRequired;

  /// No description provided for @onboardingDiscoveryReferral.
  ///
  /// In es, this message translates to:
  /// **'Referido'**
  String get onboardingDiscoveryReferral;

  /// No description provided for @onboardingDiscoveryTiktok.
  ///
  /// In es, this message translates to:
  /// **'TikTok'**
  String get onboardingDiscoveryTiktok;

  /// No description provided for @onboardingDiscoveryFacebook.
  ///
  /// In es, this message translates to:
  /// **'Facebook'**
  String get onboardingDiscoveryFacebook;

  /// No description provided for @onboardingDiscoveryInstagram.
  ///
  /// In es, this message translates to:
  /// **'Instagram'**
  String get onboardingDiscoveryInstagram;

  /// No description provided for @onboardingDiscoveryOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get onboardingDiscoveryOther;

  /// No description provided for @onboardingReferralTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Te refirió un amigo?'**
  String get onboardingReferralTitle;

  /// No description provided for @onboardingReferralSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Si tienes su código, escríbelo aquí. Es opcional y no se mostrará en tu perfil.'**
  String get onboardingReferralSubtitle;

  /// No description provided for @onboardingReferralHint.
  ///
  /// In es, this message translates to:
  /// **'482KMT'**
  String get onboardingReferralHint;

  /// No description provided for @onboardingReferralSkip.
  ///
  /// In es, this message translates to:
  /// **'Continuar sin código'**
  String get onboardingReferralSkip;

  /// No description provided for @onboardingReferralInvalid.
  ///
  /// In es, this message translates to:
  /// **'Ese código no tiene el formato correcto.'**
  String get onboardingReferralInvalid;

  /// No description provided for @onboardingReferralNotFound.
  ///
  /// In es, this message translates to:
  /// **'No encontramos ese código.'**
  String get onboardingReferralNotFound;

  /// No description provided for @onboardingReferralSelf.
  ///
  /// In es, this message translates to:
  /// **'No puedes usar tu propio código.'**
  String get onboardingReferralSelf;

  /// No description provided for @onboardingReferralFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar el código. Inténtalo de nuevo.'**
  String get onboardingReferralFailed;

  /// No description provided for @notificationCenterTitle.
  ///
  /// In es, this message translates to:
  /// **'Notificaciones'**
  String get notificationCenterTitle;

  /// No description provided for @notificationCenterSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Llegan al celular. Vienen activadas.'**
  String get notificationCenterSubtitle;

  /// No description provided for @profileHubNotificationsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Descanso, amistades y actividad social'**
  String get profileHubNotificationsSubtitle;

  /// No description provided for @notificationRestTitle.
  ///
  /// In es, this message translates to:
  /// **'Fin del descanso'**
  String get notificationRestTitle;

  /// No description provided for @notificationRestSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Aviso cuando termina el tiempo entre series.'**
  String get notificationRestSubtitle;

  /// No description provided for @notificationFriendRequestsTitle.
  ///
  /// In es, this message translates to:
  /// **'Solicitudes de amistad'**
  String get notificationFriendRequestsTitle;

  /// No description provided for @notificationFriendRequestsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuando alguien quiere agregarte.'**
  String get notificationFriendRequestsSubtitle;

  /// No description provided for @notificationCommentsTitle.
  ///
  /// In es, this message translates to:
  /// **'Comentarios y reacciones'**
  String get notificationCommentsTitle;

  /// No description provided for @notificationCommentsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Cuando responden o reaccionan a una publicación.'**
  String get notificationCommentsSubtitle;

  /// No description provided for @notificationRoutinesTitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas y alumnos'**
  String get notificationRoutinesTitle;

  /// No description provided for @notificationRoutinesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Rutinas compartidas y solicitudes de entrenador.'**
  String get notificationRoutinesSubtitle;

  /// No description provided for @notificationFriendActivityTitle.
  ///
  /// In es, this message translates to:
  /// **'Actividad de amigos'**
  String get notificationFriendActivityTitle;

  /// No description provided for @notificationFriendActivitySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Entrenamientos, publicaciones, niveles y récords.'**
  String get notificationFriendActivitySubtitle;

  /// No description provided for @feedComposerPrompt.
  ///
  /// In es, this message translates to:
  /// **'¿Qué entrenaste hoy?'**
  String get feedComposerPrompt;

  /// No description provided for @feedComposerLockedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tus entrenos y logros se comparten solos'**
  String get feedComposerLockedSubtitle;

  /// No description provided for @feedPlanBadge.
  ///
  /// In es, this message translates to:
  /// **'Gymrat'**
  String get feedPlanBadge;

  /// No description provided for @feedFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todo'**
  String get feedFilterAll;

  /// No description provided for @feedFilterWorkouts.
  ///
  /// In es, this message translates to:
  /// **'Entrenos'**
  String get feedFilterWorkouts;

  /// No description provided for @feedFilterAchievements.
  ///
  /// In es, this message translates to:
  /// **'Logros'**
  String get feedFilterAchievements;

  /// No description provided for @feedFilterPosts.
  ///
  /// In es, this message translates to:
  /// **'Publicaciones'**
  String get feedFilterPosts;

  /// No description provided for @feedFilterEmpty.
  ///
  /// In es, this message translates to:
  /// **'Nada por aquí esta semana.'**
  String get feedFilterEmpty;

  /// No description provided for @feedWorkoutModeGym.
  ///
  /// In es, this message translates to:
  /// **'Entreno'**
  String get feedWorkoutModeGym;

  /// No description provided for @feedWorkoutModeRun.
  ///
  /// In es, this message translates to:
  /// **'Carrera'**
  String get feedWorkoutModeRun;

  /// No description provided for @feedWorkoutModeHyrox.
  ///
  /// In es, this message translates to:
  /// **'Hyrox'**
  String get feedWorkoutModeHyrox;

  /// No description provided for @feedStatExercises.
  ///
  /// In es, this message translates to:
  /// **'Ejercicios'**
  String get feedStatExercises;

  /// No description provided for @feedStatSets.
  ///
  /// In es, this message translates to:
  /// **'Series'**
  String get feedStatSets;

  /// No description provided for @feedStatPace.
  ///
  /// In es, this message translates to:
  /// **'Ritmo'**
  String get feedStatPace;

  /// No description provided for @feedAchievementMilestone.
  ///
  /// In es, this message translates to:
  /// **'Nueva medalla'**
  String get feedAchievementMilestone;

  /// No description provided for @feedAchievementLevelUp.
  ///
  /// In es, this message translates to:
  /// **'Subió de nivel'**
  String get feedAchievementLevelUp;

  /// No description provided for @feedAchievementLevelUpSelf.
  ///
  /// In es, this message translates to:
  /// **'Subiste de nivel'**
  String get feedAchievementLevelUpSelf;

  /// No description provided for @feedAchievementPr.
  ///
  /// In es, this message translates to:
  /// **'Nuevo récord'**
  String get feedAchievementPr;

  /// No description provided for @feedSeeMore.
  ///
  /// In es, this message translates to:
  /// **'ver más'**
  String get feedSeeMore;

  /// No description provided for @feedSeeLess.
  ///
  /// In es, this message translates to:
  /// **'ver menos'**
  String get feedSeeLess;

  /// No description provided for @feedRoutineLabel.
  ///
  /// In es, this message translates to:
  /// **'Rutina'**
  String get feedRoutineLabel;

  /// No description provided for @feedRoutineView.
  ///
  /// In es, this message translates to:
  /// **'Ver rutina'**
  String get feedRoutineView;

  /// No description provided for @feedRoutineByAuthor.
  ///
  /// In es, this message translates to:
  /// **'Rutina de {name}'**
  String feedRoutineByAuthor(String name);

  /// No description provided for @feedRoutineMore.
  ///
  /// In es, this message translates to:
  /// **'+{count} más'**
  String feedRoutineMore(int count);

  /// No description provided for @feedRoutineSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar en mis rutinas'**
  String get feedRoutineSave;

  /// No description provided for @feedRoutineOwnHint.
  ///
  /// In es, this message translates to:
  /// **'Así la ven tus amigos. Pueden guardarla en sus rutinas.'**
  String get feedRoutineOwnHint;

  /// No description provided for @feedPostMenuTooltip.
  ///
  /// In es, this message translates to:
  /// **'Opciones'**
  String get feedPostMenuTooltip;

  /// No description provided for @feedComposeHintRich.
  ///
  /// In es, this message translates to:
  /// **'Cuenta cómo te fue, comparte una rutina o presume tu récord…'**
  String get feedComposeHintRich;

  /// No description provided for @feedComposeEmptyRich.
  ///
  /// In es, this message translates to:
  /// **'Escribe algo o añade fotos, una rutina o un récord'**
  String get feedComposeEmptyRich;

  /// No description provided for @feedComposeRoutine.
  ///
  /// In es, this message translates to:
  /// **'Rutina'**
  String get feedComposeRoutine;

  /// No description provided for @feedComposePhotosLimit.
  ///
  /// In es, this message translates to:
  /// **'Máximo {max} fotos por publicación'**
  String feedComposePhotosLimit(int max);

  /// No description provided for @feedComposePickRoutine.
  ///
  /// In es, this message translates to:
  /// **'Elige una rutina'**
  String get feedComposePickRoutine;

  /// No description provided for @feedComposeNoRoutines.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes rutinas guardadas'**
  String get feedComposeNoRoutines;

  /// No description provided for @feedComposePickPr.
  ///
  /// In es, this message translates to:
  /// **'Elige un récord'**
  String get feedComposePickPr;

  /// No description provided for @feedComposeAudience.
  ///
  /// In es, this message translates to:
  /// **'Lo verán tus amigos durante 7 días'**
  String get feedComposeAudience;

  /// No description provided for @feedComposeDiscardTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Descartar publicación?'**
  String get feedComposeDiscardTitle;

  /// No description provided for @feedComposeDiscardBody.
  ///
  /// In es, this message translates to:
  /// **'Se perderán el texto y las fotos que elegiste.'**
  String get feedComposeDiscardBody;

  /// No description provided for @feedComposeDiscard.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get feedComposeDiscard;

  /// No description provided for @feedComposeKeepEditing.
  ///
  /// In es, this message translates to:
  /// **'Seguir editando'**
  String get feedComposeKeepEditing;

  /// No description provided for @feedComposeRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get feedComposeRemove;

  /// No description provided for @feedPlanGateTitle.
  ///
  /// In es, this message translates to:
  /// **'Publica en el feed con Gymrat'**
  String get feedPlanGateTitle;

  /// No description provided for @feedPlanGateSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con Gymrat o Gymrat Pro compartes fotos, rutinas y récords con tus amigos. Tus entrenos y logros se publican solos en cualquier plan.'**
  String get feedPlanGateSubtitle;

  /// No description provided for @feedPlanRequired.
  ///
  /// In es, this message translates to:
  /// **'Publicar en el feed es para Gymrat y Gymrat Pro.'**
  String get feedPlanRequired;

  /// No description provided for @routinePostToFeed.
  ///
  /// In es, this message translates to:
  /// **'Publicar en el feed'**
  String get routinePostToFeed;

  /// No description provided for @feedLoadFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el feed'**
  String get feedLoadFailed;

  /// No description provided for @feedRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get feedRetry;

  /// No description provided for @trainingPlanTitle.
  ///
  /// In es, this message translates to:
  /// **'Crear plan semanal'**
  String get trainingPlanTitle;

  /// No description provided for @trainingPlanGroupName.
  ///
  /// In es, this message translates to:
  /// **'Plan semanal'**
  String get trainingPlanGroupName;

  /// No description provided for @trainingPlanButtonSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Días, tiempo, prioridad y equipo: te armamos una rutina por día'**
  String get trainingPlanButtonSubtitle;

  /// No description provided for @trainingDaysTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántos días a la semana vas a entrenar?'**
  String get trainingDaysTitle;

  /// No description provided for @trainingDaysSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Armamos una rutina para cada día de entrenamiento.'**
  String get trainingDaysSubtitle;

  /// No description provided for @trainingDaysOption.
  ///
  /// In es, this message translates to:
  /// **'{count} días'**
  String trainingDaysOption(int count);

  /// No description provided for @trainingDaysSplit2.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo completo en las dos sesiones'**
  String get trainingDaysSplit2;

  /// No description provided for @trainingDaysSplit3.
  ///
  /// In es, this message translates to:
  /// **'Cuerpo completo, o torso y pierna según tu prioridad'**
  String get trainingDaysSplit3;

  /// No description provided for @trainingDaysSplit4.
  ///
  /// In es, this message translates to:
  /// **'Tren superior y tren inferior, dos veces'**
  String get trainingDaysSplit4;

  /// No description provided for @trainingDaysSplit5.
  ///
  /// In es, this message translates to:
  /// **'Torso, pierna y días de empuje y tirón'**
  String get trainingDaysSplit5;

  /// No description provided for @trainingDaysSplit6.
  ///
  /// In es, this message translates to:
  /// **'Empuje, tirón y pierna, dos veces por semana'**
  String get trainingDaysSplit6;

  /// No description provided for @trainingDaysRecommended.
  ///
  /// In es, this message translates to:
  /// **'Recomendado'**
  String get trainingDaysRecommended;

  /// No description provided for @trainingFocusTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué quieres mejorar primero?'**
  String get trainingFocusTitle;

  /// No description provided for @trainingFocusSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Esa zona recibe más volumen, sin descuidar el resto del cuerpo.'**
  String get trainingFocusSubtitle;

  /// No description provided for @trainingFocusSpecific.
  ///
  /// In es, this message translates to:
  /// **'O un músculo en específico'**
  String get trainingFocusSpecific;

  /// No description provided for @trainingFocusBodyHint.
  ///
  /// In es, this message translates to:
  /// **'También puedes tocar el maniquí'**
  String get trainingFocusBodyHint;

  /// No description provided for @trainingEquipmentTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Con qué equipo cuentas?'**
  String get trainingEquipmentTitle;

  /// No description provided for @trainingEquipmentSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Usamos los ejercicios más comunes que puedes hacer con tu equipo.'**
  String get trainingEquipmentSubtitle;

  /// No description provided for @trainingEquipmentCustomHint.
  ///
  /// In es, this message translates to:
  /// **'Marca lo que tienes. Tu peso corporal siempre cuenta.'**
  String get trainingEquipmentCustomHint;

  /// No description provided for @trainingPlanSelectDays.
  ///
  /// In es, this message translates to:
  /// **'Elige cuántos días vas a entrenar.'**
  String get trainingPlanSelectDays;

  /// No description provided for @trainingPlanSelectFocus.
  ///
  /// In es, this message translates to:
  /// **'Elige qué quieres priorizar.'**
  String get trainingPlanSelectFocus;

  /// No description provided for @trainingPlanSelectEquipment.
  ///
  /// In es, this message translates to:
  /// **'Elige el equipo que tienes.'**
  String get trainingPlanSelectEquipment;

  /// No description provided for @trainingPlanSeePlan.
  ///
  /// In es, this message translates to:
  /// **'Ver mi plan'**
  String get trainingPlanSeePlan;

  /// No description provided for @trainingPlanPreviewTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu plan de {count} días'**
  String trainingPlanPreviewTitle(int count);

  /// No description provided for @trainingPlanPreviewSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Al guardarlo se crean rutinas nuevas. El plan anterior se queda.'**
  String get trainingPlanPreviewSubtitle;

  /// No description provided for @trainingPlanGroupNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del grupo'**
  String get trainingPlanGroupNameLabel;

  /// No description provided for @trainingPlanGroupNameHint.
  ///
  /// In es, this message translates to:
  /// **'Así se agrupan las rutinas de este plan. Puedes cambiarlo.'**
  String get trainingPlanGroupNameHint;

  /// No description provided for @trainingPlanSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar {count} rutinas'**
  String trainingPlanSave(int count);

  /// No description provided for @trainingPlanSaved.
  ///
  /// In es, this message translates to:
  /// **'Listo, guardamos {count} rutinas.'**
  String trainingPlanSaved(int count);

  /// No description provided for @trainingPlanEmpty.
  ///
  /// In es, this message translates to:
  /// **'No encontramos ejercicios con ese equipo. Prueba con otra opción.'**
  String get trainingPlanEmpty;

  /// No description provided for @routineCleanupTitle.
  ///
  /// In es, this message translates to:
  /// **'Haz espacio para tu plan'**
  String get routineCleanupTitle;

  /// No description provided for @routineCleanupBody.
  ///
  /// In es, this message translates to:
  /// **'Tu plan trae {planCount} rutinas y ya tienes {used} de {limit}. Elige al menos {needed} para borrar.'**
  String routineCleanupBody(int planCount, int used, int limit, int needed);

  /// No description provided for @routineCleanupSelected.
  ///
  /// In es, this message translates to:
  /// **'{selected} de {needed} elegidas'**
  String routineCleanupSelected(int selected, int needed);

  /// No description provided for @routineCleanupWarning.
  ///
  /// In es, this message translates to:
  /// **'Las rutinas borradas no se pueden recuperar.'**
  String get routineCleanupWarning;

  /// No description provided for @trainingSessionTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto tiempo le dedicas a cada día?'**
  String get trainingSessionTitle;

  /// No description provided for @trainingSessionSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Con eso definimos qué tan largo queda el entreno.'**
  String get trainingSessionSubtitle;

  /// No description provided for @trainingSessionOneHourHint.
  ///
  /// In es, this message translates to:
  /// **'Hasta 5 ejercicios y 4 series por ejercicio.'**
  String get trainingSessionOneHourHint;

  /// No description provided for @trainingSessionNinetyHint.
  ///
  /// In es, this message translates to:
  /// **'Hasta 7 ejercicios y 4 series por ejercicio.'**
  String get trainingSessionNinetyHint;

  /// No description provided for @trainingSessionTwoHoursHint.
  ///
  /// In es, this message translates to:
  /// **'Hasta 9 ejercicios y 4 series por ejercicio.'**
  String get trainingSessionTwoHoursHint;

  /// No description provided for @trainingCardioTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cardio al final?'**
  String get trainingCardioTitle;

  /// No description provided for @trainingCardioHint.
  ///
  /// In es, this message translates to:
  /// **'{minutes} min al cierre de cada día.'**
  String trainingCardioHint(int minutes);

  /// No description provided for @trainingPlanSelectSession.
  ///
  /// In es, this message translates to:
  /// **'Elige cuánto va a durar cada entreno.'**
  String get trainingPlanSelectSession;

  /// No description provided for @trainingPlanSelectCardio.
  ///
  /// In es, this message translates to:
  /// **'Elige si quieres cardio al final.'**
  String get trainingPlanSelectCardio;

  /// No description provided for @routineCleanupConfirm.
  ///
  /// In es, this message translates to:
  /// **'Borrar {count} y guardar'**
  String routineCleanupConfirm(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
