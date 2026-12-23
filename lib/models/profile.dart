import '../core/theme/app_accent.dart';
import '../core/utils/age_calculator.dart';
import '../core/utils/json_parsing.dart';
import 'exercise_logging.dart';
import 'nutrition_preferences.dart';

enum AiProvider { none, openai, gemini, anthropic }

enum Gender {
  male,
  female,
  nonBinary,
  preferNotToSay;

  static Gender? fromCode(String? value) {
    switch (value) {
      case 'male':
        return Gender.male;
      case 'female':
        return Gender.female;
      case 'non_binary':
        return Gender.nonBinary;
      case 'prefer_not_to_say':
        return Gender.preferNotToSay;
      default:
        return null;
    }
  }

  String get code {
    switch (this) {
      case Gender.male:
        return 'male';
      case Gender.female:
        return 'female';
      case Gender.nonBinary:
        return 'non_binary';
      case Gender.preferNotToSay:
        return 'prefer_not_to_say';
    }
  }
}

enum SubscriptionTier {
  free,
  gymrat,
  gymratPro;

  static SubscriptionTier fromCode(String? value) {
    switch (value) {
      case 'gymrat':
        return SubscriptionTier.gymrat;
      case 'gymrat_pro':
        return SubscriptionTier.gymratPro;
      default:
        return SubscriptionTier.free;
    }
  }

  String get code => switch (this) {
        SubscriptionTier.free => 'free',
        SubscriptionTier.gymrat => 'gymrat',
        SubscriptionTier.gymratPro => 'gymrat_pro',
      };

  bool get isFree => this == SubscriptionTier.free;
}

enum SubscriptionSource {
  none,
  iap,
  courtesy,
  referral;

  static SubscriptionSource fromCode(String? value) {
    return switch (value) {
      'iap' => SubscriptionSource.iap,
      'courtesy' => SubscriptionSource.courtesy,
      'referral' => SubscriptionSource.referral,
      _ => SubscriptionSource.none,
    };
  }

  String? get code => switch (this) {
        SubscriptionSource.none => null,
        SubscriptionSource.iap => 'iap',
        SubscriptionSource.courtesy => 'courtesy',
        SubscriptionSource.referral => 'referral',
      };
}

enum UserType {
  athlete,
  trainer;

  static UserType fromCode(String? value) {
    if (value == 'trainer') return UserType.trainer;
    return UserType.athlete;
  }

  String get code => name;
}

/// Nivel de actividad diaria fuera del entrenamiento (factor TDEE).
enum DailyActivityLevel {
  sedentary,
  moderate,
  high;

  static DailyActivityLevel fromCode(String? value) {
    switch (value) {
      case 'sedentary':
        return DailyActivityLevel.sedentary;
      case 'high':
        return DailyActivityLevel.high;
      default:
        return DailyActivityLevel.moderate;
    }
  }

  String get code => name;

  /// Aproximación sin entrenamientos, para quien no indica sus pasos habituales.
  double get tdeeFactor => switch (this) {
        DailyActivityLevel.sedentary => 1.2,
        DailyActivityLevel.moderate => 1.4,
        DailyActivityLevel.high => 1.6,
      };
}

class UserProfile {
  final String id;
  final String? displayName;
  final String? avatarUrl;
  final String unitSystem;
  final double? bodyWeight;
  final DateTime? dateOfBirth;
  final int? age;
  final Gender? gender;
  final double? heightCm;
  final String preferredLanguage;
  final String? fitnessGoal;
  final String? experienceLevel;
  final DailyActivityLevel activityLevel;

  /// Porcentaje firmado sobre TDEE (-15 = 15% déficit, +8 = superávit). Null = default del objetivo.
  final int? calorieAdjustmentPct;
  final NutritionPreferences nutrition;

  /// Meta diaria de agua en ml. Null = sugerencia automática según métricas.
  final int? waterGoalMl;

  /// Unidad de visualización de agua. false = litros (default), true = oz.
  final bool waterUseFlOz;
  final AiProvider aiProvider;
  final bool hasAiKey;
  final UserType userType;
  final SubscriptionTier subscriptionTier;
  final SubscriptionSource subscriptionSource;
  final String? subscriptionProductId;
  final DateTime? subscriptionExpiresAt;
  final AppAccent accentColor;
  final bool hyroxMode;
  final bool runnerMode;
  final int totalXp;
  final DateTime createdAt;
  final DateTime? onboardingCompletedAt;
  final String? referralCode;

  /// Cómo se enteró de FORGEN: referral, tiktok, facebook, instagram u other.
  final String? acquisitionSource;

  bool get isTrainer => userType == UserType.trainer;
  bool get hasCompletedOnboarding => onboardingCompletedAt != null;
  bool get isCourtesySubscription =>
      subscriptionSource == SubscriptionSource.courtesy;
  bool get isReferralSubscription =>
      subscriptionSource == SubscriptionSource.referral;
  bool get hidesStoreUpgrades =>
      isCourtesySubscription ||
      (isReferralSubscription &&
          subscriptionTier == SubscriptionTier.gymratPro);

  /// Cortesía con fecha: al pasar el día, el plan vuelve a gratis.
  /// Sin fecha, la cortesía sigue activa.
  bool get courtesyHasEnded {
    if (!isCourtesySubscription) return false;
    final expires = subscriptionExpiresAt;
    if (expires == null) return false;
    return !expires.toUtc().isAfter(DateTime.now().toUtc());
  }

  /// Edad efectiva: prioriza fecha de nacimiento.
  int? get effectiveAge {
    if (dateOfBirth != null) {
      return AgeCalculator.yearsFromDateOfBirth(dateOfBirth!);
    }
    return age;
  }

  bool get isMinor => (effectiveAge ?? 18) < 18;

  const UserProfile({
    required this.id,
    this.displayName,
    this.avatarUrl,
    this.unitSystem = 'kg',
    this.bodyWeight,
    this.dateOfBirth,
    this.age,
    this.gender,
    this.heightCm,
    this.preferredLanguage = 'es',
    this.fitnessGoal,
    this.experienceLevel,
    this.activityLevel = DailyActivityLevel.moderate,
    this.calorieAdjustmentPct,
    this.nutrition = const NutritionPreferences(),
    this.waterGoalMl,
    this.waterUseFlOz = false,
    this.aiProvider = AiProvider.none,
    this.hasAiKey = false,
    this.userType = UserType.athlete,
    this.subscriptionTier = SubscriptionTier.free,
    this.subscriptionSource = SubscriptionSource.none,
    this.subscriptionProductId,
    this.subscriptionExpiresAt,
    this.accentColor = AppAccent.defaultAccent,
    this.hyroxMode = false,
    this.runnerMode = false,
    this.totalXp = 0,
    required this.createdAt,
    this.onboardingCompletedAt,
    this.referralCode,
    this.acquisitionSource,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json,
      {bool hasAiKey = false}) {
    final dob = AgeCalculator.tryParseDate(json['date_of_birth'] as String?);
    final storedAge = json['age'] as int?;
    return UserProfile(
      id: json['id'] as String,
      displayName: json['display_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      unitSystem: json['unit_system'] as String? ?? 'kg',
      bodyWeight: (json['body_weight'] as num?)?.toDouble(),
      dateOfBirth: dob,
      age: dob != null ? AgeCalculator.yearsFromDateOfBirth(dob) : storedAge,
      gender: Gender.fromCode(json['gender'] as String?),
      heightCm: (json['height_cm'] as num?)?.toDouble(),
      preferredLanguage: json['preferred_language'] as String? ?? 'es',
      fitnessGoal: json['fitness_goal'] as String?,
      experienceLevel: json['experience_level'] as String?,
      activityLevel:
          DailyActivityLevel.fromCode(json['activity_level'] as String?),
      calorieAdjustmentPct: (json['calorie_adjustment_pct'] as num?)?.toInt(),
      nutrition: NutritionPreferences.fromJson(json),
      waterGoalMl: (json['water_goal_ml'] as num?)?.toInt(),
      waterUseFlOz: parseJsonBool(json['water_use_fl_oz']),
      aiProvider: _parseProvider(json['ai_provider'] as String?),
      hasAiKey: hasAiKey,
      userType: UserType.fromCode(parseJsonString(json['user_type'])),
      subscriptionTier:
          SubscriptionTier.fromCode(parseJsonString(json['subscription_tier'])),
      subscriptionSource: SubscriptionSource.fromCode(
          parseJsonString(json['subscription_source'])),
      subscriptionProductId: parseJsonString(json['subscription_product_id']),
      subscriptionExpiresAt: json['subscription_expires_at'] != null
          ? DateTime.tryParse(json['subscription_expires_at'] as String)
          : null,
      accentColor: AppAccent.fromCode(parseJsonString(json['accent_color'])),
      hyroxMode: json['hyrox_mode'] as bool? ?? false,
      runnerMode: json['runner_mode'] as bool? ?? false,
      totalXp: (json['total_xp'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      onboardingCompletedAt: json['onboarding_completed_at'] != null
          ? DateTime.parse(json['onboarding_completed_at'] as String)
          : null,
      referralCode: parseJsonString(json['referral_code']),
      acquisitionSource: parseJsonString(json['acquisition_source']),
    );
  }

  static AiProvider _parseProvider(String? value) {
    switch (value) {
      case 'openai':
        return AiProvider.openai;
      case 'gemini':
        return AiProvider.gemini;
      case 'anthropic':
        return AiProvider.anthropic;
      default:
        return AiProvider.none;
    }
  }

  Map<String, dynamic> toJson() => {
        'display_name': displayName,
        'avatar_url': avatarUrl,
        'unit_system': unitSystem,
        'body_weight': bodyWeight,
        'date_of_birth': dateOfBirth != null
            ? AgeCalculator.toDateString(dateOfBirth!)
            : null,
        'age': effectiveAge,
        'gender': gender?.code,
        'height_cm': heightCm,
        'preferred_language': preferredLanguage,
        'fitness_goal': fitnessGoal,
        'experience_level': experienceLevel,
        'activity_level': activityLevel.code,
        'calorie_adjustment_pct': calorieAdjustmentPct,
        'water_goal_ml': waterGoalMl,
        'water_use_fl_oz': waterUseFlOz,
        'ai_provider': aiProvider.name == 'none' ? null : aiProvider.name,
        'user_type': userType.code,
        'accent_color': accentColor.name,
      };
}

class BodyMeasurement {
  final String id;
  final String userId;
  final String type;
  final double value;
  final String unit;
  final DateTime measuredAt;

  const BodyMeasurement({
    required this.id,
    required this.userId,
    required this.type,
    required this.value,
    this.unit = 'kg',
    required this.measuredAt,
  });

  factory BodyMeasurement.fromJson(Map<String, dynamic> json) {
    return BodyMeasurement(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: json['type'] as String? ?? 'weight',
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String? ?? 'kg',
      measuredAt: DateTime.parse(json['measured_at'] as String),
    );
  }

  Map<String, dynamic> toJson() => ({
        'type': type,
        'value': value,
        'unit': unit,
        'measured_at': measuredAt.toIso8601String(),
      });
}

class PersonalRecord {
  final String id;
  final String exerciseId;
  final String exerciseName;
  final double? weight;
  final int reps;
  final double? oneRepMax;
  final DateTime achievedAt;
  final PersonalRecordType recordType;
  final int? durationSeconds;
  final double? distanceMeters;
  final double? inclinePercent;
  final int? steps;

  const PersonalRecord({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    this.weight,
    this.reps = 1,
    this.oneRepMax,
    required this.achievedAt,
    this.recordType = PersonalRecordType.strength,
    this.durationSeconds,
    this.distanceMeters,
    this.inclinePercent,
    this.steps,
  });

  bool get isCardio =>
      recordType != PersonalRecordType.strength &&
      recordType != PersonalRecordType.strengthMaxWeight;

  factory PersonalRecord.fromJson(Map<String, dynamic> json) {
    return PersonalRecord(
      id: json['id'] as String,
      exerciseId: json['exercise_id'] as String,
      exerciseName: json['exercise_name'] as String? ?? '',
      weight: (json['weight'] as num?)?.toDouble(),
      reps: json['reps'] as int? ?? 1,
      oneRepMax: (json['one_rep_max'] as num?)?.toDouble(),
      achievedAt: DateTime.parse(json['achieved_at'] as String),
      recordType: PersonalRecordType.fromJson(json['record_type'] as String?),
      durationSeconds: json['duration_seconds'] as int?,
      distanceMeters: (json['distance_meters'] as num?)?.toDouble(),
      inclinePercent: (json['incline_percent'] as num?)?.toDouble(),
      steps: json['steps'] as int?,
    );
  }

  static double calculate1RM(double weight, int reps) {
    if (reps <= 1) return weight;
    return weight * (1 + reps / 30.0);
  }
}
