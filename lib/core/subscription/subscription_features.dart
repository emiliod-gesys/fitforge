import '../../models/profile.dart';

/// Capacidades por plan de suscripción.
extension SubscriptionFeatures on SubscriptionTier {
  /// IA proactiva al iniciar entrenamientos.
  bool get hasProactiveAi => !isFree;

  /// Foto de comida con IA (visión).
  bool get hasFoodPhotoAi => this == SubscriptionTier.gymratPro;

  /// Registro de comida por código de barras.
  bool get hasFoodBarcode => !isFree;

  /// Color de acento personalizable.
  bool get hasCustomAccent => !isFree;

  /// Rutina inteligente a partir de músculos concretos.
  bool get hasSmartRoutine => !isFree;

  /// Menú de 7 días y Chef IA. Gymrat y Gymrat Pro, incluida cortesía o referido vigentes.
  bool get hasMealPlanner => !isFree;

  /// Descripción libre en el buscador de ejercicios. Gymrat y Gymrat Pro.
  bool get hasSmartExerciseSearch => !isFree;

  /// Modo entrenador personal (pestaña Alumnos).
  bool get hasTrainerMode => this == SubscriptionTier.gymratPro;

  /// Asistente de voz con botón flotante. Solo el plan, sin clave propia.
  bool get hasVoiceAssistant => this == SubscriptionTier.gymratPro;

  /// Mensajes diarios del Coach IA con la IA incluida en el plan.
  /// `null` = ilimitado. Free con API propia también se trata como ilimitado.
  int? get coachDailyMessageLimit => switch (this) {
        SubscriptionTier.free => 5,
        SubscriptionTier.gymrat => 30,
        SubscriptionTier.gymratPro => null,
      };

  /// Publicaciones propias en el feed (texto, fotos, rutinas, récords). En
  /// gratis solo se comparten solas la tarjeta del entreno y los logros.
  bool get hasCustomFeedPosts => !isFree;

  /// Rutinas guardadas en la biblioteca del usuario.
  int get maxSavedRoutines => switch (this) {
        SubscriptionTier.free => 10,
        SubscriptionTier.gymrat => 20,
        SubscriptionTier.gymratPro => 50,
      };

  /// Grupos para ordenar la biblioteca de rutinas.
  bool get hasRoutineGroups => !isFree;
}

/// Acceso efectivo según plan + API key propia (BYOK en Free).
extension ProfileSubscriptionAccess on UserProfile {
  /// Key guardada por el usuario (no la embebida de respaldo del plan).
  bool get hasUserOwnedApiKey => aiProvider != AiProvider.none && hasAiKey;

  /// IA proactiva al entrenar (plan de pago o Free con BYOK).
  bool get canUseProactiveAi =>
      subscriptionTier.hasProactiveAi ||
      (subscriptionTier.isFree && hasUserOwnedApiKey);

  /// Foto de comida con visión (Gymrat Pro o Free con BYOK).
  bool get canUseFoodPhotoAi =>
      subscriptionTier.hasFoodPhotoAi ||
      (subscriptionTier.isFree && hasUserOwnedApiKey);

  /// Código de barras (Gymrat / Gymrat Pro).
  bool get canUseFoodBarcode => subscriptionTier.hasFoodBarcode;

  /// Menú de 7 días y Chef IA. La cortesía vencida cuenta como gratis.
  bool get canUseMealPlanner =>
      subscriptionTier.hasMealPlanner && !courtesyHasEnded;

  /// Asistente de voz. No se enciende con clave propia en el plan gratis.
  bool get canUseVoiceAssistant => subscriptionTier.hasVoiceAssistant;

  /// Igual que `create_feed_post` en el servidor: la cortesía vencida cuenta como gratis.
  bool get canCreateFeedPosts =>
      subscriptionTier.hasCustomFeedPosts && !courtesyHasEnded;

  /// Crear grupos y meter rutinas. La cortesía vencida cuenta como gratis.
  bool get canUseRoutineGroups =>
      subscriptionTier.hasRoutineGroups && !courtesyHasEnded;
}
