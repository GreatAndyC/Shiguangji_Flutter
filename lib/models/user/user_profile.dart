/// 用户档案 - 存储用户完整配置信息
class UserProfile {
  final String id;

  // 基本信息
  String gender;
  double height;
  double weight;
  double targetWeight;
  int age;
  String birthday;

  // 健康目标
  String activityLevel;
  String goal;
  int dailyCalorieGoal;

  // 每周体重变化速度 (kg/周)
  double weightChangeSpeed;

  // 账户信息
  String email;
  String token;

  // 注册时间
  final DateTime createdAt;

  // 头像 (Base64 编码)
  String? avatarData;

  UserProfile({
    String? id,
    this.gender = '',
    this.height = 0.0,
    this.weight = 0.0,
    this.targetWeight = 0.0,
    this.age = 0,
    this.birthday = '',
    this.activityLevel = '',
    this.goal = '',
    this.dailyCalorieGoal = 2000,
    this.weightChangeSpeed = 0.5,
    this.email = '',
    this.token = '',
    DateTime? createdAt,
    this.avatarData,
  })  : id = id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  /// 计算 BMR (基础代谢率)
  double get bmr {
    if (gender == '男') {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    }
  }

  /// 计算 TDEE (每日总消耗热量)
  double get tdee {
    double multiplier;
    switch (activityLevel) {
      case '久坐':
        multiplier = 1.2;
        break;
      case '轻度活动':
        multiplier = 1.375;
        break;
      case '中等活动':
        multiplier = 1.55;
        break;
      case '高度活动':
        multiplier = 1.725;
        break;
      case '极高活动':
        multiplier = 1.9;
        break;
      default:
        multiplier = 1.375;
    }
    return bmr * multiplier;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'gender': gender,
        'height': height,
        'weight': weight,
        'targetWeight': targetWeight,
        'age': age,
        'birthday': birthday,
        'activityLevel': activityLevel,
        'goal': goal,
        'dailyCalorieGoal': dailyCalorieGoal,
        'weightChangeSpeed': weightChangeSpeed,
        'email': email,
        'token': token,
        'createdAt': createdAt.toIso8601String(),
        'avatarData': avatarData,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String?,
        gender: json['gender'] as String? ?? '',
        height: (json['height'] as num?)?.toDouble() ?? 0.0,
        weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
        targetWeight: (json['targetWeight'] as num?)?.toDouble() ?? 0.0,
        age: json['age'] as int? ?? 0,
        birthday: json['birthday'] as String? ?? '',
        activityLevel: json['activityLevel'] as String? ?? '',
        goal: json['goal'] as String? ?? '',
        dailyCalorieGoal: json['dailyCalorieGoal'] as int? ?? 2000,
        weightChangeSpeed: (json['weightChangeSpeed'] as num?)?.toDouble() ?? 0.5,
        email: json['email'] as String? ?? '',
        token: json['token'] as String? ?? '',
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
        avatarData: json['avatarData'] as String?,
      );
}
