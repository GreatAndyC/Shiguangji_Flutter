enum UserGoal { loseWeight, maintain, gainWeight }

enum UserGender { male, female }

class UserProfile {
  String nickname;
  UserGender gender;
  double heightCm;
  double weightKg;
  double targetWeightKg;
  DateTime? birthday;
  UserGoal goal;
  int dailyCalorieTarget;
  int dailyWaterTarget;
  int activityLevel;
  double weightChangeSpeed;
  String? supabaseUserId;
  bool hasCompletedOnboarding;

  UserProfile({
    this.nickname = '',
    this.gender = UserGender.male,
    this.heightCm = 170,
    this.weightKg = 65,
    this.targetWeightKg = 60,
    this.birthday,
    this.goal = UserGoal.loseWeight,
    this.dailyCalorieTarget = 2000,
    this.dailyWaterTarget = 2000,
    this.activityLevel = 3,
    this.weightChangeSpeed = 0.5,
    this.supabaseUserId,
    this.hasCompletedOnboarding = false,
  });

  UserProfile copyWith({
    String? nickname,
    UserGender? gender,
    double? heightCm,
    double? weightKg,
    double? targetWeightKg,
    DateTime? birthday,
    bool clearBirthday = false,
    UserGoal? goal,
    int? dailyCalorieTarget,
    int? dailyWaterTarget,
    int? activityLevel,
    double? weightChangeSpeed,
    String? supabaseUserId,
    bool clearSupabaseUserId = false,
    bool? hasCompletedOnboarding,
  }) {
    return UserProfile(
      nickname: nickname ?? this.nickname,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      birthday: clearBirthday ? null : birthday ?? this.birthday,
      goal: goal ?? this.goal,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      dailyWaterTarget: dailyWaterTarget ?? this.dailyWaterTarget,
      activityLevel: activityLevel ?? this.activityLevel,
      weightChangeSpeed: weightChangeSpeed ?? this.weightChangeSpeed,
      supabaseUserId:
          clearSupabaseUserId ? null : supabaseUserId ?? this.supabaseUserId,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }

  Map<String, dynamic> toJson() => {
        'nickname': nickname,
        'gender': gender.index,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'targetWeightKg': targetWeightKg,
        'birthday': birthday?.toIso8601String(),
        'goal': goal.index,
        'dailyCalorieTarget': dailyCalorieTarget,
        'dailyWaterTarget': dailyWaterTarget,
        'activityLevel': activityLevel,
        'weightChangeSpeed': weightChangeSpeed,
        'supabaseUserId': supabaseUserId,
        'hasCompletedOnboarding': hasCompletedOnboarding,
      };

  factory UserProfile.fromJson(Map<dynamic, dynamic> json) => UserProfile(
        nickname: json['nickname'] as String? ?? '',
        gender: UserGender.values[json['gender'] as int? ?? 0],
        heightCm: (json['heightCm'] as num?)?.toDouble() ?? 170,
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 65,
        targetWeightKg: (json['targetWeightKg'] as num?)?.toDouble() ?? 60,
        birthday: json['birthday'] != null
            ? DateTime.parse(json['birthday'] as String)
            : null,
        goal: UserGoal.values[json['goal'] as int? ?? 0],
        dailyCalorieTarget: json['dailyCalorieTarget'] as int? ?? 2000,
        dailyWaterTarget: json['dailyWaterTarget'] as int? ?? 2000,
        activityLevel: json['activityLevel'] as int? ?? 3,
        weightChangeSpeed:
            (json['weightChangeSpeed'] as num?)?.toDouble() ?? 0.5,
        supabaseUserId: json['supabaseUserId'] as String?,
        hasCompletedOnboarding:
            json['hasCompletedOnboarding'] as bool? ?? false,
      );
}
