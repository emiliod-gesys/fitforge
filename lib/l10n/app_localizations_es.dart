// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'FORGEN';

  @override
  String get save => 'Guardar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get notDefined => 'No definido';

  @override
  String get user => 'Usuario';

  @override
  String errorGeneric(String message) {
    return 'Error: $message';
  }

  @override
  String get enterValue => 'Ingresa el valor';

  @override
  String get years => 'años';

  @override
  String get loading => 'Cargando…';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get apply => 'Aplicar';

  @override
  String get generate => 'Generar';

  @override
  String get close => 'Cerrar';

  @override
  String get share => 'Compartir';

  @override
  String get view => 'Ver';

  @override
  String get active => 'Activo';

  @override
  String get minutes => 'min';

  @override
  String minSuffix(int n) {
    return '$n min';
  }

  @override
  String get navWorkout => 'Entreno';

  @override
  String get navTrain => 'Entrenar';

  @override
  String get navRoutines => 'Rutinas';

  @override
  String get trainTabToday => 'Entrenamiento';

  @override
  String get trainTabRoutines => 'Rutinas';

  @override
  String get navCoach => 'Coach';

  @override
  String get navFood => 'Comida';

  @override
  String get navProgress => 'Progreso';

  @override
  String get navSocial => 'Social';

  @override
  String get navStudents => 'Alumnos';

  @override
  String get navProfile => 'Perfil';

  @override
  String get coachAi => 'Coach IA';

  @override
  String get profileTitle => 'Perfil';

  @override
  String get profileDedication =>
      'Esta app nunca hubiera existido sin la motivación de mis hermanos Diego y Rodrigo, que me inspiraron a buscar un estilo de vida más saludable, LIGHT WEIGHT BABY!';

  @override
  String get personalData => 'Datos personales';

  @override
  String get profileOnboardingTitle => 'Completa tu perfil';

  @override
  String get profileOnboardingSubtitle =>
      'Necesitamos estos datos para personalizar entrenamientos, nutrición y progreso.';

  @override
  String get profileOnboardingNickname => 'Nombre o apodo';

  @override
  String get profileOnboardingContinue => 'Continuar';

  @override
  String get onboardingWelcomeTitle => 'Bienvenido a FORGEN';

  @override
  String get onboardingWelcomeSubtitle =>
      'Entrena, registra comida y mide tu progreso en un solo lugar.';

  @override
  String get onboardingWelcomeBulletTrain =>
      'Rutinas de gym, Hyrox y running con GPS';

  @override
  String get onboardingWelcomeBulletFood =>
      'Diario de comida con presupuesto calórico diario';

  @override
  String get onboardingWelcomeBulletProgress =>
      'XP, récords y progreso compartible';

  @override
  String get onboardingLanguageTitle => 'Elige tu idioma';

  @override
  String get onboardingLanguageSubtitle =>
      'Verás FORGEN en este idioma. Puedes cambiarlo después en Perfil.';

  @override
  String get fitnessGoalCalorieSurplus => 'Superávit moderado';

  @override
  String get fitnessGoalCalorieDeficit => 'Déficit moderado';

  @override
  String get fitnessGoalCalorieMaintenance => 'Mantenimiento calórico';

  @override
  String get fitnessGoalCalorieStrength => 'Mantenimiento o superávit';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get onboardingAboutYouTitle => 'Cuéntanos sobre ti';

  @override
  String get onboardingAboutYouSubtitle =>
      'Elige tu avatar y cuéntanos lo básico para personalizar calorías y progreso.';

  @override
  String get onboardingBodyTitle => 'Tu cuerpo';

  @override
  String get onboardingBodySubtitle =>
      'Usamos altura y peso para estimar calorías quemadas y tu meta diaria.';

  @override
  String get onboardingGoalsTitle => 'Tu objetivo';

  @override
  String get onboardingGoalsSubtitle =>
      'Define cómo entrenar y comer según lo que buscas.';

  @override
  String get onboardingModesTitle => '¿Cómo entrenas?';

  @override
  String get onboardingModesSubtitle =>
      'Activa modos extra si corres o preparas Hyrox. Siempre puedes cambiarlos en Perfil.';

  @override
  String get onboardingRoutineTitle => 'Tu primera rutina';

  @override
  String get onboardingRoutineSubtitle =>
      'Abre el editor real de rutinas, ponle nombre, añade ejercicios y guarda.';

  @override
  String get onboardingRoutineOpenAction => 'Abrir editor de rutinas';

  @override
  String get onboardingRoutineOpenHint =>
      'Es el mismo editor que en Entrenar → Rutinas. Necesitas un nombre y al menos un ejercicio antes de guardar.';

  @override
  String get onboardingRoutineNameHint => 'Mi primera rutina';

  @override
  String get onboardingRoutineExercisesTitle => 'Ejercicios';

  @override
  String get onboardingRoutineExercisesHint =>
      'Busca en el catálogo y elige uno o más. Puedes ajustar series y reps después en el editor.';

  @override
  String get onboardingRoutineAddExercise => 'Añadir ejercicio';

  @override
  String get onboardingRoutineExerciseRequired =>
      'Añade al menos un ejercicio antes de crear la rutina';

  @override
  String get onboardingRoutineCreateAction => 'Crear rutina';

  @override
  String get onboardingRoutineCreated =>
      '¡Rutina creada! La encontrarás en Entrenar → Rutinas.';

  @override
  String get onboardingRoutineNameRequired =>
      'Escribe un nombre para la rutina';

  @override
  String get onboardingFoodTitle => 'Registro rápido de comida';

  @override
  String get onboardingFoodSubtitle =>
      'Registra un desayuno con Quick add (IA), luego bórralo en Comida para aprender el flujo.';

  @override
  String get onboardingFoodOpenAction => 'Registrar desayuno';

  @override
  String get onboardingFoodOpenDiary => 'Ir a Comida';

  @override
  String get onboardingFoodPracticeBanner =>
      'Paso de onboarding: desliza esta entrada y bórrala para continuar.';

  @override
  String get onboardingFoodExampleName =>
      '2 huevos revueltos con queso y pan integral';

  @override
  String get onboardingFoodRegisterAction => 'Registrar comida';

  @override
  String get onboardingFoodRegistered =>
      'Comida registrada en tu diario de hoy.';

  @override
  String get onboardingFoodDeleteHint =>
      'Bórrala para terminar este paso — así aprendes el flujo completo.';

  @override
  String get onboardingFoodDeleted => 'Entrada eliminada. ¡Listo!';

  @override
  String get onboardingDoneTitle => '¡Todo listo!';

  @override
  String get onboardingDoneSubtitle =>
      'Tu perfil está configurado. Empieza tu primer entrenamiento cuando quieras.';

  @override
  String get onboardingDoneAction => 'Entrar a FORGEN';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingSkipModes => 'Continuar sin modos extra';

  @override
  String get onboardingSelectGoal => 'Selecciona un objetivo';

  @override
  String get onboardingSelectExperience => 'Selecciona tu nivel';

  @override
  String get onboardingSelectActivity =>
      'Selecciona tu nivel de actividad diaria';

  @override
  String get onboardingActivityTitle => 'Actividad diaria';

  @override
  String get onboardingActivitySubtitle =>
      '¿Qué tan activo eres fuera del gym? Nos ayuda a estimar calorías y metas de nutrición.';

  @override
  String get weightUpdateTitle => 'Actualiza tu peso';

  @override
  String get weightUpdateMessage =>
      'Han pasado más de 15 días desde tu último registro. Actualiza tu peso para mantener tus métricas precisas.';

  @override
  String get weightUpdateSave => 'Guardar peso';

  @override
  String get weightInvalid => 'Indica un peso válido';

  @override
  String get genderRequired => 'Selecciona tu género';

  @override
  String get heightInvalid => 'Indica una altura válida (50–280 cm)';

  @override
  String get ageInvalid => 'Indica una edad válida (13–119 años)';

  @override
  String get displayName => 'Nombre';

  @override
  String get displayNameTitle => 'Tu nombre';

  @override
  String get displayNameRequired => 'Escribe un nombre';

  @override
  String get age => 'Edad';

  @override
  String get gender => 'Género';

  @override
  String get height => 'Altura';

  @override
  String get preferredLanguage => 'Idioma preferido';

  @override
  String get unitSystem => 'Sistema de unidades';

  @override
  String get accentColor => 'Color de acento';

  @override
  String get accentColorHint => 'Personaliza el color principal de la app';

  @override
  String get accentGold => 'Dorado';

  @override
  String get accentOrange => 'Naranja';

  @override
  String get accentCobalt => 'Azul';

  @override
  String get accentViolet => 'Violeta';

  @override
  String get accentEmerald => 'Verde';

  @override
  String get accentRose => 'Rosado';

  @override
  String get accentCrimson => 'Carmesí';

  @override
  String get accentCyan => 'Cian';

  @override
  String get accentTeal => 'Turquesa';

  @override
  String get accentIndigo => 'Índigo';

  @override
  String get accentAmber => 'Ámbar';

  @override
  String get accentLime => 'Lima';

  @override
  String get kilograms => 'Kilogramos';

  @override
  String get pounds => 'Libras';

  @override
  String get bodyMetrics => 'Métricas corporales';

  @override
  String get trainingConfig => 'Configuración de entrenamiento';

  @override
  String get personalTrainerMode => 'Modo entrenador personal';

  @override
  String get personalTrainerModeSubtitle =>
      'Activa la pestaña Alumnos para monitorear clientes';

  @override
  String get personalTrainerModeEnabled =>
      'Modo entrenador activado. Pestaña Alumnos disponible.';

  @override
  String get personalTrainerModeDisabled => 'Modo entrenador desactivado.';

  @override
  String personalTrainerModeFailed(String message) {
    return 'No se pudo cambiar el modo: $message';
  }

  @override
  String get trainerModeRequired =>
      'Activa el modo entrenador personal en tu Perfil para usar esta sección.';

  @override
  String get studentsScreenHint =>
      'Envía una solicitud a tus amigos para agregarlos como alumnos. Solo verás sus datos cuando la acepten.';

  @override
  String studentsCount(int count) {
    return 'Alumnos ($count)';
  }

  @override
  String get studentsEmpty =>
      'Aún no tienes alumnos. Envía una solicitud a tus amigos desde la lista de abajo.';

  @override
  String get addStudentFromFriends => 'Agregar desde amigos';

  @override
  String get addStudentEmpty =>
      'No hay amigos disponibles. Primero deben ser amigos aceptados.';

  @override
  String get addStudentAction => 'Agregar alumno';

  @override
  String get sendStudentRequestAction => 'Enviar solicitud';

  @override
  String get studentAdded => 'Alumno agregado';

  @override
  String get studentRequestSent =>
      'Solicitud enviada. El alumno debe aceptarla.';

  @override
  String get studentRequestCanceled => 'Solicitud cancelada';

  @override
  String get studentRequestsSentSection => 'Solicitudes enviadas';

  @override
  String get studentRequestPendingLabel => 'Pendiente de aprobación';

  @override
  String get trainerRequestAccepted =>
      'Solicitud aceptada. Ahora tienes un entrenador.';

  @override
  String get trainerRequestDeclined => 'Solicitud rechazada';

  @override
  String addStudentFailed(String message) {
    return 'No se pudo agregar: $message';
  }

  @override
  String get removeStudentTitle => 'Quitar alumno';

  @override
  String removeStudentMessage(String name) {
    return '¿Quitar a $name de tus alumnos?';
  }

  @override
  String get removeStudentAction => 'Eliminar alumno';

  @override
  String get studentDetailTitle => 'Alumno';

  @override
  String get studentNotFound => 'Alumno no encontrado';

  @override
  String get studentRecoveryTitle => 'Recuperación muscular';

  @override
  String get studentNutritionTitle => 'Nutrición de hoy';

  @override
  String studentNutritionTitleDate(String date) {
    return 'Nutrición del $date';
  }

  @override
  String get studentWorkoutsTitle => 'Entrenos recientes';

  @override
  String get studentWorkoutsEmpty =>
      'Este alumno aún no ha registrado entrenos completados.';

  @override
  String get studentRoutinesTitle => 'Rutinas del alumno';

  @override
  String get studentRoutinesEmpty => 'Este alumno aún no tiene rutinas.';

  @override
  String get studentRoutineNew => 'Nueva rutina para alumno';

  @override
  String get studentRoutineSendMine => 'Enviar una de mis rutinas';

  @override
  String get studentRoutineSendTitle => 'Enviar rutina al alumno';

  @override
  String get studentRoutineSendHint =>
      'Se copia a las rutinas del alumno. La tuya no cambia.';

  @override
  String get studentRoutineSendEmpty =>
      'Aún no tienes rutinas guardadas para enviar.';

  @override
  String get studentRoutineSent => 'Rutina enviada al alumno';

  @override
  String get studentRoutineEdit => 'Editar rutina del alumno';

  @override
  String get deleteRoutineTitle => 'Eliminar rutina';

  @override
  String deleteRoutineMessage(String name) {
    return '¿Eliminar la rutina \"$name\"?';
  }

  @override
  String get goal => 'Objetivo';

  @override
  String get experienceLevel => 'Nivel de experiencia';

  @override
  String get activityLevel => 'Actividad fuera del gym';

  @override
  String get activityLevelTitle => 'Actividad diaria aparte del gym';

  @override
  String get activityLevelHint =>
      'No cuentes entrenamientos ni actividades que registras por separado. Si indicas pasos en Presupuesto calórico, sustituyen a este nivel.';

  @override
  String get nutritionYouthActivity => 'Actividad diaria total';

  @override
  String get nutritionYouthActivityHint =>
      'Incluye tu rutina diaria, juegos, deporte y entrenamientos. Elige el nivel que mejor representa una semana habitual.';

  @override
  String get nutritionYouthNote =>
      'De 13 a 17 años estimamos la energía para crecer y para toda la actividad del día. Es una referencia, no un límite. Para personalizar tu alimentación, consulta a un profesional de nutrición pediátrica.';

  @override
  String get activitySedentary => 'Sedentario';

  @override
  String get activityModerate => 'Moderado';

  @override
  String get activityHigh => 'Alto';

  @override
  String get activitySedentaryDescription => 'Menos de 4 mil pasos diarios';

  @override
  String get activityModerateDescription =>
      'Entre 4 mil y 10 mil pasos diarios';

  @override
  String get activityHighDescription => 'Más de 10 mil pasos diarios';

  @override
  String get activityLevelFootnote =>
      'Estas son aproximaciones de actividad física para ayudar a orientar al usuario.';

  @override
  String get restTimerAlert => 'Aviso de descanso';

  @override
  String get restTimerActiveTitle => 'Descanso Activo';

  @override
  String get restTimerAlertTitle => 'Fin del descanso';

  @override
  String get restTimerAlertSound => 'Sonido';

  @override
  String get restTimerAlertVibration => 'Vibración';

  @override
  String get restTimerAlertBoth => 'Sonido y vibración';

  @override
  String get aiSection => 'Inteligencia artificial';

  @override
  String get apiKeys => 'API Keys (OpenAI / Gemini)';

  @override
  String apiKeysConfigured(String provider) {
    return 'Configurado ($provider)';
  }

  @override
  String get apiKeysNotConfigured => 'No configurado';

  @override
  String get advancedSettings => 'Ajustes avanzados';

  @override
  String get advancedSettingsHint => 'Opciones para usuarios con experiencia';

  @override
  String get bringYourOwnAi => 'Conectar tu cuenta de IA';

  @override
  String get bringYourOwnAiSubtitle =>
      'Usa tu propia cuenta de OpenAI, Gemini o Claude';

  @override
  String get apiKeysNotAvailableOnPaidPlan =>
      'Tu plan ya incluye IA — no necesitas una API key propia';

  @override
  String get featureGymratPlansOnly => 'Solo para usuarios Gymrat y Gymrat Pro';

  @override
  String get featureGymratProOnly => 'Solo para usuarios Gymrat Pro';

  @override
  String get subscriptionTierGymrat => 'Gymrat';

  @override
  String get subscriptionTierGymratPro => 'Gymrat Pro';

  @override
  String get hyroxMode => 'Modo Hyrox';

  @override
  String get hyroxModeSubtitle =>
      'Añade 3 rutinas progresivas (Prep → Build → Race). No cuentan en tu límite de rutinas.';

  @override
  String get hyroxModeEnabled =>
      'Modo Hyrox activado · 3 rutinas listas en Rutinas';

  @override
  String get hyroxModeDisabled =>
      'Modo Hyrox desactivado · rutinas Hyrox eliminadas';

  @override
  String get hyroxRoutinePrepName => 'Hyrox 1 · Preparación';

  @override
  String get hyroxRoutineBuildName => 'Hyrox 2 · Progresión';

  @override
  String get hyroxRoutineRaceName => 'Hyrox 3 · Día de carrera';

  @override
  String get hyroxRoutinePrepSubtitle =>
      'Fundamentos Hyrox (~50% distancias oficiales). Enfócate en técnica y ritmo.';

  @override
  String get hyroxRoutineBuildSubtitle =>
      'Volumen intermedio (~75%). Acerca cargas y splits al ritmo de carrera.';

  @override
  String get hyroxRoutineRaceSubtitle =>
      'Simulación Race Day a estándares oficiales (100%). Cronometra cada fase.';

  @override
  String get runnerMode => 'Modo runner';

  @override
  String get runnerModeSubtitle =>
      'Añade Salir a correr (GPS), Salir a caminar (GPS) y Correr en cinta. No cuentan en tu límite de rutinas.';

  @override
  String get runnerModeEnabled =>
      'Modo runner activado · 3 rutinas listas en Rutinas';

  @override
  String get runnerModeDisabled =>
      'Modo runner desactivado · rutinas runner eliminadas';

  @override
  String get runnerSystemBadge => 'Runner';

  @override
  String get runnerSystemLocked =>
      'Rutina del sistema runner · no se puede editar ni eliminar';

  @override
  String get runnerStart => 'Iniciar';

  @override
  String get runnerStartOutdoor => 'Salir a correr';

  @override
  String get runnerStartOutdoorWalk => 'Salir a caminar';

  @override
  String get runnerStartTreadmill => 'Correr en cinta';

  @override
  String get runnerRoutineOutdoorSubtitle =>
      'Carrera outdoor con GPS, ritmo, splits y desnivel.';

  @override
  String get runnerRoutineOutdoorWalkSubtitle =>
      'Caminata outdoor con GPS, ritmo, splits y desnivel.';

  @override
  String get runnerRoutineTreadmillSubtitle =>
      'Carrera en cinta con inclinación, distancia y ritmo.';

  @override
  String get runnerSurfaceTitle => '¿Dónde vas a correr?';

  @override
  String get runnerSurfaceHint =>
      'Esto ayuda a contextualizar tu sesión en el historial.';

  @override
  String get runnerWalkSurfaceTitle => '¿Dónde vas a caminar?';

  @override
  String get runnerWalkSurfaceHint =>
      'Esto ayuda a contextualizar tu sesión en el historial.';

  @override
  String get runnerSurfaceAsphalt => 'Asfalto / calle';

  @override
  String get runnerSurfaceAsphaltDesc =>
      'Carretera, aceras urbanas o paseos pavimentados.';

  @override
  String get runnerSurfaceTrack => 'Pista';

  @override
  String get runnerSurfaceTrackDesc =>
      'Pista de atletismo o superficie sintética uniforme.';

  @override
  String get runnerSurfaceTrail => 'Trail / sendero';

  @override
  String get runnerSurfaceTrailDesc => 'Tierra, montaña o terreno irregular.';

  @override
  String get runnerAcquiringGps => 'Obteniendo señal GPS…';

  @override
  String get runnerGpsDenied =>
      'Activa la ubicación y concede permisos para registrar tu carrera.';

  @override
  String get runnerBackgroundLocationTitle => 'Ubicación en segundo plano';

  @override
  String get runnerBackgroundLocationBody =>
      'FORGEN recoge datos de ubicación para registrar la distancia, el ritmo y la ruta de tu carrera o caminata al aire libre, incluso cuando la app está cerrada o no se está usando.';

  @override
  String get runnerBackgroundLocationAccept => 'Aceptar';

  @override
  String get runnerBackgroundLocationDecline => 'No permitir';

  @override
  String get runnerNoDistance =>
      'No se registró distancia. Espera unos segundos con GPS activo o muévete un poco más.';

  @override
  String get runnerTime => 'Tiempo';

  @override
  String get runnerDistance => 'Distancia';

  @override
  String get runnerPace => 'Ritmo';

  @override
  String get runnerPause => 'Pausar';

  @override
  String get runnerResume => 'Reanudar';

  @override
  String get runnerFinish => 'Finalizar';

  @override
  String get runnerSplitsTitle => 'Splits por km';

  @override
  String runnerSplitKm(int km) {
    return 'Km $km';
  }

  @override
  String get runnerInclineLabel => 'Inclinación de la cinta';

  @override
  String get runnerInclineHelper => '0% si está plana';

  @override
  String get runnerInclineRequired => 'Indica la inclinación (puede ser 0%)';

  @override
  String get runnerTreadmillHint =>
      'Pulsa iniciar cuando estés en la cinta. Al terminar, indica inclinación y distancia.';

  @override
  String get runnerSummaryTitle => 'Resumen de carrera';

  @override
  String get runnerWalkSummaryTitle => 'Resumen de caminata';

  @override
  String get runnerRouteTitle => 'Ruta';

  @override
  String get runnerAvgPace => 'Ritmo medio';

  @override
  String get runnerElevationLabel => 'Desnivel';

  @override
  String get runnerElevationGain => 'Total ganado';

  @override
  String get runnerElevationLoss => 'Total perdido';

  @override
  String get runnerElevationNet => 'Neto';

  @override
  String get runnerAutoStartHint =>
      '¡A correr! El cronómetro y las métricas iniciarán solas al detectar movimiento.';

  @override
  String get runnerWalkAutoStartHint =>
      '¡A caminar! El cronómetro y las métricas iniciarán solas al detectar movimiento.';

  @override
  String get hyroxSystemBadge => 'Hyrox';

  @override
  String get hyroxSystemLocked =>
      'Rutina sistema Hyrox. Desactiva el modo Hyrox en Perfil para quitarla.';

  @override
  String hyroxPhaseTimer(int phase, int total) {
    return 'Fase $phase/$total';
  }

  @override
  String get hyroxPhaseSplit => 'Split de fase';

  @override
  String hyroxTargetDistance(int meters) {
    return 'Objetivo: $meters m';
  }

  @override
  String get hyroxStationDone => 'Hecho';

  @override
  String get hyroxStartRace => 'Iniciar';

  @override
  String get hyroxReadyToStart =>
      'Pulsa Iniciar cuando estés listo. El cronómetro global arranca al darle.';

  @override
  String get hyroxStationCompleted => 'Completado';

  @override
  String get hyroxStationFixedHint => 'Peso y distancia fijos (estándar Hyrox)';

  @override
  String get hyroxSplitsSummaryTitle => 'Tiempos por estación';

  @override
  String get hyroxValidationRejected =>
      'Este Hyrox no cuenta para clasificación: detectamos tiempos o datos fuera de lo humanamente posible.';

  @override
  String get hyroxValidationSuspicious =>
      'Este Hyrox quedó marcado para revisión por métricas inusuales.';

  @override
  String get workoutValidationRejected =>
      'Este entreno no cuenta para leaderboards: detectamos métricas fuera de lo humanamente posible.';

  @override
  String get workoutValidationSuspicious =>
      'Este entreno quedó marcado para revisión y no sumará en leaderboards por métricas inusuales.';

  @override
  String get leaderboardMetricHyrox => 'Hyrox Race';

  @override
  String get aiCoachSubtitle => 'Recomendaciones personalizadas';

  @override
  String get proactiveAi => 'IA proactiva';

  @override
  String get proactiveAiDescription =>
      'Sugiere pesos, reps y tips durante el entreno sin que se lo pidas';

  @override
  String get proactiveAiSubtitleOff => 'La IA solo responde cuando le escribes';

  @override
  String get proactiveAiSubtitleOn => 'Activada';

  @override
  String get proactiveAiEnableTitle => '¿Activar IA proactiva?';

  @override
  String get proactiveAiEnableMessage =>
      'FORGEN podrá enviarte sugerencias al iniciar el entreno sin que las pidas.';

  @override
  String get proactiveAiEnableConfirm => 'Activar';

  @override
  String get voiceAssistant => 'Asistente de voz';

  @override
  String get voiceAssistantDescription =>
      'Botón flotante: tócalo y dile a Forgen qué hacer';

  @override
  String get voiceAssistantIntroTitle =>
      'Qué puede hacer Forgen por voz (BETA)';

  @override
  String get voiceAssistantIntroBody =>
      'Toca el botón flotante del micrófono. Forgen dice «Dime» y te escucha hasta que hagas una pausa, o hasta que vuelvas a tocar el botón. Arrástralo para cambiarlo de lugar.\n\n• Crear una rutina: «crea una rutina de hombros y brazos».\n• En un entrenamiento, agregar un ejercicio: «agrega curl de bíceps con mancuernas».\n• Con el ejercicio abierto, registrar una serie: «registra 60 libras y 12 reps».\n• Series de calentamiento, dropsets o al fallo: «agrega dropsets, hice 8 reps con 150, 6 con 100 y 7 con 80».\n• En una serie normal, el RIR: «anota 80 kilos por 8 con rir 2».\n• Anotar comida: «comí 200 gramos de pollo». Si no dices desayuno, almuerzo o cena, Forgen elige según la hora.\n• Agregar o quitar series: «agrega una serie» o «quita la última serie».\n• Cambiar el descanso: «descanso de 90 segundos».\n• Preguntar cómo vas de comida o cuál es tu récord.\n\nEl micrófono solo se abre cuando tocas el botón.';

  @override
  String get voiceAssistantIntroClose => 'Entendido';

  @override
  String get aiCalculatingWorkoutSuggestions => 'Calculando sugerencias de IA…';

  @override
  String get aiWorkoutSuggestionsApplied =>
      'Series sugeridas por IA según tu historial y objetivo';

  @override
  String get fitnessGoalTitle => 'Objetivo fitness';

  @override
  String get fitnessGoalHint =>
      'Tu objetivo ajusta cómo la IA programa tus entrenos y tu objetivo calórico diario.';

  @override
  String get fitnessGoalTrainingLabel => 'Entreno';

  @override
  String get fitnessGoalDietLabel => 'Dieta';

  @override
  String get goalHypertrophyTraining =>
      '3-5 series de trabajo, 8-12 reps, progresión de peso y volumen. Compuestos + aislamiento.';

  @override
  String get goalHypertrophyDiet =>
      'Ligero superávit calórico (+8%), ~2 g de proteína por kg de peso.';

  @override
  String get goalStrengthTraining =>
      '3-6 series, 3-6 reps con cargas altas. Aproximaciones en levantamientos compuestos.';

  @override
  String get goalStrengthDiet =>
      'Elige mantenimiento (0 %) o superávit en Presupuesto calórico. Valor inicial: +8 %.';

  @override
  String get goalRecompositionTraining =>
      'Combina fuerza progresiva y trabajo de hipertrofia con suficiente recuperación.';

  @override
  String get goalRecompositionDiet =>
      'Mantenimiento como punto de partida y proteína ajustada a tu peso y entrenamiento.';

  @override
  String get goalFatLossTraining =>
      '2-4 series, 12-20 reps, descansos cortos. Prioriza volumen y densidad de entreno.';

  @override
  String get goalFatLossDiet =>
      'Déficit inicial del 15 %. La proteína se adapta a tu peso, composición y entrenamiento.';

  @override
  String get goalEnduranceTraining =>
      '2-3 series, 15+ reps o cardio por tiempo/distancia. Menos carga, más repeticiones.';

  @override
  String get goalEnduranceDiet =>
      'Mantenimiento con más carbohidratos según la carga de entrenamiento.';

  @override
  String get goalMaintenanceTraining =>
      'Respeta tu historial reciente, sin forzar progresión agresiva.';

  @override
  String get goalMaintenanceDiet =>
      'Calorías de mantenimiento (TDEE), macros equilibrados (~1,6 g proteína/kg).';

  @override
  String get fitnessGoalFootnote =>
      'La IA proactiva y tu presupuesto calórico usan este objetivo. Puedes cambiarlo cuando quieras.';

  @override
  String get experienceTitle => 'Nivel de experiencia';

  @override
  String get genderMale => 'Masculino';

  @override
  String get genderFemale => 'Femenino';

  @override
  String get genderNonBinary => 'No binario';

  @override
  String get genderPreferNotSay => 'Prefiero no decir';

  @override
  String get genderTitle => 'Género';

  @override
  String get ageTitle => 'Edad';

  @override
  String get heightTitle => 'Altura';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get feet => 'Pies';

  @override
  String get inches => 'Pulgadas';

  @override
  String get goalHypertrophy => 'Hipertrofia';

  @override
  String get goalStrength => 'Fuerza';

  @override
  String get goalFatLoss => 'Pérdida de grasa';

  @override
  String get goalRecomposition => 'Recomposición corporal';

  @override
  String get goalEndurance => 'Resistencia';

  @override
  String get goalMaintenance => 'Mantenimiento';

  @override
  String get expBeginner => 'principiante';

  @override
  String get expIntermediate => 'intermedio';

  @override
  String get expAdvanced => 'avanzado';

  @override
  String get progressTitle => 'Progreso';

  @override
  String get progressMyTrainerLabel => 'Tu entrenador personal';

  @override
  String get bluegymShortsSubtitle => 'Un short al azar';

  @override
  String get bluegymShortsAnother => 'Otro short';

  @override
  String get bluegymShortsLoadFailed =>
      'No se pudieron cargar los shorts de BlueGym.';

  @override
  String get bluegymShortsRetry => 'Reintentar';

  @override
  String progressTotalXp(String total) {
    return '$total XP totales';
  }

  @override
  String progressXpToNext(int remaining, int level) {
    return 'Faltan $remaining XP para nivel $level';
  }

  @override
  String get progressStatsNewPrs => 'PRs nuevos';

  @override
  String get progressStatsMonthlyWorkouts => 'Entrenos del mes';

  @override
  String get progressStatsMonthlyVolume => 'Volumen del mes';

  @override
  String get progressStatsMonthlyPrs => 'PRs del mes';

  @override
  String progressStreakWeeks(int count) {
    return '$count sem';
  }

  @override
  String get progressRecentPrs => 'PRs recientes';

  @override
  String get progressAllRecords => 'Todos los récords';

  @override
  String get progressNewPrBadge => 'Nuevo';

  @override
  String get progressVolumeTrend => 'Tendencia de volumen';

  @override
  String get progressTrainingCalendarTitle => 'Constancia';

  @override
  String get progressTrainingRest => 'Descanso';

  @override
  String get progressTrainingSession => 'Entrenamiento';

  @override
  String progressTrainingDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get progressTrainingEmpty =>
      'Completa un entreno y ese día queda marcado.';

  @override
  String progressVsLastMonth(String delta) {
    return '$delta vs el mes pasado';
  }

  @override
  String get progressSameAsLastMonth => 'Igual que el mes pasado';

  @override
  String get progressExerciseCurveTitle => 'Progreso de un ejercicio';

  @override
  String get progressExercisePickerTitle => 'Elegir ejercicio';

  @override
  String get progressExerciseCurveEmpty =>
      'Cuando completes un ejercicio, aquí verás cómo cambia su peso.';

  @override
  String get progressExerciseCurveNeedAnother =>
      'Completa otra sesión de este ejercicio para ver la curva.';

  @override
  String progressExerciseCurveLatest(String detail) {
    return 'Última sesión: $detail';
  }

  @override
  String get progressBodyTitle => 'Cuerpo';

  @override
  String progressMilestoneNext(String target) {
    return 'Siguiente: $target';
  }

  @override
  String playerLevelTitle(int level) {
    return 'Nivel $level';
  }

  @override
  String playerXpProgress(int current, int total) {
    return '$current / $total XP';
  }

  @override
  String get playerLevelMax => 'Nivel máximo alcanzado';

  @override
  String get playerLevelTierMythic => 'Mítico';

  @override
  String get playerLevelTierImmortal => 'Inmortal';

  @override
  String xpEarned(int xp) {
    return '+$xp XP';
  }

  @override
  String foodGoalXpEarned(int xp) {
    return '+$xp XP por llegar al 90% de tu meta';
  }

  @override
  String get levelUp => '¡Subiste de nivel!';

  @override
  String get rankUp => '¡Nuevo rango!';

  @override
  String shareRankUp(String rank, int level) {
    return '⭐ ¡Ascendiste a $rank! (Nivel $level)';
  }

  @override
  String streakXpBonus(String multiplier) {
    return 'Bonus racha ×$multiplier';
  }

  @override
  String get workouts30d => 'Entrenos (30 d)';

  @override
  String get volume30d => 'Volumen (30 d)';

  @override
  String get progressLast7Days => 'Últimos 7 días';

  @override
  String get progressAllTime => 'Histórico';

  @override
  String get progressWorkoutsLabel => 'Entrenos';

  @override
  String get progressVolumeLabel => 'Volumen';

  @override
  String get progressCaloriesLabel => 'Calorías';

  @override
  String get volumePerWorkout => 'Volumen por día';

  @override
  String get last10Days => 'Últimos 10 días';

  @override
  String get completeWorkoutsForVolume =>
      'Completa entrenamientos para ver tu volumen';

  @override
  String get milestonesTitle => 'Medallas';

  @override
  String get milestonesSubtitle =>
      'Desbloquea medallas al alcanzar metas acumuladas';

  @override
  String get milestoneCategoryReps => 'Reps';

  @override
  String get milestoneCategoryVolume => 'Volumen';

  @override
  String get milestoneCategoryDistance => 'Distancia';

  @override
  String get milestoneCategoryCalories => 'Calorías';

  @override
  String get milestoneCategoryWorkouts => 'Entrenos';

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
    return 'Siguiente meta: $target';
  }

  @override
  String milestoneDetailRemaining(String remaining, String target) {
    return 'Faltan $remaining para $target';
  }

  @override
  String get milestoneAllUnlocked => '¡Todas las medallas desbloqueadas!';

  @override
  String get milestoneTierBronze => 'Bronce';

  @override
  String get milestoneTierSilver => 'Plata';

  @override
  String get milestoneTierGold => 'Oro';

  @override
  String get milestoneTierPlatinum => 'Platino';

  @override
  String get milestoneTierDiamond => 'Diamante';

  @override
  String get milestoneTierMaster => 'Maestro';

  @override
  String get milestoneTierGrandmaster => 'Gran maestro';

  @override
  String get milestoneTierLegend => 'Leyenda';

  @override
  String get personalRecords => 'Records personales';

  @override
  String get all => 'Todos';

  @override
  String get noRecordsYet => 'Completa entrenamientos para registrar PRs';

  @override
  String noRecordsForMuscle(String muscle) {
    return 'Sin records para $muscle';
  }

  @override
  String get oneRm => '1RM';

  @override
  String get exercisesTitle => 'Ejercicios';

  @override
  String get searchExercises => 'Buscar ejercicios…';

  @override
  String get smartExerciseSearchLabel => 'Búsqueda inteligente';

  @override
  String get smartExerciseSearchHint =>
      'Ejemplo: la parte de enfrente del hombro, con pesas';

  @override
  String get smartExerciseSearching => 'Buscando ejercicios…';

  @override
  String get smartExerciseRecommendations => 'Recomendaciones';

  @override
  String get smartExerciseSearchEmpty =>
      'No encontré ejercicios para esa descripción.';

  @override
  String exerciseCount(int count) {
    return '$count ejercicios';
  }

  @override
  String get allCategories => 'Todas';

  @override
  String get exerciseNotFound => 'Ejercicio no encontrado';

  @override
  String get exerciseDetailTitle => 'Ejercicio';

  @override
  String get instructions => 'Instrucciones';

  @override
  String get watchDemoVideo => 'Ver video demostrativo';

  @override
  String get fitforgeCatalog => 'Ejercicio del catálogo FORGEN';

  @override
  String get customExerciseTag => 'Personalizado';

  @override
  String get customExerciseAttribution =>
      'Ejercicio creado por ti en este dispositivo';

  @override
  String get createCustomExercise => 'Crear ejercicio personalizado';

  @override
  String get myCustomExercises => 'Mis ejercicios';

  @override
  String get customExerciseName => 'Nombre del ejercicio';

  @override
  String get customExerciseMuscles => 'Músculos trabajados';

  @override
  String get customExercisePhoto => 'Foto de la máquina (opcional)';

  @override
  String get takePhoto => 'Tomar foto';

  @override
  String get chooseFromGallery => 'Galería';

  @override
  String get customExerciseSaved => 'Ejercicio personalizado guardado';

  @override
  String get customExerciseDeleted => 'Ejercicio personalizado eliminado';

  @override
  String get deleteCustomExercise => 'Eliminar ejercicio';

  @override
  String get deleteCustomExerciseConfirm =>
      '¿Eliminar este ejercicio personalizado? Las rutinas guardadas conservarán el nombre.';

  @override
  String get customExerciseNameRequired =>
      'Escribe un nombre para el ejercicio';

  @override
  String get customExerciseMusclesRequired => 'Selecciona al menos un músculo';

  @override
  String get customExerciseLimitReached =>
      'Límite de ejercicios personalizados alcanzado (100)';

  @override
  String get customExercisePerArmWeight => 'Peso por brazo';

  @override
  String get customExercisePerArmWeightHint =>
      'Registra el peso de cada mancuerna o lado. El volumen suma ambos brazos (×2).';

  @override
  String weightPerArm(String unit) {
    return '$unit (por brazo)';
  }

  @override
  String get wgerAttribution => 'Imágenes y videos de wger.de (CC-BY-SA)';

  @override
  String get gymVisualAttribution =>
      'Ilustraciones © Gym visual — gymvisual.com';

  @override
  String get cloudCatalogSearching => 'Buscando en catálogo extendido…';

  @override
  String get cloudCatalogSearchHint =>
      'Escribe 2+ letras o elige un grupo muscular para ver más de 1100 ejercicios del catálogo extendido.';

  @override
  String get cloudCatalogLoadMore => 'Cargar más';

  @override
  String get cloudCatalogSearchError =>
      'No se pudo cargar el catálogo extendido. Revisa tu conexión.';

  @override
  String get loadingImage => 'Cargando imagen…';

  @override
  String get metricWeight => 'Peso';

  @override
  String get metricBmi => 'Índice de masa corporal';

  @override
  String get metricBodyFat => 'Grasa corporal';

  @override
  String get metricSkeletalMuscle => 'Músculo esquelético';

  @override
  String get metricFatFreeMass => 'Peso corporal sin grasa';

  @override
  String get metricSubcutaneousFat => 'Grasa subcutánea';

  @override
  String get metricVisceralFat => 'Grasa visceral';

  @override
  String get metricBodyWater => 'Agua corporal';

  @override
  String get metricMuscleMass => 'Masa muscular';

  @override
  String get metricBoneMass => 'Masa ósea';

  @override
  String get metricProtein => 'Proteína';

  @override
  String get metricBmr => 'Tasa metabólica basal';

  @override
  String get metricCalculatedAutomatically => 'Calculado automáticamente';

  @override
  String get bodyMetricColorLegendTitle => 'Leyenda de colores';

  @override
  String get bodyMetricColorLegendNote =>
      'Aplica a peso, IMC, grasa corporal y grasa subcutánea.';

  @override
  String get bodyMetricHealthVeryLow => 'Muy bajo';

  @override
  String get bodyMetricHealthLow => 'Bajo';

  @override
  String get bodyMetricHealthAppropriate => 'Adecuado';

  @override
  String get bodyMetricHealthIdeal => 'Ideal';

  @override
  String get bodyMetricHealthHigh => 'Alto';

  @override
  String get bodyMetricHealthVeryBad => 'Muy alto';

  @override
  String get metricMetabolicAge => 'Edad metabólica';

  @override
  String get muscleChest => 'Pecho';

  @override
  String get muscleBack => 'Espalda';

  @override
  String get muscleShoulders => 'Hombros';

  @override
  String get muscleBiceps => 'Bíceps';

  @override
  String get muscleTriceps => 'Tríceps';

  @override
  String get muscleLegs => 'Piernas';

  @override
  String get muscleGlutes => 'Glúteos';

  @override
  String get muscleAbs => 'Abdominales';

  @override
  String get muscleForearms => 'Antebrazos';

  @override
  String get muscleCardio => 'Cardio';

  @override
  String get muscleCalves => 'Pantorrillas';

  @override
  String get workoutTitle => 'Entreno';

  @override
  String get routinesTitle => 'Rutinas';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get socialTitle => 'Social';

  @override
  String get socialHeroTitle => 'Tu círculo';

  @override
  String get socialHeroSubtitle => 'Entrenad juntos, subid de nivel';

  @override
  String socialHeroFriends(int count) {
    return '$count amigos';
  }

  @override
  String socialHeroPending(int count) {
    return '$count pendientes';
  }

  @override
  String socialHeroRank(int rank) {
    return '#$rank entre amigos';
  }

  @override
  String socialHeroRankGlobal(int rank) {
    return '#$rank global';
  }

  @override
  String get socialHeroNoRank => 'Compite con tus amigos';

  @override
  String get socialTabFriends => 'Amigos';

  @override
  String get socialTabFeed => 'Feed';

  @override
  String get socialTabLeaderboards => 'Clasificaciones';

  @override
  String get feedEmptyTitle => 'Tu feed está vacío';

  @override
  String get feedEmptySubtitle =>
      'Cuando tú o tus amigos entrenen, suban de nivel, desbloqueen medallas o publiquen novedades, lo verás aquí. Las publicaciones duran una semana.';

  @override
  String get feedExpiryHint =>
      'Solo se muestran publicaciones de la última semana.';

  @override
  String get feedLongPressToReact =>
      'Mantén pulsado una publicación para reaccionar.';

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
    return '$name compartió una publicación';
  }

  @override
  String get feedUserPostMediaSelf => 'Compartiste una publicación';

  @override
  String get feedComposeTitle => 'Nueva publicación';

  @override
  String get feedComposePublish => 'Publicar';

  @override
  String get feedComposePublished => 'Publicado en tu feed';

  @override
  String feedComposeFailed(String error) {
    return 'No se pudo publicar: $error';
  }

  @override
  String get feedComposeEmpty => 'Añade texto, una foto o un PR reciente';

  @override
  String get feedComposeTextTooLong =>
      'El texto debe tener 500 caracteres o menos';

  @override
  String get feedComposeImageTooLarge =>
      'La imagen sigue siendo demasiado grande tras comprimirla';

  @override
  String get feedComposeAddPhoto => 'Elegir foto';

  @override
  String get feedComposeTakePhoto => 'Tomar foto';

  @override
  String get feedComposeAttachPr => 'Adjuntar PR reciente';

  @override
  String get feedComposeNoPrs => 'Aún no tienes récords personales registrados';

  @override
  String get feedComposeNoRecentPrs => 'No hay PRs de los últimos 30 días';

  @override
  String get feedComposeCompressionHint =>
      'Las fotos se comprimen antes de subirlas para ahorrar almacenamiento.';

  @override
  String get feedPostDetailTitle => 'Publicación';

  @override
  String get feedPostNotFound => 'Esta publicación ya no está disponible.';

  @override
  String feedCommentsTitle(int count) {
    return 'Comentarios ($count)';
  }

  @override
  String get feedCommentsEmpty => 'Sin comentarios aún. ¡Sé el primero!';

  @override
  String get feedCommentHint => 'Escribe un comentario…';

  @override
  String feedCommentFailed(String error) {
    return 'No se pudo comentar: $error';
  }

  @override
  String feedCommentCount(int count) {
    return '$count comentarios';
  }

  @override
  String get feedCommentsUnavailable =>
      'Los comentarios no están disponibles en publicaciones antiguas.';

  @override
  String get feedTapToComment => 'Toca una publicación para ver comentarios.';

  @override
  String get feedLongPressCommentToReact =>
      'Mantén pulsado un comentario para reaccionar.';

  @override
  String get feedDeletePostTitle => 'Eliminar publicación';

  @override
  String get feedDeletePostBody =>
      'Esta publicación se quitará del feed de todos.';

  @override
  String get feedPostDeleted => 'Publicación eliminada';

  @override
  String get feedDeleteCommentTitle => 'Eliminar comentario';

  @override
  String get feedDeleteCommentBody =>
      '¿Quitar este comentario permanentemente?';

  @override
  String get feedCommentDeleted => 'Comentario eliminado';

  @override
  String feedMilestoneUnlock(String name, String category, String tier) {
    return '$name desbloqueó medalla $category — $tier';
  }

  @override
  String feedLevelUp(String name, int level) {
    return '$name subió al nivel $level';
  }

  @override
  String feedPrUnlock(String name, String exercise, String value) {
    return '$name batió un récord en $exercise: $value';
  }

  @override
  String feedPrUnlockSelf(String exercise, String value) {
    return 'Batiste un récord en $exercise: $value';
  }

  @override
  String feedMilestoneUnlockSelf(String category, String tier) {
    return 'Desbloqueaste la medalla $category — $tier';
  }

  @override
  String feedLevelUpSelf(int level) {
    return 'Subiste al nivel $level';
  }

  @override
  String feedWorkoutCompletedSelf(String workout) {
    return 'Completaste \"$workout\"';
  }

  @override
  String get feedSharePrTitle => 'Compartir en el feed';

  @override
  String get feedSharePrSubtitle =>
      'Elige qué récords quieren ver tus amigos. Se publican al cerrar.';

  @override
  String feedPrShared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count récords compartidos en el feed de tus amigos',
      one: '1 récord compartido en el feed de tus amigos',
    );
    return '$_temp0';
  }

  @override
  String get feedPrShareFailed =>
      'No se pudo compartir en el feed. Inténtalo de nuevo.';

  @override
  String get leaderboardLoadMore => 'Ver más';

  @override
  String get leaderboardsTitle => 'Clasificaciones';

  @override
  String get leaderboardScopeFriends => 'Amigos';

  @override
  String get leaderboardScopeGlobal => 'Global';

  @override
  String get leaderboardMetricLevel => 'Nivel';

  @override
  String get leaderboardEmpty => 'Aún no hay datos en este ranking.';

  @override
  String get leaderboardYourPosition => 'Tu posición';

  @override
  String get leaderboardPeriodWeek => 'Semana';

  @override
  String get leaderboardPeriodMonth => 'Mes';

  @override
  String get leaderboardPeriodAll => 'Histórico';

  @override
  String leaderboardPeriodXp(int xp) {
    return '$xp XP';
  }

  @override
  String rankYou(String name) {
    return '$name (tú)';
  }

  @override
  String get loginTagline => 'Forja tu mejor versión';

  @override
  String get createAccount => 'Crear cuenta';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get name => 'Nombre';

  @override
  String get email => 'Email';

  @override
  String get password => 'Contraseña';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get resetPasswordTitle => 'Nueva contraseña';

  @override
  String get resetPasswordSubtitle =>
      'Elige una contraseña segura para tu cuenta de FORGEN.';

  @override
  String get newPassword => 'Nueva contraseña';

  @override
  String get resetPasswordAction => 'Actualizar contraseña';

  @override
  String get resetPasswordSuccess => 'Contraseña actualizada correctamente';

  @override
  String get resetPasswordFailed =>
      'No se pudo actualizar la contraseña. Pide un enlace nuevo e inténtalo otra vez.';

  @override
  String get resetPasswordTooShort =>
      'La contraseña debe tener al menos 6 caracteres';

  @override
  String get enter => 'Entrar';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get orContinueWith => 'o continúa con';

  @override
  String get googleSignInCancelled => 'Inicio de sesión con Google cancelado';

  @override
  String get googleSignInFailed =>
      'No se pudo iniciar sesión con Google. Inténtalo de nuevo.';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get appleSignInCancelled => 'Inicio de sesión con Apple cancelado';

  @override
  String get appleSignInFailed =>
      'No se pudo iniciar sesión con Apple. Inténtalo de nuevo.';

  @override
  String get forgotPassword => '¿Olvidaste tu contraseña?';

  @override
  String get completeSecurityVerification =>
      'Completa la verificación de seguridad';

  @override
  String get turnstileRetry => 'Reintentar';

  @override
  String get authError =>
      'Error de autenticación. Revisa tus datos e inténtalo de nuevo.';

  @override
  String get enterEmailFirst => 'Introduce tu email primero';

  @override
  String get passwordResetSent =>
      'Te enviamos un enlace para restablecer la contraseña';

  @override
  String get passwordResetFailed =>
      'No se pudo enviar el email de recuperación';

  @override
  String get haveAccountSignIn => '¿Ya tienes cuenta? Inicia sesión';

  @override
  String get noAccountSignUp => '¿No tienes cuenta? Regístrate';

  @override
  String get history => 'Historial';

  @override
  String get noWorkoutsYet => 'Sin entrenamientos aún. ¡Empieza hoy!';

  @override
  String get startToday => 'Sin entrenamientos aún. ¡Empieza hoy!';

  @override
  String get viewFullHistory => 'Ver historial completo';

  @override
  String get activeWorkout => 'Entrenamiento en curso';

  @override
  String get streakLabel => 'Racha';

  @override
  String get streakWeekly => 'Racha (≥4/sem)';

  @override
  String get streakWeeksSubtitle => 'semanas de racha (≥4/sem)';

  @override
  String get thisWeek => 'Esta semana';

  @override
  String weeklyWorkoutsSubtitle(int goal) {
    return 'de $goal entrenamientos esta semana';
  }

  @override
  String get trainHeroReadyTitle => '¿Listo para entrenar?';

  @override
  String get trainHeroGoalMetTitle => '¡Meta semanal cumplida!';

  @override
  String trainHeroStreakWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡Racha de $count semanas!',
      one: '¡Racha de 1 semana!',
    );
    return '$_temp0';
  }

  @override
  String trainWorkoutsRemaining(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Te faltan $remaining entrenos esta semana',
      one: 'Te falta 1 entreno esta semana',
    );
    return '$_temp0';
  }

  @override
  String trainWeeklyProgress(int current, int goal) {
    return '$current de $goal esta semana';
  }

  @override
  String get trainSuggestedTitle => 'Siguiente entreno sugerido';

  @override
  String get trainSuggestedLastRoutine => 'Retoma tu última rutina';

  @override
  String get trainSuggestedRecovery => 'Músculos listos para esta sesión';

  @override
  String get trainSuggestedDefault => 'Un buen punto de partida';

  @override
  String get trainStartSuggested => 'Empezar entreno';

  @override
  String get recoveryViewDetail => 'Ver detalle';

  @override
  String get recoveryTopFatigued => 'Más fatigados';

  @override
  String get recoveryDetailTitle => 'Recuperación muscular';

  @override
  String get trainRecentWorkouts => 'Recientes';

  @override
  String get trainSwipeRepeat => 'Repetir';

  @override
  String get trainVolumePr => 'Mejor volumen';

  @override
  String get startWorkout => 'Iniciar entrenamiento';

  @override
  String get startingWorkout => 'Iniciando entrenamiento…';

  @override
  String get logPastWorkout => 'Registrar después';

  @override
  String get logPastWorkoutSubtitle =>
      'Series y duración de un entreno ya hecho';

  @override
  String get logPastWorkoutTitle => 'Registrar entreno';

  @override
  String get logPastFreeWorkout => 'Entreno libre (pasado)';

  @override
  String get logPastDurationLabel => 'Duración (min)';

  @override
  String get logPastDateLabel => 'Fecha';

  @override
  String get logPastSave => 'Guardar entreno';

  @override
  String get logPastNeedCompletedSets =>
      'Marca al menos una serie como completada';

  @override
  String logPastDurationInvalid(int min, int max) {
    return 'La duración debe estar entre $min y $max min';
  }

  @override
  String get logPastActiveWorkoutExists =>
      'Finaliza el entreno en curso antes de registrar uno pasado';

  @override
  String logPastSaveFailed(String message) {
    return 'No se pudo guardar: $message';
  }

  @override
  String get logPastSaving => 'Guardando entreno…';

  @override
  String get logPastAddSet => 'Añadir serie';

  @override
  String get logPastMarkAllDone => 'Marcar toda la rutina como hecha';

  @override
  String get logPastNoGymRoutines => 'No hay rutinas de gym para registrar';

  @override
  String startWorkoutError(String message) {
    return 'Error al iniciar entrenamiento: $message';
  }

  @override
  String get freeWorkout => 'Entrenamiento libre';

  @override
  String get loadingRoutines => 'Cargando rutinas...';

  @override
  String exercisesInRoutine(int count) {
    return '$count ejercicios';
  }

  @override
  String get noWorkoutsRegistered => 'Sin entrenamientos registrados';

  @override
  String get workoutSummaryNotFound => 'No se encontró ese entreno.';

  @override
  String get loadingWorkoutSummary => 'Cargando resumen del entreno…';

  @override
  String get shareImageFallback => 'No se pudo generar la imagen.';

  @override
  String shareStoryNewRecords(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count récords nuevos',
      one: '1 récord nuevo',
    );
    return '$_temp0';
  }

  @override
  String get shareStoryStations => 'Estaciones';

  @override
  String shareStoryExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ejercicios',
      one: '1 ejercicio',
    );
    return '$_temp0';
  }

  @override
  String get summaryTitle => 'Resumen';

  @override
  String get workoutFinishPhotoSkip => 'Omitir';

  @override
  String get workoutFinishPhotoCapture => 'Tomar foto';

  @override
  String get workoutFinishPhotoGallery => 'Elegir de la galería';

  @override
  String get workoutFinishPhotoSwitchCamera => 'Cambiar cámara';

  @override
  String get workoutFinishPhotoRetake => 'Repetir';

  @override
  String get workoutFinishPhotoUse => 'Usar foto';

  @override
  String get workoutFinishPhotoUnavailable =>
      'No se pudo abrir la cámara. Puedes elegir una foto de la galería u omitirla.';

  @override
  String get summaryWorkoutComplete => '¡Entreno completado!';

  @override
  String summaryVolumeUp(String percent) {
    return '+$percent% volumen vs última vez';
  }

  @override
  String get summaryMusclesTrained => 'Músculos trabajados';

  @override
  String get summaryPersonalRecords => 'Récords personales nuevos';

  @override
  String get summaryPersonalRecordBadge => 'PR';

  @override
  String get summaryExerciseImproved => 'Mejor que la última vez';

  @override
  String get summaryUpdateRoutineTitle => 'Actualizar rutina';

  @override
  String summaryUpdateRoutineSubtitle(String name) {
    return 'La rutina \"$name\" quedará como este entrenamiento: se cambian, se agregan o se quitan ejercicios. Pesos, series y reps de los que siguen se conservan.';
  }

  @override
  String get summaryUpdateRoutineCheckbox =>
      'Actualizar los ejercicios de mi rutina';

  @override
  String get summaryRoutineStructureUnchanged =>
      'La rutina ya coincide con este entrenamiento. Pesos, series y reps ya quedan para la próxima vez.';

  @override
  String get summaryCreateRoutineTitle => 'Guardar como rutina';

  @override
  String get summaryCreateRoutineSubtitle =>
      'Convierte este entreno libre en una rutina reutilizable.';

  @override
  String get summaryCreateRoutineCheckbox =>
      'Crear rutina de este entrenamiento';

  @override
  String summaryRoutineUpdated(String name) {
    return 'Rutina \"$name\" actualizada.';
  }

  @override
  String get summaryRoutineCreated =>
      'Rutina creada. Puedes ajustarla en el editor.';

  @override
  String summaryRoutineFromWorkoutName(String name) {
    return '$name (rutina)';
  }

  @override
  String get duplicate => 'Duplicar';

  @override
  String routineDuplicateName(String name) {
    return '$name (copia)';
  }

  @override
  String vsLastTime(String name) {
    return 'vs última vez ($name)';
  }

  @override
  String get exercisesCompleted => 'Ejercicios realizados';

  @override
  String setsReps(int sets, int reps) {
    return '$sets series · $reps reps';
  }

  @override
  String best(String value) {
    return 'mejor: $value';
  }

  @override
  String get today => 'Hoy';

  @override
  String get before => 'Antes';

  @override
  String recordLabel(String name) {
    return 'Récord: $name';
  }

  @override
  String durationMinutesExercises(int minutes, int count) {
    return '$minutes min · $count ejercicios';
  }

  @override
  String get caloriesBurned => 'Calorías';

  @override
  String caloriesKcal(int value) {
    return '$value kcal';
  }

  @override
  String get caloriesEstimateNote =>
      'Calorías activas estimadas. Se descuenta el gasto en reposo.';

  @override
  String get caloriesEstimateDefaultWeight =>
      'Estimación con peso de referencia (70 kg). Añade tu peso en el perfil para mayor precisión.';

  @override
  String get energyConfidenceLow => 'Confianza baja';

  @override
  String get energyConfidenceMedium => 'Confianza media';

  @override
  String get energyConfidenceHigh => 'Confianza alta';

  @override
  String get training => 'Entrenando';

  @override
  String get finish => 'Finalizar';

  @override
  String get cancelWorkout => 'Cancelar';

  @override
  String get cancelWorkoutTitle => '¿Cancelar entrenamiento?';

  @override
  String get cancelWorkoutMessage =>
      'Se eliminará este entrenamiento y no aparecerá en tu historial. No se puede deshacer.';

  @override
  String get cancelWorkoutConfirm => 'Cancelar entrenamiento';

  @override
  String get cancelWorkoutBack => 'Atrás';

  @override
  String get workoutCancelled => 'Entrenamiento cancelado';

  @override
  String cancelWorkoutFailed(String message) {
    return 'No se pudo cancelar el entrenamiento: $message';
  }

  @override
  String get leaveActiveWorkoutTitle => '¿Salir del entrenamiento?';

  @override
  String get leaveActiveWorkoutMessage =>
      'Tu progreso se guarda. Puedes volver a entrar desde Entrenar.';

  @override
  String get leaveActiveWorkoutConfirm => 'Salir';

  @override
  String get viewList => 'Ver lista';

  @override
  String get backToMenu => 'Menú';

  @override
  String get exerciseList => 'Lista de ejercicios';

  @override
  String get noActiveWorkout => 'No hay entrenamiento activo';

  @override
  String get addSet => 'Añadir serie';

  @override
  String get previous => 'Anterior';

  @override
  String get next => 'Siguiente';

  @override
  String get endTraining => 'Finalizar entreno';

  @override
  String get confirmEndTrainingMessage =>
      '¿Seguro quieres dar por finalizado este entreno?';

  @override
  String exerciseProgress(int current, int total) {
    return 'Ejercicio $current de $total';
  }

  @override
  String exerciseAdded(String name) {
    return '$name añadido';
  }

  @override
  String get addingExercise => 'Añadiendo ejercicio…';

  @override
  String get exerciseRemoved => 'Ejercicio eliminado';

  @override
  String exerciseDeleteFailed(String message) {
    return 'No se pudo eliminar: $message';
  }

  @override
  String changedTo(String name) {
    return 'Cambiado a $name';
  }

  @override
  String finishFailed(String message) {
    return 'No se pudo finalizar: $message';
  }

  @override
  String get workoutIdlePaused =>
      'Cronómetro en pausa: hace rato que no marcas series.';

  @override
  String get workoutIdleResume => 'Seguir';

  @override
  String workoutDurationTrimmed(int minutes) {
    return 'Ajustamos el tiempo a $minutes min porque el cronómetro siguió en marcha sin series.';
  }

  @override
  String get weightRequired =>
      'Indica el peso antes de marcar la serie como hecha';

  @override
  String get weightAdditionalSuffix => '(+ adicional)';

  @override
  String get weightPerArmSuffix => '(por brazo)';

  @override
  String get weightPerLegSuffix => '(por pierna)';

  @override
  String get loadModePerArm => 'Por brazo';

  @override
  String get loadModePerLeg => 'Por pierna';

  @override
  String get loadModeCombinedLeg => 'Ambas piernas';

  @override
  String get loadModeCombined => 'Conjunto';

  @override
  String get loadModeToggleHint =>
      'Alterna si trabajas ambos lados a la vez o por separado';

  @override
  String get sessionUnitToggleHint =>
      'Unidad de esta máquina (no cambia tu perfil)';

  @override
  String get sessionUnitKg => 'kg';

  @override
  String get sessionUnitLb => 'lb';

  @override
  String bodyweightLoadHint(String weight) {
    return 'Tu peso corporal ($weight) cuenta por defecto. El campo es carga adicional.';
  }

  @override
  String bodyweightPartialLoadHint(String weight, String percent) {
    return 'Cuenta el $percent% de tu peso corporal ($weight). El campo es carga adicional.';
  }

  @override
  String get bodyweightAddedLoadHint =>
      'Este ejercicio usa una porción de tu peso corporal. El campo es carga adicional opcional.';

  @override
  String get bodyweightLoadHintNoWeight =>
      'Este ejercicio usa tu peso corporal. El campo es carga adicional opcional.';

  @override
  String effectiveWeightLabel(String weight) {
    return 'Peso total: $weight';
  }

  @override
  String get reportExerciseProblem => 'Reportar problema con este ejercicio';

  @override
  String get exerciseReportTitle => 'Reportar problema';

  @override
  String get exerciseReportSubmit => 'Enviar reporte';

  @override
  String get exerciseReportThanks => 'Gracias, revisaremos tu reporte';

  @override
  String get exerciseReportWrongMetrics => 'Métricas incorrectas (peso/reps)';

  @override
  String get exerciseReportWrongGif => 'Imagen o GIF incorrecto';

  @override
  String get exerciseReportWrongName => 'Nombre o traducción incorrecta';

  @override
  String get exerciseReportWrongMuscles => 'Músculos o categoría incorrecta';

  @override
  String get exerciseReportOther => 'Otro';

  @override
  String get exerciseReportNotes => 'Detalles (opcional)';

  @override
  String get repsRequired => 'Indica las repeticiones';

  @override
  String get distanceRequired => 'Indica la distancia en metros';

  @override
  String get distanceMetersLabel => 'm';

  @override
  String setDeleteFailed(String message) {
    return 'No se pudo eliminar la serie: $message';
  }

  @override
  String get exerciseHistory => 'Historial del ejercicio';

  @override
  String get reps => 'Reps';

  @override
  String get done => 'Hecho';

  @override
  String get rirPickerTitle => '¿Cuántas repeticiones más pudiste haber hecho?';

  @override
  String get rirPickerSubtitle =>
      'Opcional. Queda guardado en la serie y no cambia el peso de la siguiente.';

  @override
  String get rirPickerRepsLeft => 'reps más';

  @override
  String get rirPickerSkip => 'Omitir';

  @override
  String setRirCaption(String value) {
    return 'RIR $value';
  }

  @override
  String get newRoutine => 'Nueva rutina';

  @override
  String get newRoutineGroup => 'Nuevo grupo';

  @override
  String get routineGroupName => 'Nombre del grupo';

  @override
  String get routineGroupNameRequired => 'Escribe un nombre para el grupo.';

  @override
  String get routineGroupsRequirePlan =>
      'Los grupos de rutinas están en Gymrat y Gymrat Pro.';

  @override
  String routineGroupLimit(int max) {
    return 'Puedes crear hasta $max grupos.';
  }

  @override
  String get routineGroupUngrouped => 'Sin grupo';

  @override
  String get routineMoveToGroup => 'Mover a grupo';

  @override
  String get routineGroupRename => 'Renombrar grupo';

  @override
  String get routineGroupDelete => 'Eliminar grupo';

  @override
  String get routineGroupDeleteConfirm =>
      'Se eliminarán también las rutinas de este grupo.';

  @override
  String get routineGroupEmpty => 'Todavía no hay rutinas en este grupo.';

  @override
  String get routineGroupDuplicateName => 'Ya tienes un grupo con ese nombre.';

  @override
  String get smartRoutine => 'Rutina inteligente';

  @override
  String get smartRoutineHint =>
      'Elige músculos concretos. Primero entran los que ya entrenas y, si faltan, los más habituales del gym.';

  @override
  String get smartRoutineGenerate => 'Generar rutina';

  @override
  String get smartRoutineNeedSelection => 'Elige al menos un músculo.';

  @override
  String get smartRoutineNoExercises => 'No hay ejercicios para esa selección.';

  @override
  String get generateWithAi => 'Generar con IA';

  @override
  String get noRoutines => 'Sin rutinas creadas';

  @override
  String get createRoutine => 'Crear rutina';

  @override
  String get generateAiRoutineTitle => 'Generar rutina con IA';

  @override
  String get targetMuscles => 'Músculos (ej: Pecho, Tríceps)';

  @override
  String get durationMin => 'Duración (min)';

  @override
  String get routineGenerated => 'Rutina generada y guardada';

  @override
  String alreadyInRoutine(String name) {
    return '\"$name\" ya está en la rutina';
  }

  @override
  String get editRoutine => 'Editar rutina';

  @override
  String get routineName => 'Nombre de la rutina';

  @override
  String get description => 'Descripción';

  @override
  String get discard => 'Descartar';

  @override
  String get routineDiscarded => 'Rutina descartada';

  @override
  String get routineSaved => 'Rutina guardada en Mis rutinas';

  @override
  String routineSavedNamed(String name) {
    return '\"$name\" guardada en Rutinas';
  }

  @override
  String get routineFavorite => 'Marcar como favorita';

  @override
  String get routineUnfavorite => 'Quitar de favoritas';

  @override
  String routineFavoritesMax(int max) {
    return 'Solo puedes tener $max rutinas favoritas en tu perfil';
  }

  @override
  String get friendFavoriteRoutines => 'Rutinas favoritas';

  @override
  String get noFavoriteRoutinesFriend =>
      'Este usuario no tiene rutinas favoritas públicas';

  @override
  String get previewRoutine => 'Previsualizar rutina';

  @override
  String get saveRoutine => 'Guardar rutina';

  @override
  String get shareRoutine => 'Compartir rutina';

  @override
  String get shareRoutineTitle => 'Enviar rutina a un amigo';

  @override
  String get shareRoutineSelectFriend =>
      'Selecciona un amigo para enviarle esta rutina';

  @override
  String shareRoutineSent(String name) {
    return 'Rutina enviada a $name';
  }

  @override
  String shareRoutineFailed(String message) {
    return 'No se pudo compartir: $message';
  }

  @override
  String get shareRoutineNoFriends => 'Agrega amigos para compartir rutinas';

  @override
  String get routineShareAccepted => 'Rutina guardada en tu biblioteca';

  @override
  String get routineShareDeclined => 'Solicitud de rutina rechazada';

  @override
  String get routineShareUnavailable => 'Esta solicitud ya no está disponible';

  @override
  String get accept => 'Aceptar';

  @override
  String get decline => 'Rechazar';

  @override
  String saveFailed(String message) {
    return 'No se pudo guardar: $message';
  }

  @override
  String moreExercises(int count) {
    return '+ $count ejercicios más';
  }

  @override
  String exercisesSection(int count) {
    return 'Ejercicios ($count)';
  }

  @override
  String get add => 'Añadir';

  @override
  String get coachTitle => 'Coach IA';

  @override
  String get coachWelcome => 'Tu entrenador personal con IA';

  @override
  String get coachWelcomeHint =>
      'Pídele una rutina y la guardarás cuando estés listo.\nConfigura tu API key en Perfil.';

  @override
  String coachDailyLimitReached(int limit) {
    return 'Has alcanzado el límite diario de $limit mensajes del Coach IA. Mejora tu plan para más.';
  }

  @override
  String coachDailyLimitRemaining(int remaining, int limit) {
    return '$remaining de $limit mensajes hoy';
  }

  @override
  String routineLimitReached(int limit) {
    return 'Has alcanzado el límite de $limit rutinas de tu plan. Mejora tu plan para guardar más.';
  }

  @override
  String routineLimitUsage(int used, int limit) {
    return '$used de $limit rutinas guardadas';
  }

  @override
  String get coachAskHint => 'Pregunta o pide una rutina…';

  @override
  String coachMessageCharCounter(int current, int max) {
    return '$current de $max caracteres';
  }

  @override
  String inputCharLimitTrimmed(int max) {
    return 'Se acortó el texto al máximo de $max caracteres.';
  }

  @override
  String get coachRoutineReady =>
      'Aquí tienes tu rutina. Revísala y pulsa Guardar cuando estés listo.';

  @override
  String coachRoutinesReady(int count) {
    return 'Aquí tienes $count rutinas para la semana. Revísalas y guarda las que quieras.';
  }

  @override
  String get coachRoutineTooFewExercises =>
      'No pude armar una rutina variada con ejercicios del catálogo. Prueba pidiéndola de nuevo o elige músculos concretos.';

  @override
  String get coachRoutineFailed =>
      'No pude generar la rutina. Intenta ser más específico (músculos y duración).';

  @override
  String get aiConnectionError =>
      'Error en la conexión. Intenta de nuevo, por favor.';

  @override
  String get coachNoRoutineToSave =>
      'No hay ninguna rutina pendiente por guardar. Primero pídeme que cree una.';

  @override
  String get coachSuggestion1 => '¿Cómo me fue en el último entreno?';

  @override
  String get coachSuggestion2 => '¿Cómo voy de proteína hoy?';

  @override
  String get coachSuggestion3 =>
      'Hazme una rutina de espalda y bíceps para guardar';

  @override
  String get coachSuggestion4 =>
      '¿Cuándo debería descansar cada grupo muscular?';

  @override
  String get requestSent => 'Solicitud enviada';

  @override
  String requestFailed(String message) {
    return 'No se pudo enviar: $message';
  }

  @override
  String searchFailed(String message) {
    return 'Búsqueda falló: $message';
  }

  @override
  String get markRead => 'Marcar leídas';

  @override
  String get notifications => 'Notificaciones';

  @override
  String get pendingRequests => 'Solicitudes pendientes';

  @override
  String get wantsToBeFriend => 'Quiere ser tu amigo';

  @override
  String get requestSentLabel => 'Solicitud enviada';

  @override
  String friendsCount(int count) {
    return 'Amigos ($count)';
  }

  @override
  String get searchFriendsHint => 'Buscar por correo o nombre…';

  @override
  String get removeFriendTitle => 'Eliminar amigo';

  @override
  String removeFriendBody(String name) {
    return '¿Quitar a $name de tu lista?';
  }

  @override
  String get muteFriend => 'Silenciar';

  @override
  String get unmuteFriend => 'Dejar de silenciar';

  @override
  String get friendMutedLabel => 'Silenciado';

  @override
  String friendMuted(String name) {
    return '$name silenciado';
  }

  @override
  String friendUnmuted(String name) {
    return '$name ya no está silenciado';
  }

  @override
  String get friendWorkoutNotify =>
      'Cuando un amigo complete un entreno, te avisaremos aquí.';

  @override
  String get socialNotificationsEmpty =>
      'Sin notificaciones. Comentarios, reacciones, solicitudes de amistad y rutinas compartidas aparecerán aquí.';

  @override
  String get friendRequestAccepted => 'Solicitud de amistad aceptada.';

  @override
  String get friendRequestDeclined => 'Solicitud de amistad rechazada.';

  @override
  String get friendRequestUnavailable => 'Esta solicitud ya no está pendiente.';

  @override
  String get noProfileAccess =>
      'No tienes acceso a este perfil o no sois amigos.';

  @override
  String levelLabel(String level) {
    return 'Nivel: $level';
  }

  @override
  String get noRecordsFriend => 'Aún no tiene records registrados.';

  @override
  String get muscleRecovery => 'Recuperación muscular';

  @override
  String get recoveryHint =>
      'Basado en tus entrenamientos recientes · recuperación en 48 h';

  @override
  String get rest => 'Descanso';

  @override
  String restRemaining(int seconds) {
    return '${seconds}s restantes';
  }

  @override
  String get skip => 'Saltar';

  @override
  String get minus15s => '-15s';

  @override
  String get plus15s => '+15s';

  @override
  String get customRest => 'Descanso personalizado';

  @override
  String get cardioDuration => 'Tiempo';

  @override
  String get cardioSecondsShort => 'seg';

  @override
  String get cardioDistance => 'Distancia';

  @override
  String get cardioIncline => 'Inclinación %';

  @override
  String get cardioDifficulty => 'Grado de dificultad';

  @override
  String get cardioSteps => 'Pasos';

  @override
  String get cardioMetricRequired => 'Indica al menos una métrica de cardio';

  @override
  String cardioSetLabel(int number) {
    return 'Intervalo $number';
  }

  @override
  String get cardioPrDistance => 'Distancia máx.';

  @override
  String get cardioPrDuration => 'Tiempo máx.';

  @override
  String get cardioPrSteps => 'Pasos máx.';

  @override
  String get cardioPrIncline => 'Inclinación máx.';

  @override
  String get cardioPrDifficulty => 'Dificultad máx.';

  @override
  String get exerciseTypeStrength => 'Fuerza';

  @override
  String get exerciseTypeCardio => 'Cardio';

  @override
  String get cardioPresetTreadmill => 'Cinta';

  @override
  String get cardioPresetElliptical => 'Elíptica';

  @override
  String get cardioPresetBike => 'Bici / spinning';

  @override
  String get cardioPresetStair => 'Escaladora';

  @override
  String get cardioPresetRowing => 'Remo';

  @override
  String get cardioPresetCustom => 'Personalizado';

  @override
  String get cardioMetricsLabel => 'Métricas a registrar';

  @override
  String get secondsLabel => 'Segundos';

  @override
  String get customRestChip => 'Personalizado';

  @override
  String restSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get addExercise => 'Añadir ejercicio';

  @override
  String get reorderExercise => 'Arrastrar para reordenar';

  @override
  String get superset => 'Superserie';

  @override
  String get circuit => 'Circuito';

  @override
  String supersetRound(int current, int total) {
    return 'Ronda $current de $total';
  }

  @override
  String get joinSuperset => 'Unir con el de abajo';

  @override
  String get leaveSuperset => 'Quitar de la superserie';

  @override
  String get leaveCircuit => 'Quitar del circuito';

  @override
  String get supersetRounds => 'Rondas';

  @override
  String supersetRoundsCount(int count) {
    return '$count rondas';
  }

  @override
  String get searchByMuscle => 'Buscar por nombre, músculo o categoría…';

  @override
  String get searchExercise => 'Buscar ejercicio…';

  @override
  String inRoutine(int count) {
    return 'En rutina ($count)';
  }

  @override
  String get allGroups => 'Todos los grupos';

  @override
  String get noSearchInRoutine =>
      'Ningún ejercicio coincide con la búsqueda en tu rutina.';

  @override
  String get noExercisesFound => 'No se encontraron ejercicios.';

  @override
  String get noResults => 'Sin resultados';

  @override
  String get swapSimilar => 'Intercambiar por similar';

  @override
  String get noSimilarFound =>
      'No encontramos ejercicios similares.\nPrueba añadir uno manualmente.';

  @override
  String get remove => 'Eliminar';

  @override
  String get noSets => 'Sin series';

  @override
  String get historyTitle => 'Historial';

  @override
  String get noExerciseHistory => 'Sin historial previo para este ejercicio.';

  @override
  String exerciseHistoryLoggedAs(String name) {
    return 'Registrado como: $name';
  }

  @override
  String get loadingHistory => 'Cargando historial…';

  @override
  String lastSessionChip(String detail) {
    return 'Última: $detail';
  }

  @override
  String setLine(int n, String detail) {
    return 'Serie $n: $detail';
  }

  @override
  String repsOnly(int reps) {
    return '$reps reps';
  }

  @override
  String get apiKeySaved =>
      'API key guardada de forma segura en el dispositivo';

  @override
  String get apiKeyDeleted => 'API key eliminada';

  @override
  String get apiKeysTitle => 'API Keys';

  @override
  String get apiKeyPrivacy =>
      'Tu API key se guarda solo en este dispositivo (almacenamiento seguro). Nunca se envía a nuestros servidores. Las llamadas a IA van directamente a OpenAI o Google.';

  @override
  String get saveApiKey => 'Guardar API Key';

  @override
  String get deleteApiKey => 'Eliminar API Key';

  @override
  String get openAiHint => 'Obtén tu key en platform.openai.com';

  @override
  String get geminiHint => 'Obtén tu key en aistudio.google.com';

  @override
  String get openAiKey => 'OpenAI API Key';

  @override
  String get geminiKey => 'Gemini API Key';

  @override
  String get claudeKey => 'Claude API Key';

  @override
  String get claudeHint =>
      'Obtén tu key en console.anthropic.com (API, no Claude Pro).';

  @override
  String get claudeApiNote =>
      'La suscripción Claude Pro no incluye API key. Necesitas crear una en Anthropic Console y pagar por uso.';

  @override
  String get apiGuidesTitle => 'Guías paso a paso';

  @override
  String get apiGuidesSubtitle =>
      'Si es tu primera vez, sigue estos instructivos. También puedes abrir el PDF completo.';

  @override
  String get apiGuideOpenPortal => 'Abrir sitio oficial';

  @override
  String get apiGuideOpenPdf => 'Ver instructivo PDF';

  @override
  String get openAiGuideTitle => 'Cómo obtener tu API Key de OpenAI';

  @override
  String get openAiGuidePortal => 'platform.openai.com/api-keys';

  @override
  String get openAiGuideStep1 =>
      'Abre platform.openai.com en tu navegador y crea una cuenta o inicia sesión con tu correo.';

  @override
  String get openAiGuideStep2 =>
      'Verifica tu correo si es la primera vez. OpenAI puede pedir un número de teléfono para seguridad.';

  @override
  String get openAiGuideStep3 =>
      'Entra a la sección API keys: platform.openai.com/api-keys (menú lateral → API keys).';

  @override
  String get openAiGuideStep4 =>
      'Pulsa «Create new secret key». Ponle un nombre que reconozcas, por ejemplo «FORGEN».';

  @override
  String get openAiGuideStep5 =>
      'Copia la clave en cuanto aparezca. Solo se muestra una vez; si la pierdes, tendrás que crear otra.';

  @override
  String get openAiGuideStep6 =>
      'OpenAI puede pedir agregar un método de pago en Billing antes de usar la API (suele ser pago por uso).';

  @override
  String get openAiGuideStep7 =>
      'Vuelve a FORGEN, pega la clave en el campo de arriba, elige OpenAI y pulsa «Guardar API Key».';

  @override
  String get geminiGuideTitle => 'Cómo obtener tu API Key de Gemini (Google)';

  @override
  String get geminiGuidePortal => 'aistudio.google.com/apikey';

  @override
  String get geminiGuideStep1 =>
      'Abre aistudio.google.com en tu navegador e inicia sesión con tu cuenta de Google.';

  @override
  String get geminiGuideStep2 =>
      'Si es la primera vez, acepta los términos de Google AI Studio cuando te lo pida.';

  @override
  String get geminiGuideStep3 =>
      'Ve a la sección de API keys: aistudio.google.com/apikey (menú «Get API key»).';

  @override
  String get geminiGuideStep4 =>
      'Pulsa «Create API key». Puedes crear un proyecto nuevo de Google Cloud o usar uno existente.';

  @override
  String get geminiGuideStep5 =>
      'Copia la API key generada. Guárdala en un lugar seguro; no la compartas con nadie.';

  @override
  String get geminiGuideStep6 =>
      'Google ofrece un nivel gratuito con límites de uso. Revisa los límites en la consola si lo necesitas.';

  @override
  String get geminiGuideStep7 =>
      'Vuelve a FORGEN, pega la clave en el campo de arriba, elige Gemini y pulsa «Guardar API Key».';

  @override
  String get claudeGuideTitle =>
      'Cómo obtener tu API Key de Claude (Anthropic)';

  @override
  String get claudeGuidePortal => 'console.anthropic.com/settings/keys';

  @override
  String get claudeGuideStep1 =>
      'Abre console.anthropic.com e inicia sesión (cuenta distinta a claude.ai si solo usas el chat).';

  @override
  String get claudeGuideStep2 =>
      'Ve a Settings → API Keys (console.anthropic.com/settings/keys).';

  @override
  String get claudeGuideStep3 =>
      'Pulsa «Create Key», ponle un nombre (ej. FORGEN) y confirma.';

  @override
  String get claudeGuideStep4 =>
      'Copia la key generada. Solo se muestra una vez; guárdala en un lugar seguro.';

  @override
  String get claudeGuideStep5 =>
      'Anthropic cobra por uso en la API (no usa tu suscripción Claude Pro del chat).';

  @override
  String get claudeGuideStep6 =>
      'Vuelve a FORGEN, pega la clave, elige Claude y pulsa «Guardar API Key».';

  @override
  String setsRepsBest(int sets, int reps, String weight) {
    return '$sets series · $reps reps · mejor: $weight';
  }

  @override
  String get recordVolume => 'Volumen';

  @override
  String get recordReps => 'Repeticiones';

  @override
  String get recordMaxWeight => 'Peso máximo';

  @override
  String exercisesAndMuscles(int exercises, int muscles) {
    return '$exercises ejercicios · $muscles músculos';
  }

  @override
  String seriesCompleted(int total) {
    return '$total series · Completado';
  }

  @override
  String seriesProgress(int total, int done) {
    return '$total series · $done/$total hechas';
  }

  @override
  String seriesWithWeight(int total, String weight, int reps) {
    return '$total series · $weight × $reps';
  }

  @override
  String restPeriod(int seconds) {
    return '${seconds}s descanso';
  }

  @override
  String get timeNow => 'Ahora';

  @override
  String timeMinutesAgo(int n) {
    return 'Hace $n min';
  }

  @override
  String timeHoursAgo(int n) {
    return 'Hace $n h';
  }

  @override
  String timeDaysAgo(int n) {
    return 'Hace $n d';
  }

  @override
  String shareWorkoutTitle(String name) {
    return '$name — FORGEN';
  }

  @override
  String shareDuration(int minutes) {
    return '⏱ $minutes min';
  }

  @override
  String shareExerciseCount(int count) {
    return '🏋️ $count ejercicios';
  }

  @override
  String shareTotalReps(int reps) {
    return '🔁 $reps reps totales';
  }

  @override
  String shareMaxWeight(String value) {
    return '📈 Peso máx: $value';
  }

  @override
  String shareVolume(String value) {
    return '📊 Volumen: $value';
  }

  @override
  String shareCalories(String value) {
    return '🔥 Calorías (est.): $value';
  }

  @override
  String get shareNewRecords => '🏆 ¡Nuevos récords vs última vez!';

  @override
  String shareMusclesTrained(String muscles) {
    return '💪 Músculos: $muscles';
  }

  @override
  String get sharePersonalRecords => '🏆 Récords personales:';

  @override
  String shareVolumeUp(String percent) {
    return '📈 +$percent% volumen vs última vez';
  }

  @override
  String get shareAchievementsHeader => '🎉 ¡Logros desbloqueados!';

  @override
  String shareLevelUp(int level) {
    return '⭐ ¡Subiste a nivel $level!';
  }

  @override
  String shareMilestoneUnlocked(String category, String tierName) {
    return '🏅 Medalla $category — $tierName';
  }

  @override
  String shareXpEarned(int xp) {
    return '⚡ +$xp XP';
  }

  @override
  String get summaryAchievementsTitle => '¡Logros desbloqueados!';

  @override
  String get summaryMilestoneUnlocked => 'Nueva medalla';

  @override
  String summaryMilestoneDetail(String category, String tierName) {
    return '$category · $tierName';
  }

  @override
  String get shareExercisesHeader => 'Ejercicios:';

  @override
  String shareExerciseLine(String name, int sets, int reps, String weight) {
    return '• $name: $sets× · $reps reps$weight';
  }

  @override
  String get shareHashtags => '#FORGEN #Entrenamiento';

  @override
  String shareHyroxTitle(String name) {
    return 'HYROX · $name — FORGEN';
  }

  @override
  String shareHyroxTotalTime(String time) {
    return 'Tiempo total: $time';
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
    return 'Superficie: $surface';
  }

  @override
  String shareRunnerSplitLine(int km, String time) {
    return 'Km $km: $time';
  }

  @override
  String get maxWeight => 'Peso máx';

  @override
  String get volume => 'Volumen';

  @override
  String get searchFriendsEmpty =>
      'Busca por correo o nombre para agregar amigos.';

  @override
  String get generatingRoutine => 'Generando rutina…';

  @override
  String get streakWeeks0 => '0 semanas';

  @override
  String get streakWeeks1 => '1 semana';

  @override
  String streakWeeksMany(int count) {
    return '$count semanas';
  }

  @override
  String get volumeShort => 'vol.';

  @override
  String get defaultWorkoutName => 'Entrenamiento';

  @override
  String get rotateBody => 'Girar maniquí';

  @override
  String get bodyFront => 'Frente';

  @override
  String get bodyBack => 'Espalda';

  @override
  String get chooseAvatar => 'Elige tu avatar';

  @override
  String get chooseAvatarHint => 'Selecciona un avatar del catálogo FORGEN';

  @override
  String get changeAvatar => 'Cambiar avatar';

  @override
  String get foodTitle => 'Nutrición';

  @override
  String get foodEaten => 'Consumidas';

  @override
  String get foodBurned => 'Quemadas';

  @override
  String foodCaloriesLeft(int count) {
    return '$count kcal restantes';
  }

  @override
  String get foodDailyBudget => 'Presupuesto del día';

  @override
  String get foodCaloriesAvailable => 'kcal disponibles';

  @override
  String get foodCaloriesSurplus => 'kcal en exceso';

  @override
  String foodBudgetUsed(int percent) {
    return '$percent% usado';
  }

  @override
  String foodBudgetGoal(int goal) {
    return 'objetivo $goal kcal';
  }

  @override
  String get foodStatGoal => 'Objetivo';

  @override
  String foodBudgetSummary(int eaten, int burned, int goal) {
    return '$eaten consumidas · $burned quemadas · objetivo $goal kcal';
  }

  @override
  String get foodTimelineEmpty => 'Sin registros';

  @override
  String get foodEnergyOutputTitle => 'Energía gastada';

  @override
  String get foodEnergyOutputEmpty =>
      'Sin actividad registrada hoy. Añade entrenos en FORGEN o actividades manuales.';

  @override
  String get foodAddActivity => 'Registrar actividad';

  @override
  String get foodFromFitForgeWorkout => 'Entrenamiento FORGEN';

  @override
  String get foodManualActivityLabel => 'Actividad manual';

  @override
  String foodWorkoutBonus(int count) {
    return '+$count kcal al presupuesto por entrenar';
  }

  @override
  String get foodEditCalorieBudget => 'Editar presupuesto calórico';

  @override
  String budgetCreditSummary(int burned, int credited) {
    return 'Del gasto estimado al entrenar ($burned kcal), se suman $credited kcal a tu presupuesto.';
  }

  @override
  String get budgetMethod => 'Fórmula de gasto en reposo';

  @override
  String get budgetMethodMifflin => 'Mifflin-St Jeor';

  @override
  String get budgetMethodKatch => 'Katch-McArdle';

  @override
  String get budgetMethodCunningham => 'Cunningham';

  @override
  String get cardioPowerOptional => 'W (opcional)';

  @override
  String get budgetCompositionHint =>
      'Katch-McArdle y Cunningham usan tu masa libre de grasa para estimar el gasto en reposo y ajustar la proteína. Elígelas solo si confías en tu medición.';

  @override
  String get budgetCompositionMissing =>
      'Sin un dato válido de los últimos 60 días se usa Mifflin-St Jeor. Puedes registrar tu porcentaje de grasa en Métricas corporales.';

  @override
  String get budgetCompositionStale =>
      'No hay una medición reciente de grasa válida. Se usa Mifflin-St Jeor como fórmula de respaldo y la proteína no usa el porcentaje de grasa.';

  @override
  String get budgetStepCount => 'Pasos habituales al día (opcional)';

  @override
  String budgetStepsHint(String level) {
    return 'Excluye entrenos y actividad manual. Si lo dejas vacío, se usa el nivel de tu perfil: $level.';
  }

  @override
  String get budgetStepRange =>
      'Indica entre 0 y 50 000 pasos o deja el campo vacío.';

  @override
  String get budgetPhysicalWork => 'Esfuerzo físico aparte de los pasos';

  @override
  String get budgetWorkNone => 'Ninguno o ligero';

  @override
  String get budgetWorkModerate => 'Moderado · mover cargas a ratos';

  @override
  String get budgetWorkHeavy => 'Alto · trabajo manual intenso';

  @override
  String get budgetCredit => 'Calorías del entreno que se suman a la meta';

  @override
  String get budgetCreditAuto => 'Automático según confianza y objetivo';

  @override
  String get budgetCreditHint =>
      'El gasto mostrado no cambia. En automático se suma entre el 70 % y el 100 % según los datos de cada sesión y tu objetivo.';

  @override
  String get budgetCreditLow =>
      'Sumar poco o nada puede dejarte sin energía suficiente para recuperarte.';

  @override
  String get budgetStrengthHint =>
      'Elige 0 % para trabajar la fuerza sin buscar un aumento de peso.';

  @override
  String get budgetUncalibrated => 'Mantenimiento sin entrenos';

  @override
  String get budgetSaveFailed =>
      'No se guardó el cambio. Revisa tu conexión y vuelve a intentarlo.';

  @override
  String get adaptiveBudgetTitle => 'Ajuste por tendencia';

  @override
  String adaptiveDataProgress(int days, int weights, int span) {
    return '$days días de comida · $weights días con pesaje · $span días de seguimiento';
  }

  @override
  String get adaptiveDataHint =>
      'Necesitamos de 21 a 28 días, al menos 14 con registros de comida suficientes y 6 con pesajes repartidos. Las fluctuaciones grandes pueden retrasar la estimación.';

  @override
  String adaptiveEstimate(int kcal) {
    return 'Mantenimiento estimado por tendencia: $kcal kcal/día';
  }

  @override
  String adaptiveProposal(int maintenance, int goal) {
    return 'Ajuste gradual: mantenimiento de $maintenance kcal y meta de $goal kcal al día.';
  }

  @override
  String get adaptiveActivityIncluded =>
      'El mantenimiento por tendencia ya incluye entrenos y actividades manuales. No se suman de nuevo.';

  @override
  String get adaptiveCooldown =>
      'Puedes aplicar otro ajuste pasados 7 días desde el último cambio.';

  @override
  String get adaptiveApply => 'Aplicar ajuste';

  @override
  String get adaptiveActive => 'Usar mantenimiento por tendencia';

  @override
  String get adaptiveDisable =>
      'Desactívalo y guarda para volver a la fórmula y sumar actividad por separado.';

  @override
  String get calorieBudgetEditorTitle => 'Presupuesto calórico';

  @override
  String get calorieBudgetCurrentGoal => 'Tu objetivo actual';

  @override
  String get calorieBudgetEditorSubtitleDeficit =>
      'Sube el déficit para bajar calorías; bájalo para comer un poco más manteniendo la pérdida de grasa.';

  @override
  String get calorieBudgetEditorSubtitleSurplus =>
      'Sube el superávit para aumentar calorías y favorecer ganancia muscular.';

  @override
  String get calorieBudgetEditorSubtitleMaintenance =>
      'Ajusta ligeramente arriba o abajo del mantenimiento según cómo te sientas.';

  @override
  String get calorieBudgetTdeeLabel => 'Gasto diario estimado (TDEE)';

  @override
  String get calorieBudgetDeficitSliderTitle => 'Intensidad del déficit';

  @override
  String get calorieBudgetSurplusSliderTitle => 'Intensidad del superávit';

  @override
  String get calorieBudgetMaintenanceSliderTitle => 'Ajuste fino';

  @override
  String get calorieBudgetSliderLessCalories => 'Menos kcal';

  @override
  String get calorieBudgetSliderMoreCalories => 'Más kcal';

  @override
  String get calorieBudgetSliderLessDeficit => 'Menos déficit';

  @override
  String get calorieBudgetSliderMoreDeficit => 'Más déficit';

  @override
  String get calorieBudgetSliderLessSurplus => 'Menos superávit';

  @override
  String get calorieBudgetSliderMoreSurplus => 'Más superávit';

  @override
  String calorieBudgetDeficitIntensity(int percent) {
    return '$percent% déficit';
  }

  @override
  String calorieBudgetSurplusIntensity(int percent) {
    return '$percent% superávit';
  }

  @override
  String calorieBudgetCaloriesRemoved(int kcal) {
    return '−$kcal kcal bajo tu TDEE';
  }

  @override
  String calorieBudgetCaloriesAdded(int kcal) {
    return '+$kcal kcal sobre tu TDEE';
  }

  @override
  String calorieBudgetMaintenanceDelta(String signed) {
    return '$signed kcal vs mantenimiento';
  }

  @override
  String get calorieBudgetAdjustmentLabel => 'Ajuste';

  @override
  String get calorieBudgetResultLabel => 'Tu presupuesto base';

  @override
  String get calorieBudgetDeficitMode => 'Déficit calórico';

  @override
  String get calorieBudgetSurplusMode => 'Superávit calórico';

  @override
  String get calorieBudgetMaintenanceMode => 'Mantenimiento';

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
    return 'Restaurar recomendado ($label)';
  }

  @override
  String get calorieBudgetSave => 'Guardar presupuesto';

  @override
  String get calorieBudgetBmrRequired =>
      'Completa peso, altura, edad y género en tu perfil para calcular tu presupuesto.';

  @override
  String get calorieBudgetWarnWrongDirectionDeficit =>
      'Para pérdida de grasa necesitas un déficit (porcentaje negativo).';

  @override
  String calorieBudgetWarnDeficitTooSmall(int kcal) {
    return 'El déficit es muy pequeño ($kcal kcal). Se recomienda al menos 100 kcal/día para ver progreso.';
  }

  @override
  String get calorieBudgetWarnDeficitTooAggressive =>
      'Déficit muy agresivo. Puede afectar energía y recuperación.';

  @override
  String get calorieBudgetWarnWrongDirectionSurplus =>
      'El ajuste está fuera del rango de tu objetivo.';

  @override
  String calorieBudgetWarnSurplusTooSmall(int kcal) {
    return 'El superávit es muy pequeño ($kcal kcal). Se recomienda al menos 100 kcal/día.';
  }

  @override
  String get calorieBudgetWarnSurplusTooHigh =>
      'Superávit elevado. Un exceso grande puede aumentar grasa corporal.';

  @override
  String get calorieBudgetWarnMaintenanceDrift =>
      'Estás lejos del mantenimiento. Considera alinear con tu objetivo actual.';

  @override
  String get foodMealsTitle => 'Comidas del día';

  @override
  String get foodWaterTitle => 'Agua';

  @override
  String foodWaterAddGlass(String amount) {
    return 'Agregar vaso ($amount)';
  }

  @override
  String get foodWaterAddCustom => 'Agregar cantidad personalizada';

  @override
  String get foodWaterCustomTitle => 'Cantidad de agua';

  @override
  String get foodWaterCustomHint => 'ml';

  @override
  String get foodWaterCustomHintOz => 'oz';

  @override
  String get foodWaterCustomInvalid => 'Ingresa entre 1 y 5000 ml.';

  @override
  String get foodWaterCustomInvalidOz => 'Ingresa entre 0.1 y 169 oz.';

  @override
  String get foodWaterCustomConfirm => 'Agregar';

  @override
  String get foodWaterUnitLiters => 'L';

  @override
  String get foodWaterUnitOz => 'oz';

  @override
  String get foodWaterUndo => 'Deshacer último vaso';

  @override
  String foodWaterOfGoal(String goal) {
    return 'de $goal';
  }

  @override
  String foodWaterGlassesLogged(int count) {
    return '$count vasos';
  }

  @override
  String get foodWaterGoalHint => 'Meta según tu peso y perfil.';

  @override
  String get foodWaterGoalFallbackHint =>
      'Añade tu peso en Perfil para una meta personalizada.';

  @override
  String get foodActivitiesTitle => 'Actividades del día';

  @override
  String get foodActivityManual => 'Actividades manuales';

  @override
  String get foodActivityAdd => 'Agregar actividad';

  @override
  String get foodActivityAddHint =>
      'Registra entrenos u otras actividades que no hayas documentado en FORGEN.';

  @override
  String get foodActivityName => 'Nombre de la actividad';

  @override
  String get foodActivityNameHint => 'Ej. Caminata, yoga, fútbol…';

  @override
  String get foodActivityNameRequired => 'Escribe un nombre para la actividad.';

  @override
  String get foodActivityCalories => 'Calorías quemadas';

  @override
  String get foodActivityCaloriesHint => '150';

  @override
  String get foodActivityCaloriesInvalid => 'Indica calorías entre 1 y 9999.';

  @override
  String get foodActivitySave => 'Guardar actividad';

  @override
  String foodManualActivityBonus(int count) {
    return '+$count kcal por actividades manuales';
  }

  @override
  String get mealBreakfast => 'Desayuno';

  @override
  String get mealLunch => 'Almuerzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnack => 'Otros';

  @override
  String get foodBmrMissingHint =>
      'Completa tu peso y datos en Perfil para calcular tu objetivo calórico personalizado.';

  @override
  String get foodSearchHint => 'Filtrar alimentos registrados';

  @override
  String get foodModeBarcode => 'Código';

  @override
  String get foodModeSearch => 'Buscar';

  @override
  String get foodModePhoto => 'Foto';

  @override
  String get foodModeQuick => 'Rápido';

  @override
  String get foodModeManual => 'Manual';

  @override
  String get foodRecentSearches => 'Alimentos recientes';

  @override
  String get foodNoRecent => 'Aún no has registrado alimentos.';

  @override
  String get foodCatalogSection => 'Catálogo FORGEN';

  @override
  String get foodCatalogNoResults =>
      'Sin resultados. Prueba con otro nombre o usa Rápido con IA.';

  @override
  String get foodPackagedSection => 'Productos empacados';

  @override
  String get foodAiFailed =>
      'No se pudo estimar el alimento. Revisa tu API key o intenta de nuevo.';

  @override
  String get foodBarcodeNotFound =>
      'Producto no encontrado en la base de datos.';

  @override
  String get foodBarcodeRegisterOffer =>
      'Puedes registrarlo con una foto de la tabla nutricional y otra del frente. Las fotos solo se usan para comprobar los datos y no se guardan.';

  @override
  String get foodBarcodeRegisterAction => 'Registrar producto';

  @override
  String get foodBarcodeRegisterTitle => 'Registrar producto';

  @override
  String get foodBarcodeRegisterHint =>
      'FORGEN toma el nombre de la foto del frente y comprueba que la tabla nutricional se lea bien.';

  @override
  String get foodBarcodeRegisterName => 'Nombre del producto';

  @override
  String get foodBarcodeRegisterNutrition => 'Tabla nutricional';

  @override
  String get foodBarcodeRegisterFront => 'Frente del producto';

  @override
  String get foodBarcodeRegisterRetake => 'Tomar otra foto';

  @override
  String get foodBarcodeRegisterReading => 'FORGEN está revisando las fotos…';

  @override
  String get foodBarcodeRegisterMissing => 'Toma las dos fotos.';

  @override
  String get foodBarcodeRegisterUnreadable =>
      'No se pudo leer la tabla nutricional. Tómala de cerca, con luz y sin recortar los números.';

  @override
  String get foodBarcodeRegisterFrontUnread =>
      'No se pudo leer el nombre en el frente del producto.';

  @override
  String get foodBarcodeRegisterNameMismatch =>
      'El nombre no coincide con el que se lee en el frente del empaque.';

  @override
  String get foodBarcodeRegisterRejected => 'Ese nombre no se puede usar.';

  @override
  String get foodBarcodeRegisterFailed =>
      'No se pudo guardar el producto. Inténtalo de nuevo.';

  @override
  String get foodBarcodeHint =>
      'Apunta la cámara al código de barras del empaque.';

  @override
  String get foodBarcodeCameraDenied =>
      'Se necesita permiso de cámara para escanear códigos.';

  @override
  String get foodBarcodeUnsupported =>
      'Este dispositivo no tiene cámara compatible con el escáner.';

  @override
  String get foodBarcodeGenericError =>
      'No se pudo abrir la cámara. Revisa permisos o prueba en un dispositivo físico.';

  @override
  String get foodBarcodeRetry => 'Reintentar';

  @override
  String get foodBarcodeOpenSettings => 'Abrir ajustes de la app';

  @override
  String get foodBarcodePhotoAction => 'Tomar foto';

  @override
  String get foodBarcodeGalleryAction => 'Galería';

  @override
  String get foodBarcodePhotoFallback =>
      'Si el visor en vivo no arranca, escanea desde una foto o la galería.';

  @override
  String get foodBarcodeNotDetectedInPhoto =>
      'No se detectó código de barras en la imagen. Acerca más el empaque e intenta de nuevo.';

  @override
  String get foodBarcodeLookupFailed =>
      'Error al consultar el código. Revisa tu conexión.';

  @override
  String get foodPer100gNote =>
      'Los valores nutricionales se calculan por cada 100 g/ml.';

  @override
  String get foodQuickAddHint =>
      'Describe lo que estás comiendo y la IA calculará calorías y macros.';

  @override
  String get foodQuickAddSpecificityHint =>
      'Entre más específico seas, más precisa será la IA.';

  @override
  String get foodQuickAddPlaceholder =>
      'Ej.: 2 huevos revueltos con 2 cucharadas de queso cottage y una rebanada de pan integral\n\nEj2.: 120 g de pechuga de pollo a la parrilla y 50 g de arroz blanco con cebolla';

  @override
  String get foodQuickAddAction => 'Estimar con IA';

  @override
  String get foodQuickAddDictate => 'Dictar';

  @override
  String get foodQuickAddDictateListening =>
      'Te estoy escuchando… Habla ahora.';

  @override
  String get foodQuickAddDictatePreparing => 'Preparando micrófono…';

  @override
  String get foodQuickAddDictateStop => 'Detener dictado';

  @override
  String get foodQuickAddDictateUnavailable =>
      'El dictado no está disponible en este dispositivo.';

  @override
  String get foodQuickAddDictateLocaleUnavailable =>
      'No hay reconocimiento de voz en español en el teléfono. Instala el paquete de idioma en Ajustes del sistema o dicta con el teclado Samsung.';

  @override
  String get foodQuickAddDictatePermissionDenied =>
      'Activa el permiso de micrófono para dictar.';

  @override
  String get foodQuickAddVoiceNote => 'Nota de voz';

  @override
  String get foodQuickAddVoiceNoteHint =>
      'Graba hasta 15 s y la IA transcribirá tu comida.';

  @override
  String foodQuickAddVoiceNoteRecording(int seconds) {
    return 'Grabando… ${seconds}s / 15 s';
  }

  @override
  String get foodQuickAddVoiceNoteStop => 'Detener y enviar';

  @override
  String get foodQuickAddVoiceNoteProcessing => 'Transcribiendo nota de voz…';

  @override
  String get foodQuickAddVoiceNoteFailed =>
      'No se pudo transcribir la nota de voz. Intenta de nuevo o escribe la comida.';

  @override
  String get foodQuickAddVoiceNoteUnavailable =>
      'La nota de voz no está disponible en este dispositivo.';

  @override
  String get foodQuickAddVoiceNoteUnsupportedProvider =>
      'Las notas de voz requieren OpenAI o Gemini configurado en tu perfil.';

  @override
  String get foodManualAddHint =>
      'Introduce los datos de una porción. Se guardará en tu dispositivo para reutilizarlo.';

  @override
  String get foodManualAddAction => 'Continuar';

  @override
  String get foodManualSavedFoods => 'Guardados en este dispositivo';

  @override
  String get foodManualNoSaved => 'Aún no tienes alimentos manuales guardados.';

  @override
  String get foodManualNameRequired => 'Escribe el nombre del alimento.';

  @override
  String get foodManualCaloriesRequired =>
      'Introduce calorías mayores que cero.';

  @override
  String get foodManualGramsLabel => 'gramos totales (g)';

  @override
  String get foodPortionUnit => 'porción';

  @override
  String get foodManualQuantityHint =>
      'Ajusta las porciones; calorías y macros se recalculan solos.';

  @override
  String get foodPhotoHint =>
      'Toma una foto de tu plato. La IA identificará los alimentos y sugerirá los macros.';

  @override
  String get foodPhotoAction => 'Tomar foto';

  @override
  String get foodPhotoGalleryAction => 'Elegir de galería';

  @override
  String get foodPhotoReferenceCaption =>
      'Esta foto se usa al recalcular con IA';

  @override
  String get foodPhotoTapToExpand => 'Toca para ampliar';

  @override
  String get foodPhotoContextTitle => '¿Quieres añadir contexto?';

  @override
  String get foodPhotoContextHint =>
      'Opcional. Por ejemplo: aceite, salsa, el peso exacto o un ingrediente que no se ve bien.';

  @override
  String get foodPhotoContextPlaceholder =>
      'Ej.: lleva 1 cucharada de aceite y el pollo era a la plancha';

  @override
  String get foodPhotoContextAnalyze => 'Analizar';

  @override
  String foodQuantityLabel(String unit) {
    return 'Cantidad ($unit)';
  }

  @override
  String get foodNameLabel => 'Nombre';

  @override
  String get foodNameHint => 'ej. Pechuga a la plancha con arroz y brócoli';

  @override
  String get foodMacrosAutoHint =>
      'Ajusta los gramos; calorías y macros se recalculan solos.';

  @override
  String get foodAiCorrectionHint => '¿La IA se equivocó?';

  @override
  String get foodAiCorrectionPlaceholder =>
      'Ej.: eran 3 tortillas, no 2, y cada una tiene 56 kcal';

  @override
  String get foodAiCorrectionAction => 'Recalcular con IA';

  @override
  String get foodAnalyzing => 'Analizando…';

  @override
  String get foodDetailTitle => 'Detalle nutricional';

  @override
  String get foodAddThis => 'Añadir alimento';

  @override
  String get foodServingLabel => 'Porción';

  @override
  String get foodCaloriesLabel => 'Calorías (kcal)';

  @override
  String get foodIngredients => 'Ingredientes';

  @override
  String get foodIngredientBreakdownHint =>
      'Peso estimado por componente — corrige abajo si algo no cuadra';

  @override
  String foodIngredientGrams(String grams) {
    return '~$grams g';
  }

  @override
  String foodIngredientTotalGrams(String grams) {
    return 'Total estimado · ~$grams g';
  }

  @override
  String get macroProtein => 'Proteína';

  @override
  String get macroFat => 'Grasa';

  @override
  String get macroCarbs => 'Carbohidratos';

  @override
  String get macroFiber => 'Fibra';

  @override
  String foodMealGoalPlaceholder(int eaten, int goal) {
    return '$eaten / $goal kcal';
  }

  @override
  String get routineExerciseSets => 'Series';

  @override
  String routineExerciseWeight(String unit) {
    return 'Peso ($unit)';
  }

  @override
  String get routineAddSet => 'Añadir serie';

  @override
  String routineSetNumber(int number) {
    return 'Ser. $number';
  }

  @override
  String get dailyTipOfDayTitle => 'Tip del día';

  @override
  String get dailyTipCategoryTip => 'Consejo';

  @override
  String get dailyTipCategoryMyth => 'Mito desmentido';

  @override
  String get dailyTipGotIt => 'Entendido';

  @override
  String get dailyTip_general_doms =>
      'Sentir el músculo resentido al día siguiente no dice si el entrenamiento fue bueno. Puedes mejorar sin ese dolor intenso.';

  @override
  String get dailyTip_general_sweat =>
      'Sudar más no quema más grasa. El sudor es sobre todo agua y sales; importa el esfuerzo y tu balance calórico.';

  @override
  String get dailyTip_general_sleep =>
      'Dormir entre 7 y 9 horas ayuda a recuperar músculo, regular el apetito y rendir mejor.';

  @override
  String get dailyTip_general_spot =>
      'No puedes quemar grasa solo en el abdomen haciendo abdominales. La grasa baja en todo el cuerpo según genética y déficit calórico.';

  @override
  String get dailyTip_general_progressive =>
      'La sobrecarga progresiva — más peso, repeticiones o series con el tiempo — es la base para mejorar.';

  @override
  String get dailyTip_general_bulky =>
      'Levantar pesas no hace que la mayoría de mujeres se vean muy musculosas de la noche a la mañana. Ganar mucho músculo lleva años y mucho volumen.';

  @override
  String get dailyTip_general_warmup =>
      'Calentar 5–10 minutos con movimientos específicos reduce lesiones y mejora la calidad de tus series.';

  @override
  String get dailyTip_general_carbs_night =>
      'Los carbohidratos por la noche no engordan por la hora. Lo que cuenta es el total de calorías del día.';

  @override
  String get dailyTip_general_hydration =>
      'Incluso una deshidratación leve puede bajar tu fuerza y concentración. Bebe agua durante el día, no solo en el gimnasio.';

  @override
  String get dailyTip_general_stretch_cold =>
      'Estirar en frío antes de levantar peso no protege mejor que un calentamiento activo con movimiento.';

  @override
  String get dailyTip_general_scale_daily =>
      'El peso en la báscula varía por agua, sal y digestión. Fíjate en la tendencia semanal, no en un solo día.';

  @override
  String get dailyTip_general_meal_timing =>
      'No hace falta comer cada 3 horas para perder grasa o ganar músculo. Importa el total diario de calorías y proteína.';

  @override
  String get dailyTip_general_detox =>
      'Tu hígado y riñones ya depuran el cuerpo. Los jugos detox o tés milagro no reemplazan buena alimentación y descanso.';

  @override
  String get dailyTip_general_rest_days =>
      'Los días de descanso no son tiempo perdido: ahí el cuerpo asimila gran parte del entrenamiento.';

  @override
  String get dailyTip_general_form_first =>
      'Subir peso con mala técnica frena el progreso y aumenta el riesgo de lesión.';

  @override
  String get dailyTip_general_steps =>
      'Camina más en el día a día: esa actividad extra puede ayudar tanto como añadir cardio formal.';

  @override
  String get dailyTip_general_fasted_cardio =>
      'Entrenar en ayunas no quema más grasa por arte de magia. Lo que importa es el déficit calórico total del día.';

  @override
  String get dailyTip_general_bcaa =>
      'Si ya comes suficiente proteína, los BCAA aportan poco extra. Prioriza comidas completas antes que suplementos sueltos.';

  @override
  String get dailyTip_general_creatine =>
      'La creatina monohidrato está muy estudiada: suele mejorar fuerza y rendimiento en series repetidas, con buen perfil de seguridad.';

  @override
  String get dailyTip_general_pain_vs_soreness =>
      'La molestia muscular al día siguiente es normal; el dolor agudo, punzante o en la articulación no lo es. Aprende a distinguirlos.';

  @override
  String get dailyTip_general_consistency =>
      'Tres entrenamientos buenos por semana, todo el año, superan un mes perfecto que luego abandonas.';

  @override
  String get dailyTip_general_track_progress =>
      'Anotar pesos, repeticiones o tiempos te muestra progreso real cuando el espejo no cambia de un día para otro.';

  @override
  String get dailyTip_general_fiber =>
      'Más fibra mejora la saciedad y la digestión. Frutas, legumbres y verduras ayudan a cumplir tus metas sin pasar hambre.';

  @override
  String get dailyTip_general_toning_machines =>
      'Las máquinas vibratorias de tonificar no sustituyen entrenar con carga progresiva y buena alimentación.';

  @override
  String get dailyTip_general_sweat_detox =>
      'Sudar en sauna o con chaleco no elimina toxinas ni grasa: solo pierdes agua que recuperarás al hidratarte.';

  @override
  String get dailyTip_hypertrophy_failure =>
      'No hace falta llegar al fallo en cada serie. Dejar 1–3 repeticiones en reserva suele bastar para ganar músculo.';

  @override
  String get dailyTip_hypertrophy_confusion =>
      'No necesitas cambiar todos los ejercicios cada semana para confundir al músculo. Constancia y progresión importan más.';

  @override
  String get dailyTip_hypertrophy_protein =>
      'La proteína total del día importa más que tomarla justo después del entreno.';

  @override
  String get dailyTip_hypertrophy_compounds =>
      'Prioriza ejercicios compuestos (sentadilla, peso muerto, press) y añade aislamiento donde haga falta.';

  @override
  String get dailyTip_hypertrophy_volume =>
      'La mayoría progresa bien con unas 10–20 series efectivas por grupo muscular a la semana, bien repartidas.';

  @override
  String get dailyTip_hypertrophy_tempo =>
      'Las repeticiones ultra lentas no son obligatorias para ganar músculo. Controla el movimiento, pero no renuncies a subir carga.';

  @override
  String get dailyTip_hypertrophy_pump =>
      'La congestión muscular se siente bien, pero no es la única señal de un buen entreno. Fuerza y volumen progresivo también cuentan.';

  @override
  String get dailyTip_hypertrophy_frequency =>
      'Trabajar cada músculo 2 veces por semana suele ser más eficiente que una sola sesión muy larga.';

  @override
  String get dailyTip_hypertrophy_eccentric =>
      'La fase de bajada importa: controla el peso al bajar en lugar de dejar caer la barra.';

  @override
  String get dailyTip_hypertrophy_mind_muscle =>
      'Pensar en el músculo que trabajas puede ayudar en aislamiento, pero no reemplaza mover cargas suficientes en compuestos pesados.';

  @override
  String get dailyTip_hypertrophy_deload =>
      'Una semana con menos volumen cada 4–8 semanas puede ayudarte a superar estancamientos.';

  @override
  String get dailyTip_hypertrophy_sleep_growth =>
      'Gran parte de la recuperación muscular ocurre mientras duermes. Dormir poco frena tus ganancias aunque entrenes duro.';

  @override
  String get dailyTip_strength_rest =>
      'En series pesadas (3–6 repeticiones), descansar 2–4 minutos suele dar mejor resultado que apresurarse.';

  @override
  String get dailyTip_strength_failure =>
      'No hace falta entrenar siempre al fallo para ganar fuerza. Primero van la técnica y subir carga con progresión.';

  @override
  String get dailyTip_strength_technique =>
      'Subir peso sin perder técnica es más seguro y sostenible que forzar repeticiones mal hechas.';

  @override
  String get dailyTip_strength_specificity =>
      'Para sentadilla más pesada, necesitas practicar sentadillas con carga de forma regular, no solo accesorios.';

  @override
  String get dailyTip_strength_belt =>
      'Un cinturón de levantamiento no debilita el abdomen si lo usas en series muy pesadas y sigues entrenando sin él en accesorios.';

  @override
  String get dailyTip_strength_warmup_sets =>
      'Series de aproximación graduales preparan la técnica y el sistema nervioso antes del trabajo pesado.';

  @override
  String get dailyTip_strength_cns =>
      'Las sesiones muy pesadas cansan el sistema nervioso. Alterna días duros con días moderados o técnicos.';

  @override
  String get dailyTip_strength_accessories =>
      'Accesorios bien elegidos (espalda, tríceps, abdomen) corrigen puntos débiles que limitan tus levantamientos principales.';

  @override
  String get dailyTip_strength_1rm_test =>
      'Probar tu máximo de una repetición cada semana suma fatiga y riesgo. Usa series submáximas y estima el progreso.';

  @override
  String get dailyTip_strength_grip =>
      'Un agarre débil puede limitar peso muerto y remos antes que espalda o piernas. Vale la pena entrenarlo.';

  @override
  String get dailyTip_strength_leg_drive =>
      'Empujar con las piernas y tensar la espalda en press banca transmite más fuerza que empujar solo con brazos.';

  @override
  String get dailyTip_strength_program_hopping =>
      'Cambiar de rutina cada dos semanas impide adaptarte. Dale tiempo a un plan antes de cambiarlo.';

  @override
  String get dailyTip_fatloss_cardio =>
      'El cardio ayuda, pero combinarlo con fuerza y déficit calórico preserva músculo y mejora tu composición corporal.';

  @override
  String get dailyTip_fatloss_strength =>
      'Sigue entrenando fuerza en déficit: ayuda a conservar masa muscular.';

  @override
  String get dailyTip_fatloss_starve =>
      'Comer demasiado poco frena el progreso, aumenta el hambre y puede hacerte perder músculo.';

  @override
  String get dailyTip_fatloss_scale =>
      'En déficit es normal retener agua algunos días. Confía en la tendencia, medidas y rendimiento, no en una sola pesada.';

  @override
  String get dailyTip_fatloss_cheat_meal =>
      'Una comida libre no acelera el metabolismo varios días. Puede ayudarte a nivel mental si encaja en tus calorías semanales.';

  @override
  String get dailyTip_fatloss_protein =>
      'Más proteína en déficit reduce el hambre y protege músculo. Apunta a unos 1,6–2,2 g por kg de peso, según lo que puedas sostener.';

  @override
  String get dailyTip_fatloss_neat =>
      'Camina más, usa escaleras y muévete fuera del gimnasio. Ese gasto extra del día a día suma mucho en una etapa de definición.';

  @override
  String get dailyTip_fatloss_fat_burn_zone =>
      'Existe la zona de quema de grasa, pero quemar más grasa por minuto no sirve si el gasto total de la semana es menor.';

  @override
  String get dailyTip_fatloss_slow_cut =>
      'Déficits moderados (unos 300–500 kcal) suelen preservar más músculo y energía que cortes muy agresivos.';

  @override
  String get dailyTip_fatloss_liquids =>
      'Refrescos, alcohol y cafés con crema suman calorías sin llenarte. Revisar lo que bebes es un cambio fácil y efectivo.';

  @override
  String get dailyTip_fatloss_steps =>
      'Apuntar a 8–10 mil pasos al día en definición mejora la adherencia sin horas extra de cardio.';

  @override
  String get dailyTip_fatloss_sleep =>
      'Dormir poco aumenta el hambre y cuesta más seguir la dieta. El descanso también forma parte del déficit.';

  @override
  String get dailyTip_endurance_easy =>
      'La mayoría de tus carreras o sesiones deberían ser a ritmo cómodo, donde puedas hablar, para construir base.';

  @override
  String get dailyTip_endurance_more =>
      'Más kilometraje no siempre es mejor. Entrenar de más empeora tiempos y sube el riesgo de lesión.';

  @override
  String get dailyTip_endurance_8020 =>
      'Regla 80/20: unos 80 % del volumen a ritmo fácil y un 20 % intenso. Así construyes base sin agotarte.';

  @override
  String get dailyTip_endurance_strength =>
      'La fuerza de piernas y abdomen mejora la economía de carrera y reduce lesiones por sobrecarga.';

  @override
  String get dailyTip_endurance_shoes =>
      'Rotar zapatillas y no acumular demasiados kilómetros en un solo par alarga su vida útil y protege las articulaciones.';

  @override
  String get dailyTip_endurance_hydration =>
      'En sesiones largas, hidratarte antes y durante evita bajones bruscos de ritmo por sed o calor.';

  @override
  String get dailyTip_endurance_intervals =>
      'Los intervalos bien planificados mejoran tu capacidad aeróbica, pero no reemplazan el volumen fácil de base.';

  @override
  String get dailyTip_endurance_recovery =>
      'Dormir, comer bien e hidratarte después de una sesión larga importan tanto como el entrenamiento en sí.';

  @override
  String get dailyTip_endurance_taper =>
      'Bajar el volumen 1–2 semanas antes de una carrera importante deja las piernas frescas sin perder forma.';

  @override
  String get dailyTip_endurance_only_cardio =>
      'Correr solo, sin fuerza, puede aumentar el riesgo de tendinitis. Incluye 1–2 sesiones de fuerza por semana.';

  @override
  String get dailyTip_maintenance_consistency =>
      'Entrenar 3–4 días por semana de forma constante supera ciclos perfectos que acabas abandonando.';

  @override
  String get dailyTip_maintenance_deload =>
      'Una semana más ligera cada 4–8 semanas puede ayudarte a recuperar y mantener el progreso.';

  @override
  String get dailyTip_maintenance_variety =>
      'Pequeños cambios de ejercicios cada mes mantienen la motivación sin echar por tierra tu progresión.';

  @override
  String get dailyTip_maintenance_microcycles =>
      'Alternar semanas más duras y más ligeras evita estancarte sin tener que dejar de entrenar.';

  @override
  String get dailyTip_maintenance_mobility =>
      'Unos 10 minutos de movilidad, 2–3 veces por semana, mejoran tu rango de movimiento y comodidad al entrenar.';

  @override
  String get dailyTip_maintenance_perfect_week =>
      'No necesitas una semana perfecta para mantenerte en forma. Un 80 % de adherencia constante basta.';

  @override
  String get dailyTip_maintenance_habits =>
      'Enlaza el entreno a una hora fija (después del trabajo, antes de cenar) para que cueste menos saltártelo.';

  @override
  String get dailyTip_maintenance_social =>
      'Las comidas sociales caben en mantenimiento: equilibra el día o la semana en lugar de compensar con ayunos extremos.';

  @override
  String get dailyTip_maintenance_health =>
      'Presión arterial, energía diaria y calidad del sueño son señales tan válidas como el peso en la báscula.';

  @override
  String get dailyTip_maintenance_enjoy =>
      'El plan que disfrutas es el que mantendrás años. Elige entrenamientos que quieras repetir.';

  @override
  String get offlineModeBanner =>
      'Sin conexión — solo Entrenar y Perfil están disponibles. Tus rutinas y entrenos se guardan en el dispositivo';

  @override
  String get offlineProfileUnavailable =>
      'No hay datos de perfil guardados. Conéctate a internet al menos una vez para usar el perfil offline.';

  @override
  String offlinePendingSyncBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrenamientos pendientes de subir',
      one: '1 entrenamiento pendiente de subir',
    );
    return '$_temp0';
  }

  @override
  String get offlineSyncNow => 'Subir ahora';

  @override
  String get offlineDismissPending => 'Cancelar';

  @override
  String get offlineDismissPendingTitle => '¿Descartar la subida pendiente?';

  @override
  String get offlineDismissPendingBody =>
      'El aviso desaparecerá y no se volverá a intentar subir. El entrenamiento se queda en este dispositivo si ya estaba guardado.';

  @override
  String get offlineSyncFailed =>
      'No se pudo subir el entrenamiento. Prueba de nuevo o cancela el aviso.';

  @override
  String get offlineSyncNeedSignIn =>
      'Inicia sesión para subir el entrenamiento.';

  @override
  String get offlinePrepareTitle => 'Preparar modo offline';

  @override
  String get offlinePrepareSubtitle =>
      'Descarga rutinas y series previas para entrenar sin señal';

  @override
  String offlinePrepareDone(int routines, int sets) {
    return 'Listo: $routines rutinas y $sets ejercicios con historial guardados';
  }

  @override
  String offlinePrepareFailed(String message) {
    return 'No se pudo preparar el modo offline: $message';
  }

  @override
  String get offlineDownloadExercisesTitle => 'Descargar ejercicios del cloud';

  @override
  String get offlineDownloadExercisesSubtitleEmpty =>
      'Guarda el catálogo extendido (~1100 ejercicios) con GIFs en tu dispositivo';

  @override
  String offlineDownloadExercisesSubtitleDone(int count) {
    return '$count ejercicios guardados en el dispositivo';
  }

  @override
  String offlineDownloadExercisesProgress(int downloaded, int total) {
    return 'Descargando datos: $downloaded de $total ejercicios…';
  }

  @override
  String offlineDownloadExercisesProgressUnknown(int downloaded) {
    return 'Descargando datos: $downloaded ejercicios…';
  }

  @override
  String offlineDownloadExercisesProgressMedia(int downloaded, int total) {
    return 'Descargando GIFs: $downloaded de $total ilustraciones…';
  }

  @override
  String offlineDownloadExercisesProgressMediaUnknown(int downloaded) {
    return 'Descargando GIFs: $downloaded ilustraciones…';
  }

  @override
  String offlineDownloadExercisesDone(int count, int media) {
    return 'Catálogo descargado: $count ejercicios, $media con GIF';
  }

  @override
  String offlineDownloadExercisesFailed(String message) {
    return 'No se pudo descargar el catálogo: $message';
  }

  @override
  String offlineDownloadExercisesUpToDate(int count, int media) {
    return 'Ya tienes el catálogo completo: $count ejercicios, $media con GIF. No hay nada nuevo.';
  }

  @override
  String get offlineDownloadExercisesConfirmTitle => 'Actualizar catálogo';

  @override
  String offlineDownloadExercisesConfirmBody(
      int local, int missing, int media) {
    return 'Ya tienes $local ejercicios guardados. Hay $missing ejercicios nuevos y $media GIFs pendientes. ¿Descargar solo lo faltante?';
  }

  @override
  String get offlineDownloadExercisesConfirmAction => 'Descargar faltantes';

  @override
  String offlineDownloadExercisesSubtitleUpToDate(int count) {
    return '$count ejercicios · todo al día';
  }

  @override
  String offlineDownloadExercisesSubtitleUpdates(int count, int pending) {
    return '$count ejercicios · $pending actualizaciones disponibles';
  }

  @override
  String offlineDownloadExercisesDoneIncremental(
      int count, int media, int newExercises, int newMedia) {
    return 'Actualizado: $count ejercicios ($newExercises nuevos), $media con GIF ($newMedia descargados)';
  }

  @override
  String get offlineRecentWorkoutsEmpty =>
      'Sin conexión — conecta para ver tu historial completo. Los entrenos hechos offline aparecerán aquí.';

  @override
  String get trainRecentWorkoutsUnavailable =>
      'No se pudo cargar el historial reciente.';

  @override
  String get offlineSetSavedLocally =>
      'Serie guardada localmente — se subirá al reconectar';

  @override
  String get healthIntegrationTitle => 'Apple Salud / Health Connect';

  @override
  String get healthIntegrationSubtitle =>
      'Importa peso y grasa corporal de los últimos 30 días y, si lo activas, guarda en Health Connect los entrenos que completes en FORGEN.';

  @override
  String get healthIntegrationDisclaimer =>
      'Solo leemos peso y grasa recientes; no pedimos historial antiguo. Los entrenos exportados incluyen ejercicio, calorías activas y distancia. El presupuesto de comida sigue usando solo datos de FORGEN.';

  @override
  String get healthIntegrationConnect => 'Conectar';

  @override
  String get healthIntegrationDisconnect => 'Desconectar';

  @override
  String get healthIntegrationSyncNow => 'Sincronizar métricas';

  @override
  String get healthIntegrationImportWeight => 'Importar peso';

  @override
  String get healthIntegrationImportBodyFat => 'Importar grasa corporal';

  @override
  String get healthIntegrationExportWorkouts => 'Exportar entrenamientos';

  @override
  String get healthIntegrationExportWorkoutsHint =>
      'Guarda las sesiones completadas en Salud para que otras apps las vean.';

  @override
  String get healthIntegrationConnected => 'Conectado';

  @override
  String get healthIntegrationNotConnected => 'No conectado';

  @override
  String healthIntegrationLastSync(String when) {
    return 'Última sync: $when';
  }

  @override
  String get healthIntegrationNeverSynced => 'Aún no se ha sincronizado';

  @override
  String get healthIntegrationHealthConnectMissing =>
      'Instala Health Connect para importar métricas en Android.';

  @override
  String get healthIntegrationInstallHealthConnect => 'Instalar Health Connect';

  @override
  String get healthIntegrationUnsupported =>
      'Disponible solo en iPhone y Android.';

  @override
  String get healthIntegrationPermissionDenied =>
      'Permiso denegado. Actívalo en Ajustes de salud.';

  @override
  String get healthIntegrationSyncFailed => 'No se pudo sincronizar con salud.';

  @override
  String get healthIntegrationImportWeightTitle => 'Nuevo peso en Salud';

  @override
  String get healthIntegrationImportBodyFatTitle =>
      'Nueva grasa corporal en Salud';

  @override
  String healthIntegrationImportConfirm(String value) {
    return '¿Actualizar tu perfil con $value?';
  }

  @override
  String get healthIntegrationImportApply => 'Actualizar perfil';

  @override
  String get healthIntegrationImportDismiss => 'Ahora no';

  @override
  String get healthIntegrationNoUpdates =>
      'No hay métricas nuevas para importar.';

  @override
  String get deleteAccountSectionTitle => 'Zona peligrosa';

  @override
  String get deleteAccountSectionSubtitle =>
      'Elimina permanentemente tu cuenta de FORGEN y todos los datos asociados.';

  @override
  String get deleteAccountTitle => '¿Borrar tu cuenta?';

  @override
  String get deleteAccountWarning =>
      'Se borrarán para siempre tu perfil, entrenos, rutinas, comida y datos sociales. Esta acción no se puede deshacer.';

  @override
  String get deleteAccountContinue => 'Continuar';

  @override
  String get deleteAccountConfirmTitle => '¿Estás completamente seguro?';

  @override
  String get deleteAccountConfirmMessage =>
      'Tus datos se eliminarán de los servidores de FORGEN y no se podrán recuperar.';

  @override
  String get deleteAccountUnderstand =>
      'Entiendo que esta acción es permanente';

  @override
  String get deleteAccountTypeTitle => 'Escribe BORRAR o DELETE';

  @override
  String get deleteAccountTypeMessage =>
      'Para confirmar, escribe BORRAR o DELETE en el campo de abajo.';

  @override
  String get deleteAccountTypeHint => 'Palabra de confirmación';

  @override
  String get deleteAccountPasswordHint =>
      'Introduce tu contraseña para confirmar que eres tú.';

  @override
  String get deleteAccountAction => 'Borrar cuenta';

  @override
  String get deleteAccountSuccess => 'Tu cuenta ha sido eliminada.';

  @override
  String deleteAccountFailed(String message) {
    return 'No se pudo borrar la cuenta: $message';
  }

  @override
  String get dateOfBirthTitle => 'Fecha de nacimiento';

  @override
  String get dateOfBirthHint => 'Selecciona tu fecha de nacimiento';

  @override
  String get dateOfBirthInvalid =>
      'Indica una fecha de nacimiento válida (13–119 años).';

  @override
  String dateOfBirthAgePreview(int age) {
    return 'Tienes $age años';
  }

  @override
  String dateOfBirthSubtitle(String date, int age) {
    return '$date · $age años';
  }

  @override
  String get onboardingOfflineTitle => 'Catálogo offline';

  @override
  String get onboardingOfflineSubtitle =>
      'Descarga ~1100 ejercicios con GIFs para entrenar sin internet. Puedes hacerlo después en Perfil.';

  @override
  String get onboardingOfflineSize => 'Peso estimado: 400–800 MB según tu red';

  @override
  String get onboardingOfflineBenefit1 =>
      'Busca y empieza rutinas sin conexión';

  @override
  String get onboardingOfflineBenefit2 =>
      'GIFs e ilustraciones disponibles al instante';

  @override
  String get onboardingOfflineBenefit3 =>
      'Ideal si viajas o tienes datos limitados';

  @override
  String get onboardingOfflineDownload => 'Descargar ahora';

  @override
  String get onboardingOfflineSkip => 'Ahora no';

  @override
  String get onboardingOfflineDownloading => 'Descargando en segundo plano…';

  @override
  String get onboardingOfflineContinue => 'Continuar';

  @override
  String get onboardingPlanTitle => 'Elige tu plan';

  @override
  String get onboardingPlanSubtitle =>
      'Empieza gratis. Puedes mejorar cuando quieras.';

  @override
  String get onboardingPlanFree => 'Gratuito';

  @override
  String get onboardingPlanFreePrice => '\$0';

  @override
  String get onboardingPlanPerMonth => '/mes';

  @override
  String get onboardingPlanDiscount => 'Oferta de lanzamiento';

  @override
  String get onboardingPlanRecommended => 'Recomendado';

  @override
  String get onboardingPlanSelectFree => 'Empezar gratis';

  @override
  String get onboardingPlanSelectGymrat => 'Elegir Gymrat';

  @override
  String get onboardingPlanSelectGymratPro => 'Elegir Gymrat Pro';

  @override
  String get onboardingPlanBenefitFree1 => '10 rutinas guardadas';

  @override
  String get onboardingPlanBenefitFree2 => '5 mensajes diarios del Coach IA';

  @override
  String get onboardingPlanBenefitFree3 => 'Entrenos, comida y progreso';

  @override
  String get onboardingPlanBenefitGymrat1 => '20 rutinas guardadas';

  @override
  String get onboardingPlanBenefitGymrat2 => '30 mensajes diarios del Coach IA';

  @override
  String get onboardingPlanBenefitGymrat3 => 'IA proactiva al entrenar';

  @override
  String get onboardingPlanBenefitGymrat4 =>
      'Código de barras + color de acento';

  @override
  String get onboardingPlanBenefitGymrat5 => 'Chef IA';

  @override
  String get onboardingPlanBenefitPro1 => '50 rutinas guardadas';

  @override
  String get onboardingPlanBenefitPro2 => 'Coach IA ilimitado';

  @override
  String get onboardingPlanBenefitPro3 =>
      'Foto de comida con IA + código de barras';

  @override
  String get onboardingPlanBenefitPro4 => 'Modo entrenador (alumnos)';

  @override
  String get onboardingPlanBenefitPro5 => 'Asistente de voz Hey Forgen';

  @override
  String get onboardingPlanBenefitPro6 => 'Chef IA';

  @override
  String get onboardingPlanPaidSoon =>
      'El pago in-app llega pronto. Por ahora entras en el plan gratuito; tu elección queda guardada.';

  @override
  String get onboardingPlanPurchaseCancelled =>
      'Sigues en el plan gratuito. Puedes suscribirte cuando quieras en Perfil.';

  @override
  String get onboardingProTrialTitle => '7 días de Gymrat Pro';

  @override
  String get onboardingProTrialNoCharge =>
      'Al terminar los 7 días no se te cobrará nada. Vuelves al plan Gratuito.';

  @override
  String onboardingProTrialWhere(String profile, String section) {
    return 'Siempre podrás adquirir el plan en $profile, sección $section.';
  }

  @override
  String get onboardingProTrialAccept => 'Probar 7 días';

  @override
  String get onboardingProTrialDecline => 'Seguir en gratuito';

  @override
  String get onboardingProTrialFailed =>
      'No se pudo activar la prueba. Inténtalo de nuevo.';

  @override
  String get profileHubPlanTitle => 'Plan';

  @override
  String get profileHubPlanSubtitle =>
      'Suscripción, mejoras y restaurar compras';

  @override
  String get subscriptionCurrentPlan => 'Plan actual';

  @override
  String get subscriptionCourtesy => 'Cortesía';

  @override
  String get subscriptionRestore => 'Restaurar compras';

  @override
  String get subscriptionRestoreSuccess => 'Compras restauradas';

  @override
  String get subscriptionRestoreNone =>
      'No hay compras para restaurar en esta cuenta';

  @override
  String get subscriptionPurchaseFailed =>
      'No se pudo completar la compra. Inténtalo de nuevo.';

  @override
  String get subscriptionPurchaseSuccess => 'Plan actualizado';

  @override
  String get subscriptionNotAvailable =>
      'Las compras in-app no están disponibles en este dispositivo';

  @override
  String get subscriptionUpgradeGymrat => 'Pasar a Gymrat';

  @override
  String get subscriptionUpgradePro => 'Pasar a Gymrat Pro';

  @override
  String get subscriptionSeePlans => 'Ver planes';

  @override
  String get planUpgradeSheetSubtitle =>
      'Compara lo que incluye cada plan. Puedes suscribirte sin salir de esta pantalla.';

  @override
  String get planUpgradeCurrentBadge => 'Tu plan';

  @override
  String get trialEndedTitle => 'Tu Gymrat Pro terminó';

  @override
  String get trialEndedSubtitle =>
      'Volviste al plan gratis. Sigue con Gymrat Pro para no perder el Coach IA ilimitado, la foto de comida con IA y el asistente Hey Forgen.';

  @override
  String trialEndedSubtitleWorkouts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Con Pro completaste $count entrenamientos.',
      one: 'Con Pro completaste 1 entrenamiento.',
    );
    return '$_temp0 Sigue con Gymrat Pro para no perder el Coach IA ilimitado, la foto de comida con IA y el asistente Hey Forgen.';
  }

  @override
  String planUpgradeCoachFree(int limit) {
    return 'Has alcanzado el límite diario de $limit mensajes del Coach IA. Pasa a Gymrat para 30 al día, o a Gymrat Pro para ilimitados.';
  }

  @override
  String planUpgradeCoachGymrat(int limit) {
    return 'Has alcanzado el límite diario de $limit mensajes. Pasa a Gymrat Pro para Coach IA ilimitado.';
  }

  @override
  String planUpgradeRoutinesFree(int limit) {
    return 'Has alcanzado el límite de $limit rutinas. Pasa a Gymrat para guardar 20, o a Gymrat Pro para 50.';
  }

  @override
  String planUpgradeRoutinesGymrat(int limit) {
    return 'Has alcanzado el límite de $limit rutinas. Pasa a Gymrat Pro para guardar hasta 50.';
  }

  @override
  String planUpgradeRoutinesMax(int limit) {
    return 'Has alcanzado el máximo de $limit rutinas de tu plan.';
  }

  @override
  String get subscriptionManageHint =>
      'La suscripción se gestiona en Google Play o App Store. Restaurar recupera un plan ya pagado en este usuario.';

  @override
  String get subscriptionManageHintIos =>
      'La suscripción se compra y gestiona en App Store. Restaurar recupera un plan ya pagado en este Apple ID.';

  @override
  String get subscriptionManageHintAndroid =>
      'La suscripción se compra y gestiona en Google Play. Restaurar recupera un plan ya pagado en esta cuenta.';

  @override
  String get subscriptionManageInStoreIos => 'Gestionar en App Store';

  @override
  String get subscriptionManageInStoreAndroid => 'Gestionar en Google Play';

  @override
  String get subscriptionManageFailed => 'No se pudo abrir la tienda.';

  @override
  String get profileHubTitle => 'Tu espacio';

  @override
  String get profileHubSubtitle =>
      'Todo lo que define cómo entrenas y progresas';

  @override
  String get profileSocialFollow => 'Síguenos';

  @override
  String get profileHubAccount => 'Cuenta';

  @override
  String get profileHubPersonalSubtitle => 'Nombre, edad, género e idioma';

  @override
  String get profileHubBodySubtitle => 'Peso, medidas e integraciones de salud';

  @override
  String get profileHubGoalsTitle => 'Objetivos';

  @override
  String get profileHubGoalsSubtitle =>
      'Meta fitness, experiencia y actividad diaria';

  @override
  String get profileHubNutritionTitle => 'Nutrición';

  @override
  String get profileHubNutritionSubtitle =>
      'Presupuesto calórico y de agua diarios';

  @override
  String get profileNutritionCaloriesTitle => 'Presupuesto calórico';

  @override
  String get profileNutritionCaloriesSubtitle =>
      'Ajusta tu meta diaria de calorías';

  @override
  String get profileNutritionWaterTitle => 'Presupuesto de agua';

  @override
  String get profileNutritionWaterSubtitle => 'Ajusta tu meta diaria de agua';

  @override
  String profileNutritionWaterCurrent(String amount) {
    return 'Meta actual: $amount';
  }

  @override
  String profileNutritionWaterSuggested(String amount) {
    return 'Sugerida: $amount';
  }

  @override
  String get waterBudgetEditorTitle => 'Meta diaria de agua';

  @override
  String get waterBudgetEditorSubtitle =>
      'El valor predeterminado es la sugerencia de FORGEN según tus métricas. Puedes cambiarla cuando quieras.';

  @override
  String get waterBudgetSuggestedLabel => 'Sugerencia de la app';

  @override
  String get waterBudgetYourGoalLabel => 'Tu meta';

  @override
  String get waterBudgetSliderTitle => 'Ajustar meta';

  @override
  String get waterBudgetResetRecommended => 'Usar meta recomendada';

  @override
  String get waterBudgetSave => 'Guardar meta de agua';

  @override
  String get waterGoalWarnTooLow =>
      'Esta cantidad parece baja para tus métricas. Una hidratación insuficiente puede afectar energía y recuperación.';

  @override
  String get waterGoalWarnTooHigh =>
      'Esta cantidad parece alta para tus métricas. Beber mucho más de lo necesario no suele aportar beneficios.';

  @override
  String get profileHubTrainingSubtitle =>
      'Modos Hyrox/Runner, entrenador y descanso';

  @override
  String get profileHubPreferencesSubtitle =>
      'IA proactiva, Coach y color de acento';

  @override
  String get profileHubAppearanceTitle => 'Apariencia e IA';

  @override
  String get profileHubAppearanceSubtitle =>
      'IA proactiva y color de acento de la app';

  @override
  String get tutorialsTitle => 'Tutoriales';

  @override
  String get tutorialsSubtitle => 'Aprende a usar FORGEN paso a paso';

  @override
  String get tutorialsHubSubtitle =>
      'Tours básicos y avanzados de Entrenar, Comida y Progreso';

  @override
  String get tutorialStart => 'Empezar';

  @override
  String get tutorialReplay => 'Repetir';

  @override
  String get tutorialFinish => 'Listo';

  @override
  String get tutorialDone => 'Hecho';

  @override
  String get tutorialTrainTitle => 'Entrenar';

  @override
  String get tutorialTrainSubtitle =>
      'Empieza una sesión y encuentra tus rutinas';

  @override
  String get tutorialTrainNavTitle => 'Aquí se entrena';

  @override
  String get tutorialTrainNavBody =>
      'La pestaña Entrenar es el punto de partida de cada sesión.';

  @override
  String get tutorialTrainStartTitle => 'Empieza el entreno';

  @override
  String get tutorialTrainStartBody =>
      'Pulsa aquí para elegir una rutina o continuar una sesión en curso.';

  @override
  String get tutorialTrainRoutinesTitle => 'Tus rutinas';

  @override
  String get tutorialTrainRoutinesBody =>
      'En Rutinas creas, editas y unes ejercicios en superseries o circuitos.';

  @override
  String get tutorialFoodTitle => 'Comida';

  @override
  String get tutorialFoodSubtitle =>
      'Presupuesto del día y cómo registrar comidas';

  @override
  String get tutorialFoodNavTitle => 'Tu diario';

  @override
  String get tutorialFoodNavBody =>
      'En Comida ves calorías, macros y el registro del día.';

  @override
  String get tutorialFoodBudgetTitle => 'Presupuesto diario';

  @override
  String get tutorialFoodBudgetBody =>
      'Este número es lo que te queda (o el excedente) según tu meta.';

  @override
  String get tutorialFoodAddTitle => 'Añade una comida';

  @override
  String get tutorialFoodAddBody =>
      'El + de cada comida abre búsqueda, foto, código de barras o Quick add.';

  @override
  String get tutorialProgressTitle => 'Progreso';

  @override
  String get tutorialProgressSubtitle =>
      'XP, racha y récords de tu entrenamiento';

  @override
  String get tutorialProgressNavTitle => 'Tu evolución';

  @override
  String get tutorialProgressNavBody =>
      'Progreso resume el trabajo de las últimas semanas.';

  @override
  String get tutorialProgressHeroTitle => 'Nivel y XP';

  @override
  String get tutorialProgressHeroBody =>
      'Cada entreno suma XP. El distintivo cambia al subir de nivel.';

  @override
  String get tutorialProgressStatsTitle => 'Números del mes';

  @override
  String get tutorialProgressStatsBody =>
      'Entrenamientos, volumen y récords del mes, más tu racha semanal.';

  @override
  String get tutorialsAdvancedTitle => 'Avanzado';

  @override
  String get tutorialsAdvancedSubtitle =>
      'Rutinas, rutina inteligente, superseries, el entreno en vivo, cómo registrar comidas y el programa de referidos';

  @override
  String get tutorialReferralsTitle => 'Programa de referidos';

  @override
  String get tutorialReferralsSubtitle =>
      'Comparte tu código y consigue Gymrat o Gymrat Pro';

  @override
  String get tutorialReferralsEntryTitle => 'Está en tu perfil';

  @override
  String get tutorialReferralsEntryBody =>
      'Entra en Referidos para ver tu código, cuántos invitados siguen activos y si el plan de referidos está vigente.';

  @override
  String get tutorialReferralsCodeTitle => 'Tu código';

  @override
  String get tutorialReferralsCodeBody =>
      'Compártelo con quien quieras invitar. Esa persona lo escribe al crear su cuenta. Tócalo para copiarlo.';

  @override
  String get tutorialReferralsProgressTitle => 'Los que cuentan';

  @override
  String get tutorialReferralsProgressBody =>
      'Con 3 referidos activos tienes Gymrat. Con 5, Gymrat Pro. La barra se llena hasta 5.';

  @override
  String get tutorialReferralsRulesTitle => 'Cuándo siguen activos';

  @override
  String get tutorialReferralsRulesBody =>
      'La primera semana en la app siempre cuenta. Desde la segunda, necesitan al menos 2 entrenos en la semana anterior, de lunes a domingo. Si bajas de 3 o de 5, el plan baja o se quita. Una compra en la tienda no cambia.';

  @override
  String get tutorialReferralsListTitle => 'Cada invitado';

  @override
  String get tutorialReferralsListBody =>
      'Activo suma para el plan. Inactivo ya usó tu código, pero esta semana no cumple los entrenos.';

  @override
  String get tutorialRoutinesTitle => 'Crear una rutina';

  @override
  String get tutorialRoutinesSubtitle =>
      'Nómbrala, añade ejercicios y guárdala';

  @override
  String get tutorialRoutinesTabTitle => 'Tu biblioteca de rutinas';

  @override
  String get tutorialRoutinesTabBody =>
      'Aquí viven las rutinas. Ábrela para editarla o crea una nueva.';

  @override
  String get tutorialRoutinesCreateTitle => 'Nueva rutina';

  @override
  String get tutorialRoutinesCreateBody =>
      'El + abre el editor en blanco para armar la sesión tú.';

  @override
  String get tutorialRoutinesAiTitle => 'Generar con Coach';

  @override
  String get tutorialRoutinesAiBody =>
      'Si no quieres partir de cero, la IA propone una rutina según músculos y duración.';

  @override
  String get tutorialRoutinesNameTitle => 'Ponle un nombre';

  @override
  String get tutorialRoutinesNameBody =>
      'Un nombre claro (Push A, Piernas, Hyrox…) ayuda a elegirla el día del entreno.';

  @override
  String get tutorialRoutinesAddTitle => 'Añade ejercicios';

  @override
  String get tutorialRoutinesAddBody =>
      'Busca en el catálogo. En cada uno defines series, reps y descanso.';

  @override
  String get tutorialRoutinesSaveTitle => 'Guarda la rutina';

  @override
  String get tutorialRoutinesSaveBody =>
      'Cuando esté lista, pulsa Guardar. Luego aparece en esta pestaña para lanzar el entreno.';

  @override
  String get tutorialSmartRoutineTitle => 'Rutina inteligente';

  @override
  String get tutorialSmartRoutineSubtitle =>
      'Elige músculos y deja que la app arme la sesión';

  @override
  String get tutorialSmartRoutineTabTitle => 'Entra en Rutinas';

  @override
  String get tutorialSmartRoutineTabBody =>
      'La rutina inteligente está en esta pestaña, junto a crear una rutina a mano.';

  @override
  String get tutorialSmartRoutineButtonTitle => 'Abre Rutina inteligente';

  @override
  String get tutorialSmartRoutineButtonBody =>
      'Arma la sesión con los músculos que marques. Primero usa lo que ya entrenaste y, si falta, los básicos del gym.';

  @override
  String get tutorialSmartRoutineMusclesTitle => 'Marca músculos concretos';

  @override
  String get tutorialSmartRoutineMusclesBody =>
      'Puedes ser específico: pecho superior, dorsales o deltoides lateral. El orden en que los tocas reparte los ejercicios.';

  @override
  String get tutorialSmartRoutineGenerateTitle => 'Genera y revisa';

  @override
  String get tutorialSmartRoutineGenerateBody =>
      'Generar propone la rutina. En la vista previa puedes cambiar un ejercicio por otro del mismo músculo y luego guardarla.';

  @override
  String get tutorialSupersetTitle => 'Superseries y circuitos';

  @override
  String get tutorialSupersetSubtitle => 'Une ejercicios y define las rondas';

  @override
  String get tutorialSupersetTabTitle => 'Dentro de una rutina';

  @override
  String get tutorialSupersetTabBody =>
      'Las superseries se arman en el editor de la rutina, no durante el entreno.';

  @override
  String get tutorialSupersetCreateTitle => 'Abre el editor';

  @override
  String get tutorialSupersetCreateBody =>
      'Crea o edita una rutina. Ahora verás cómo agrupar ejercicios.';

  @override
  String get tutorialSupersetJoinTitle => 'Une con el de abajo';

  @override
  String get tutorialSupersetJoinBody =>
      'Eso agrupa dos ejercicios en una superserie: se hacen seguidos y el descanso va al terminar el par.';

  @override
  String get tutorialSupersetKindTitle => 'Superserie o circuito';

  @override
  String get tutorialSupersetKindBody =>
      'Dos ejercicios son superserie. Si unes un tercero, se convierte en circuito.';

  @override
  String get tutorialSupersetRoundsTitle => 'Rondas del grupo';

  @override
  String get tutorialSupersetRoundsBody =>
      'Las rondas son las vueltas al grupo. El descanso va al terminar cada ronda, no entre ejercicios.';

  @override
  String get tutorialFoodLogTitle => 'Registrar y editar comidas';

  @override
  String get tutorialFoodLogSubtitle =>
      'Cambia el día, edita el presupuesto y ajusta un alimento antes de guardar';

  @override
  String get tutorialFoodLogWeekTitle => 'Cambia de día';

  @override
  String get tutorialFoodLogWeekBody =>
      'La tira de la semana abre otro día del diario. No puedes adelantar al futuro.';

  @override
  String get tutorialFoodLogBudgetTitle => 'Editar la meta';

  @override
  String get tutorialFoodLogBudgetBody =>
      'Aquí cambias el presupuesto calórico del día y cómo se reparte entre comidas.';

  @override
  String get tutorialFoodLogAddTitle => 'Añadir a una comida';

  @override
  String get tutorialFoodLogAddBody =>
      'El + de desayuno, comida, cena o snack abre el registro de ese bloque.';

  @override
  String get tutorialFoodLogSearchTitle => 'Busca el alimento';

  @override
  String get tutorialFoodLogSearchBody =>
      'Escribe el nombre. Al elegirlo, la siguiente pantalla deja cambiar gramos, nombre y macros antes de guardar.';

  @override
  String get tutorialFoodLogModesTitle => 'Otras formas de registrar';

  @override
  String get tutorialFoodLogModesBody =>
      'Rápido describe el plato con IA. Foto y código de barras están en planes de pago. Manual es por macros.';

  @override
  String get tutorialMealPlannerTitle => 'Menú 7 días y Chef IA';

  @override
  String get tutorialMealPlannerSubtitle =>
      'Arma la semana, la lista del súper y un plato con lo que ya tienes';

  @override
  String get tutorialMealPlannerEntryTitle => 'Abre el menú y el chef';

  @override
  String get tutorialMealPlannerEntryBody =>
      'Este botón entra al plan de 7 días y al chef que cocina con lo que hay en tu despensa.';

  @override
  String get tutorialMealPlannerTabsTitle => 'Dos modos';

  @override
  String get tutorialMealPlannerTabsBody =>
      'Menú 7 días arma la semana y la lista del súper. Chef con mi despensa improvisa un plato con lo que ya tienes.';

  @override
  String get tutorialMealPlannerTargetTitle => 'Usa tu meta de hoy';

  @override
  String get tutorialMealPlannerTargetBody =>
      'El menú se calcula con tus calorías y tu proteína. Si cambias la meta en Comida, el siguiente menú sale con esos números.';

  @override
  String get tutorialMealPlannerPrefsTitle => 'Gustos y restricciones';

  @override
  String get tutorialMealPlannerPrefsBody =>
      'Es opcional. Puedes pedir sin lactosa, económico, comida casera o sin pescado. Si lo dejas vacío, propone un menú general.';

  @override
  String get tutorialMealPlannerGenerateTitle => 'Genera la semana';

  @override
  String get tutorialMealPlannerGenerateBody =>
      'Crea 7 días de comidas y la lista del súper. No las anota solas en el diario. Si ya tienes un menú, este botón lo reemplaza. En el plan gratis hace falta tu propia clave de IA.';

  @override
  String get tutorialMealPlannerDayTitle => 'Los días y sus comidas';

  @override
  String get tutorialMealPlannerDayBody =>
      'Cada día lista sus platos con calorías y proteína. Si todavía no generaste el tuyo, ves un ejemplo con el mismo formato.';

  @override
  String get tutorialMealPlannerRecipeTitle => 'Ver la receta';

  @override
  String get tutorialMealPlannerRecipeBody =>
      'Ver detalles abre ingredientes y pasos. La primera vez los pide a la IA y después quedan guardados en ese menú.';

  @override
  String get tutorialMealPlannerLogTitle => 'Registrar en el día';

  @override
  String get tutorialMealPlannerLogBody =>
      'El + anota ese plato en el diario de hoy, en el desayuno, la comida, la cena o el snack que le corresponde.';

  @override
  String get tutorialMealPlannerShoppingTitle => 'Lista del súper';

  @override
  String get tutorialMealPlannerShoppingBody =>
      'Agrupa lo que hay que comprar. Márcalo mientras armas el súper. Esas marcas se borran al salir o al regenerar el menú.';

  @override
  String get tutorialMealPlannerChefTitle => 'Chef con tu despensa';

  @override
  String get tutorialMealPlannerChefBody =>
      'Úsalo cuando no quieres la semana completa, sino un plato con lo que ya tienes en el refri o la alacena.';

  @override
  String get tutorialMealPlannerPantryTitle => 'Escribe lo que tienes';

  @override
  String get tutorialMealPlannerPantryBody =>
      'Lista ingredientes sueltos: atún, huevos, tortillas, aguacate. Mientras más concreto, mejor sale la receta.';

  @override
  String get tutorialMealPlannerCookTitle => 'Crea la receta';

  @override
  String get tutorialMealPlannerCookBody =>
      'Propone un plato que cabe en las calorías que te faltan hoy y apunta a una buena porción de proteína.';

  @override
  String get tutorialMealPlannerSaveTitle => 'Guárdalo en el diario';

  @override
  String get tutorialMealPlannerSaveBody =>
      'Registrar este plato hoy lo anota como comida. Puedes volver a pedirle al chef cuando cambien los ingredientes.';

  @override
  String get tutorialWorkoutSessionTitle => 'Durante el entreno';

  @override
  String get tutorialWorkoutSessionSubtitle =>
      'Empieza desde una rutina y edita la sesión';

  @override
  String get tutorialWorkoutSessionNeedsRoutine =>
      'Crea al menos una rutina con ejercicios antes de este tutorial';

  @override
  String get tutorialWorkoutSessionStartTitle => 'Empieza desde una rutina';

  @override
  String get tutorialWorkoutSessionStartBody =>
      'Desde aquí eliges una rutina ya creada y lanzas el entreno. Si no hay uno en curso, abrimos una sesión de práctica y la cancelamos al terminar el tutorial.';

  @override
  String get tutorialWorkoutSessionAddTitle => 'Añade ejercicios';

  @override
  String get tutorialWorkoutSessionAddBody =>
      'Si en el momento quieres algo que no estaba en la rutina, añádelo aquí. No cambia la rutina guardada.';

  @override
  String get tutorialWorkoutSessionSwapTitle => 'Intercambia un ejercicio';

  @override
  String get tutorialWorkoutSessionSwapBody =>
      'El menú ⋯ permite cambiarlo por uno similar o quitarlo. Solo afecta a este entreno.';

  @override
  String get tutorialWorkoutSessionReorderTitle => 'Cambia el orden';

  @override
  String get tutorialWorkoutSessionReorderBody =>
      'Arrastra el asa para reordenar. El orden de esta sesión no modifica la rutina.';

  @override
  String get tutorialWorkoutSessionRestTitle => 'Tiempo de descanso';

  @override
  String get tutorialWorkoutSessionRestBody =>
      'Aquí eliges cuánto descansar entre series. El temporizador arranca al completar una serie.';

  @override
  String get tutorialWorkoutSessionAddSetTitle => 'Añade series';

  @override
  String get tutorialWorkoutSessionAddSetBody =>
      'Si necesitas una serie extra, pulsa aquí. Las series de más solo valen para este entreno.';

  @override
  String get tutorialWorkoutSessionRemoveSetTitle => 'Quita una serie';

  @override
  String get tutorialWorkoutSessionRemoveSetBody =>
      'Desliza la serie hacia la izquierda para eliminarla si te pasaste o no la vas a hacer.';

  @override
  String get tutorialSetTypeStartTitle => 'Abre el entreno';

  @override
  String get tutorialSetTypeStartBody =>
      'Desde aquí se lanza la sesión. Si no hay un entreno en curso, abrimos uno de práctica con una rutina tuya y lo cancelamos al terminar.';

  @override
  String get tutorialSetWarmupTitle => 'Series de aproximación';

  @override
  String get tutorialSetWarmupSubtitle =>
      'Prepara el músculo antes del peso de trabajo';

  @override
  String get tutorialSetWarmupBadgeTitle => 'El círculo con W';

  @override
  String get tutorialSetWarmupBadgeBody =>
      'Toca el círculo de la serie hasta que muestre W. También puedes usar + Series de aproximación para insertar dos series más ligeras delante. Si las marcas hechas, entran al volumen. No cuentan para el rango ni para las series de la semana.';

  @override
  String get tutorialSetDropsetTitle => 'Dropsets';

  @override
  String get tutorialSetDropsetSubtitle =>
      'Cada bajada de peso va en su propia serie';

  @override
  String get tutorialSetDropsetBadgeTitle => 'El círculo con D';

  @override
  String get tutorialSetDropsetBadgeBody =>
      'Toca el círculo hasta que muestre D. Anota cada bajada con el peso y las repeticiones que hiciste. Cuenta en el volumen. La app no baja el peso sola.';

  @override
  String get tutorialSetFailureTitle => 'Series al fallo';

  @override
  String get tutorialSetFailureSubtitle =>
      'Cuando no sale ni una repetición más';

  @override
  String get tutorialSetFailureBadgeTitle => 'El círculo con F';

  @override
  String get tutorialSetFailureBadgeBody =>
      'Toca el círculo hasta que muestre F y márcala hecha. No pide repeticiones en reserva: queda en 0. Cuenta en el volumen y la recuperación la trata como la serie más exigente.';

  @override
  String get tutorialWorkoutDemoName => 'Entreno de práctica';

  @override
  String tutorialPendingNudgeLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tutoriales pendientes',
      one: '1 tutorial pendiente',
    );
    return '$_temp0';
  }

  @override
  String get tutorialPendingNudgeSheetTitle => 'Tutoriales pendientes';

  @override
  String get tutorialPendingNudgeSheetBody =>
      'Puedes marcarlos todos como hechos o te recordamos este aviso mañana.';

  @override
  String get tutorialPendingNudgeMarkAll =>
      'Marcar todos los tutoriales como terminados';

  @override
  String get tutorialPendingNudgeRemindLater => 'Recordarme más tarde';

  @override
  String get profileHubOfflineSubtitle => 'Catálogo de ejercicios sin conexión';

  @override
  String get profileHubAccountSubtitle =>
      'Alumnos, seguridad y eliminar cuenta';

  @override
  String get profileHubStudents => 'Mis alumnos';

  @override
  String get profileHubStudentsSubtitle => 'Gestiona tu roster de atletas';

  @override
  String get emptyRoutinesTitle => 'Tu biblioteca está vacía';

  @override
  String get emptyRoutinesSubtitle =>
      'Crea tu primera rutina o genera una con el Coach IA.';

  @override
  String get emptyRoutinesAction => 'Crear rutina';

  @override
  String get emptyWorkoutsTitle => 'Aún no hay entrenos';

  @override
  String get emptyWorkoutsSubtitle =>
      'Cuando completes una sesión, aparecerá aquí tu historial.';

  @override
  String get emptyFeedTitle => 'El feed está en silencio';

  @override
  String get emptyFeedSubtitle =>
      'Entrena, comparte un PR o añade amigos para ver actividad.';

  @override
  String get coachWelcomeTitle => 'Tu coach personal';

  @override
  String get coachWelcomeSubtitle =>
      'Pregunta por rutinas, nutrición o técnica. Empieza con una sugerencia.';

  @override
  String get progressRecordsSection => 'Récords personales';

  @override
  String get progressOverviewSection => 'Resumen';

  @override
  String get feedReactAction => 'Reaccionar';

  @override
  String get feedCommentAction => 'Comentar';

  @override
  String get feedEmptyCreatePost => 'Crear publicación';

  @override
  String get feedEmptyFindFriends => 'Buscar amigos';

  @override
  String get friendStatusAdd => 'Añadir';

  @override
  String get friendStatusPending => 'Pendiente';

  @override
  String get friendStatusFriends => 'Amigos';

  @override
  String get leaderboardFilterScope => 'Alcance';

  @override
  String get leaderboardFilterPeriod => 'Período';

  @override
  String get leaderboardFilterMetric => 'Métrica';

  @override
  String get socialHeroInvite => 'Invitar amigo';

  @override
  String get feedComposePhoto => 'Foto';

  @override
  String get feedComposeCamera => 'Cámara';

  @override
  String get feedComposePr => 'Récord';

  @override
  String get profileHubReferralsTitle => 'Referidos';

  @override
  String get profileHubReferralsSubtitle =>
      'Tu código, amigos invitados y planes gratis';

  @override
  String get referralYourCode => 'Tu código';

  @override
  String get referralCodeCopied => 'Código copiado';

  @override
  String get referralProgressTitle => 'Referidos activos';

  @override
  String referralProgressSubtitle(int active, int needed) {
    return '$active de $needed activos · Gymrat a los 3, Pro a los 5';
  }

  @override
  String get referralConditionsTitle => 'Condiciones';

  @override
  String get referralConditionsBody =>
      'Un referido cuenta como activo durante su primera semana en la app. A partir de la segunda, necesita al menos 2 entrenos completados en la semana anterior (lunes a domingo). Con 3 referidos activos tienes Gymrat gratis; con 5, Gymrat Pro. Si bajas de esos números, el plan de referidos se ajusta o se pierde. Una compra en la tienda no se toca.';

  @override
  String get referralListTitle => 'Tus referidos';

  @override
  String get referralListEmpty =>
      'Aún no has invitado a nadie. Comparte tu código.';

  @override
  String get referralStatusActive => 'Activo';

  @override
  String get referralStatusInactive => 'Inactivo';

  @override
  String get subscriptionReferral => 'Referidos';

  @override
  String get onboardingDiscoveryTitle => '¿Cómo te enteraste de FORGEN?';

  @override
  String get onboardingDiscoverySubtitle =>
      'Elige una opción. Nos ayuda a saber qué está funcionando.';

  @override
  String get onboardingDiscoveryRequired =>
      'Elige cómo te enteraste de FORGEN.';

  @override
  String get onboardingDiscoveryReferral => 'Referido';

  @override
  String get onboardingDiscoveryTiktok => 'TikTok';

  @override
  String get onboardingDiscoveryFacebook => 'Facebook';

  @override
  String get onboardingDiscoveryInstagram => 'Instagram';

  @override
  String get onboardingDiscoveryOther => 'Otro';

  @override
  String get onboardingReferralTitle => '¿Te refirió un amigo?';

  @override
  String get onboardingReferralSubtitle =>
      'Si tienes su código, escríbelo aquí. Es opcional y no se mostrará en tu perfil.';

  @override
  String get onboardingReferralHint => '482KMT';

  @override
  String get onboardingReferralSkip => 'Continuar sin código';

  @override
  String get onboardingReferralInvalid =>
      'Ese código no tiene el formato correcto.';

  @override
  String get onboardingReferralNotFound => 'No encontramos ese código.';

  @override
  String get onboardingReferralSelf => 'No puedes usar tu propio código.';

  @override
  String get onboardingReferralFailed =>
      'No se pudo guardar el código. Inténtalo de nuevo.';

  @override
  String get notificationCenterTitle => 'Notificaciones';

  @override
  String get notificationCenterSubtitle =>
      'Llegan al celular. Vienen activadas.';

  @override
  String get profileHubNotificationsSubtitle =>
      'Descanso, amistades y actividad social';

  @override
  String get notificationRestTitle => 'Fin del descanso';

  @override
  String get notificationRestSubtitle =>
      'Aviso cuando termina el tiempo entre series.';

  @override
  String get notificationFriendRequestsTitle => 'Solicitudes de amistad';

  @override
  String get notificationFriendRequestsSubtitle =>
      'Cuando alguien quiere agregarte.';

  @override
  String get notificationCommentsTitle => 'Comentarios y reacciones';

  @override
  String get notificationCommentsSubtitle =>
      'Cuando responden o reaccionan a una publicación.';

  @override
  String get notificationRoutinesTitle => 'Rutinas y alumnos';

  @override
  String get notificationRoutinesSubtitle =>
      'Rutinas compartidas y solicitudes de entrenador.';

  @override
  String get notificationFriendActivityTitle => 'Actividad de amigos';

  @override
  String get notificationFriendActivitySubtitle =>
      'Entrenamientos, publicaciones, niveles y récords.';

  @override
  String get feedComposerPrompt => '¿Qué entrenaste hoy?';

  @override
  String get feedComposerLockedSubtitle =>
      'Tus entrenos y logros se comparten solos';

  @override
  String get feedPlanBadge => 'Gymrat';

  @override
  String get feedFilterAll => 'Todo';

  @override
  String get feedFilterWorkouts => 'Entrenos';

  @override
  String get feedFilterAchievements => 'Logros';

  @override
  String get feedFilterPosts => 'Publicaciones';

  @override
  String get feedFilterEmpty => 'Nada por aquí esta semana.';

  @override
  String get feedWorkoutModeGym => 'Entreno';

  @override
  String get feedWorkoutModeRun => 'Carrera';

  @override
  String get feedWorkoutModeHyrox => 'Hyrox';

  @override
  String get feedStatExercises => 'Ejercicios';

  @override
  String get feedStatSets => 'Series';

  @override
  String get feedStatPace => 'Ritmo';

  @override
  String get feedAchievementMilestone => 'Nueva medalla';

  @override
  String get feedAchievementLevelUp => 'Subió de nivel';

  @override
  String get feedAchievementLevelUpSelf => 'Subiste de nivel';

  @override
  String get feedAchievementPr => 'Nuevo récord';

  @override
  String get feedSeeMore => 'ver más';

  @override
  String get feedSeeLess => 'ver menos';

  @override
  String get feedRoutineLabel => 'Rutina';

  @override
  String get feedRoutineView => 'Ver rutina';

  @override
  String feedRoutineByAuthor(String name) {
    return 'Rutina de $name';
  }

  @override
  String feedRoutineMore(int count) {
    return '+$count más';
  }

  @override
  String get feedRoutineSave => 'Guardar en mis rutinas';

  @override
  String get feedRoutineOwnHint =>
      'Así la ven tus amigos. Pueden guardarla en sus rutinas.';

  @override
  String get feedPostMenuTooltip => 'Opciones';

  @override
  String get feedComposeHintRich =>
      'Cuenta cómo te fue, comparte una rutina o presume tu récord…';

  @override
  String get feedComposeEmptyRich =>
      'Escribe algo o añade fotos, una rutina o un récord';

  @override
  String get feedComposeRoutine => 'Rutina';

  @override
  String feedComposePhotosLimit(int max) {
    return 'Máximo $max fotos por publicación';
  }

  @override
  String get feedComposePickRoutine => 'Elige una rutina';

  @override
  String get feedComposeNoRoutines => 'Aún no tienes rutinas guardadas';

  @override
  String get feedComposePickPr => 'Elige un récord';

  @override
  String get feedComposeAudience => 'Lo verán tus amigos durante 7 días';

  @override
  String get feedComposeDiscardTitle => '¿Descartar publicación?';

  @override
  String get feedComposeDiscardBody =>
      'Se perderán el texto y las fotos que elegiste.';

  @override
  String get feedComposeDiscard => 'Descartar';

  @override
  String get feedComposeKeepEditing => 'Seguir editando';

  @override
  String get feedComposeRemove => 'Quitar';

  @override
  String get feedPlanGateTitle => 'Publica en el feed con Gymrat';

  @override
  String get feedPlanGateSubtitle =>
      'Con Gymrat o Gymrat Pro compartes fotos, rutinas y récords con tus amigos. Tus entrenos y logros se publican solos en cualquier plan.';

  @override
  String get feedPlanRequired =>
      'Publicar en el feed es para Gymrat y Gymrat Pro.';

  @override
  String get routinePostToFeed => 'Publicar en el feed';

  @override
  String get feedLoadFailed => 'No se pudo cargar el feed';

  @override
  String get feedRetry => 'Reintentar';

  @override
  String get trainingPlanTitle => 'Crear plan semanal';

  @override
  String get trainingPlanGroupName => 'Plan semanal';

  @override
  String get trainingPlanButtonSubtitle =>
      'Días, tiempo, prioridad y equipo: te armamos una rutina por día';

  @override
  String get trainingDaysTitle => '¿Cuántos días a la semana vas a entrenar?';

  @override
  String get trainingDaysSubtitle =>
      'Armamos una rutina para cada día de entrenamiento.';

  @override
  String trainingDaysOption(int count) {
    return '$count días';
  }

  @override
  String get trainingDaysSplit2 => 'Cuerpo completo en las dos sesiones';

  @override
  String get trainingDaysSplit3 =>
      'Cuerpo completo, o torso y pierna según tu prioridad';

  @override
  String get trainingDaysSplit4 => 'Tren superior y tren inferior, dos veces';

  @override
  String get trainingDaysSplit5 => 'Torso, pierna y días de empuje y tirón';

  @override
  String get trainingDaysSplit6 =>
      'Empuje, tirón y pierna, dos veces por semana';

  @override
  String get trainingDaysRecommended => 'Recomendado';

  @override
  String get trainingFocusTitle => '¿Qué quieres mejorar primero?';

  @override
  String get trainingFocusSubtitle =>
      'Esa zona recibe más volumen, sin descuidar el resto del cuerpo.';

  @override
  String get trainingFocusSpecific => 'O un músculo en específico';

  @override
  String get trainingFocusBodyHint => 'También puedes tocar el maniquí';

  @override
  String get trainingEquipmentTitle => '¿Con qué equipo cuentas?';

  @override
  String get trainingEquipmentSubtitle =>
      'Usamos los ejercicios más comunes que puedes hacer con tu equipo.';

  @override
  String get trainingEquipmentCustomHint =>
      'Marca lo que tienes. Tu peso corporal siempre cuenta.';

  @override
  String get trainingPlanSelectDays => 'Elige cuántos días vas a entrenar.';

  @override
  String get trainingPlanSelectFocus => 'Elige qué quieres priorizar.';

  @override
  String get trainingPlanSelectEquipment => 'Elige el equipo que tienes.';

  @override
  String get trainingPlanSeePlan => 'Ver mi plan';

  @override
  String trainingPlanPreviewTitle(int count) {
    return 'Tu plan de $count días';
  }

  @override
  String get trainingPlanPreviewSubtitle =>
      'Al guardarlo se crean rutinas nuevas. El plan anterior se queda.';

  @override
  String get trainingPlanGroupNameLabel => 'Nombre del grupo';

  @override
  String get trainingPlanGroupNameHint =>
      'Así se agrupan las rutinas de este plan. Puedes cambiarlo.';

  @override
  String trainingPlanSave(int count) {
    return 'Guardar $count rutinas';
  }

  @override
  String trainingPlanSaved(int count) {
    return 'Listo, guardamos $count rutinas.';
  }

  @override
  String get trainingPlanEmpty =>
      'No encontramos ejercicios con ese equipo. Prueba con otra opción.';

  @override
  String get routineCleanupTitle => 'Haz espacio para tu plan';

  @override
  String routineCleanupBody(int planCount, int used, int limit, int needed) {
    return 'Tu plan trae $planCount rutinas y ya tienes $used de $limit. Elige al menos $needed para borrar.';
  }

  @override
  String routineCleanupSelected(int selected, int needed) {
    return '$selected de $needed elegidas';
  }

  @override
  String get routineCleanupWarning =>
      'Las rutinas borradas no se pueden recuperar.';

  @override
  String get trainingSessionTitle => '¿Cuánto tiempo le dedicas a cada día?';

  @override
  String get trainingSessionSubtitle =>
      'Con eso definimos qué tan largo queda el entreno.';

  @override
  String get trainingSessionOneHourHint =>
      'Hasta 5 ejercicios y 4 series por ejercicio.';

  @override
  String get trainingSessionNinetyHint =>
      'Hasta 7 ejercicios y 4 series por ejercicio.';

  @override
  String get trainingSessionTwoHoursHint =>
      'Hasta 9 ejercicios y 4 series por ejercicio.';

  @override
  String get trainingCardioTitle => '¿Cardio al final?';

  @override
  String trainingCardioHint(int minutes) {
    return '$minutes min al cierre de cada día.';
  }

  @override
  String get trainingPlanSelectSession =>
      'Elige cuánto va a durar cada entreno.';

  @override
  String get trainingPlanSelectCardio => 'Elige si quieres cardio al final.';

  @override
  String routineCleanupConfirm(int count) {
    return 'Borrar $count y guardar';
  }
}
