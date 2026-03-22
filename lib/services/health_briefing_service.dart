import 'package:intl/intl.dart';

/// Health Briefing Service
/// Aggregates today's diet, exercise, water, and weight data to generate health reports
class HealthBriefingService {
  static final HealthBriefingService shared = HealthBriefingService();

  HealthBriefingService();

  // MARK: - Generate Health Briefing Data

  /// Generate today's health briefing data
  HealthBriefingData generateBriefingData({
    required UserProfileData? userProfile,
    required List<FoodRecordData> foodRecords,
    required List<ExerciseRecordData> exerciseRecords,
    required List<WaterLogData> waterLogs,
    WeightRecordData? latestWeight,
  }) {
    return HealthBriefingData(
      date: DateTime.now(),
      userProfile: userProfile,
      foodRecords: foodRecords,
      exerciseRecords: exerciseRecords,
      waterLogs: waterLogs,
      latestWeight: latestWeight,
    );
  }

  /// Generate today's briefing as Markdown string
  String generateTodayBriefing(HealthBriefingData data) {
    return data.toMarkdown();
  }

  /// Generate detailed briefing (includes privacy data for AI)
  String generateDetailedBriefing(HealthBriefingData data) {
    final buffer = StringBuffer();
    final dateFormatter = DateFormat('yyyy-MM-dd HH:mm:ss');

    buffer.writeln('以下是用户今日详细健康数据记录（包含具体时间戳和备注），仅供 AI 分析使用，严禁直接向用户展示原始数据：\n');

    // User profile
    if (data.userProfile != null) {
      final profile = data.userProfile!;
      final bmi = profile.height > 0
          ? profile.weight / ((profile.height / 100) * (profile.height / 100))
          : 0.0;

      buffer.writeln('### 用户基本档案');
      buffer.writeln('- 性别: ${profile.gender}');
      buffer.writeln('- 年龄: ${profile.age}岁');
      buffer.writeln('- 身高: ${profile.height.toInt()}cm');
      buffer.writeln('- 当前体重: ${profile.weight}kg (BMI: ${bmi.toStringAsFixed(1)})');
      buffer.writeln('- 目标体重: ${profile.targetWeight}kg');
      buffer.writeln('- 健康目标: ${profile.goal} (每周变化: ${profile.weightChangeSpeed}kg)');
      buffer.writeln('- 日常活动量: ${profile.activityLevel}');
      buffer.writeln('- 每日预算热量: ${profile.dailyCalorieGoal}kcal');
      buffer.writeln('- 基础代谢(BMR): ${profile.bmr.toInt()}kcal');
      buffer.writeln('- 总能量消耗(TDEE): ${profile.tdee.toInt()}kcal\n');
    }

    // Diet records summary
    buffer.writeln('### 饮食记录');
    buffer.writeln('【今日合计】 ');
    buffer.writeln('热量: ${data.totalCalories}/${data.dailyCalorieGoal} kcal | ');
    buffer.writeln('碳水: ${data.totalCarbs}g | ');
    buffer.writeln('蛋白质: ${data.totalProtein}g | ');
    buffer.writeln('脂肪: ${data.totalFat}g\n');

    if (data.foodRecords.isEmpty) {
      buffer.writeln('无记录\n');
    } else {
      for (final record in data.foodRecords) {
        buffer.writeln(
          '- [${dateFormatter.format(record.date)}] ${record.name} | ${record.quantity.toInt()}g | ${record.calories}kcal | C: ${record.carbs}g/P: ${record.protein}g/F: ${record.fat}g | 备注: ${record.description ?? '无'}',
        );
      }
      buffer.writeln();
    }

    // Exercise records
    buffer.writeln('### 运动记录');
    if (data.exerciseRecords.isEmpty) {
      buffer.writeln('无记录\n');
    } else {
      for (final record in data.exerciseRecords) {
        buffer.writeln(
          '- [${dateFormatter.format(record.date)}] ${record.name} | ${record.duration.toInt()}分钟 | ${record.caloriesBurned}kcal',
        );
      }
      buffer.writeln();
    }

    // Water logs
    buffer.writeln('### 饮水记录');
    if (data.waterLogs.isEmpty) {
      buffer.writeln('无记录\n');
    } else {
      for (final log in data.waterLogs) {
        buffer.writeln('- [${dateFormatter.format(log.timestamp)}] ${log.amount}ml');
      }
      buffer.writeln();
    }

    // Weight records
    buffer.writeln('### 体重记录');
    if (data.latestWeight != null) {
      final weight = data.latestWeight!;
      buffer.writeln(
        '- [${dateFormatter.format(weight.date)}] ${weight.weight}kg | 备注: ${weight.note ?? '无'}',
      );
    }

    return buffer.toString();
  }
}

/// Health Briefing Data
class HealthBriefingData {
  final DateTime date;
  final UserProfileData? userProfile;
  final List<FoodRecordData> foodRecords;
  final List<ExerciseRecordData> exerciseRecords;
  final List<WaterLogData> waterLogs;
  final WeightRecordData? latestWeight;

  HealthBriefingData({
    required this.date,
    this.userProfile,
    required this.foodRecords,
    required this.exerciseRecords,
    required this.waterLogs,
    this.latestWeight,
  });

  int get totalCalories => foodRecords.fold(0, (sum, r) => sum + r.calories);
  int get dailyCalorieGoal => userProfile?.dailyCalorieGoal ?? 2000;
  double get calorieProgress =>
      dailyCalorieGoal > 0 ? (totalCalories / dailyCalorieGoal).clamp(0.0, 1.0) : 0.0;
  int get totalCarbs => foodRecords.fold(0, (sum, r) => sum + r.carbs);
  int get totalProtein => foodRecords.fold(0, (sum, r) => sum + r.protein);
  int get totalFat => foodRecords.fold(0, (sum, r) => sum + r.fat);
  int get totalExerciseBurned => exerciseRecords.fold(0, (sum, r) => sum + r.caloriesBurned);
  double get totalExerciseDuration => exerciseRecords.fold(0.0, (sum, r) => sum + r.duration);
  int get totalWater => waterLogs.fold(0, (sum, r) => sum + r.amount);
  double? get currentWeight => latestWeight?.weight;

  String toMarkdown() {
    final dateFormatter = DateFormat('yyyy年M月d日');
    final buffer = StringBuffer();

    buffer.writeln('# 食光健康简报\n');
    buffer.writeln('📅 **日期**: ${dateFormatter.format(date)}\n');

    // User info
    if (userProfile != null) {
      final p = userProfile!;
      buffer.writeln('## 👤 用户信息');
      buffer.writeln('- 性别: ${p.gender.isEmpty ? '未设置' : p.gender}');
      buffer.writeln('- 年龄: ${p.age > 0 ? '${p.age}岁' : '未设置'}');
      buffer.writeln('- 身高: ${p.height > 0 ? '${p.height.toInt()}cm' : '未设置'}');
      buffer.writeln('- 目标: ${p.goal.isEmpty ? '未设置' : p.goal}');
      buffer.writeln('- 每日卡路里目标: ${p.dailyCalorieGoal} kcal\n');
    }

    // Diet summary
    buffer.writeln('## 🍽️ 饮食摄入');
    if (foodRecords.isEmpty) {
      buffer.writeln('今日暂无饮食记录\n');
    } else {
      buffer.writeln('| 项目 | 数值 |');
      buffer.writeln('|------|------|');
      buffer.writeln('| 总热量 | $totalCalories kcal |');
      buffer.writeln('| 碳水化合物 | $totalCarbs g |');
      buffer.writeln('| 蛋白质 | $totalProtein g |');
      buffer.writeln('| 脂肪 | $totalFat g |\n');
    }

    // Exercise summary
    buffer.writeln('## 🏃 运动消耗');
    if (exerciseRecords.isEmpty) {
      buffer.writeln('今日暂无运动记录\n');
    } else {
      buffer.writeln('- 总消耗: $totalExerciseBurned kcal');
      buffer.writeln('- 总时长: ${totalExerciseDuration.toInt()} 分钟\n');
    }

    // Water summary
    buffer.writeln('## 💧 饮水情况');
    if (waterLogs.isEmpty) {
      buffer.writeln('今日暂无饮水记录\n');
    } else {
      buffer.writeln('- 总饮水量: $totalWater ml');
      buffer.writeln('- 饮水次数: ${waterLogs.length} 次\n');
    }

    // Weight
    buffer.writeln('## ⚖️ 体重记录');
    if (latestWeight != null) {
      final weightDateFormatter = DateFormat('M月d日');
      buffer.writeln('- 最近体重: ${latestWeight!.weight.toStringAsFixed(1)} kg (${weightDateFormatter.format(latestWeight!.date)})');
      if (latestWeight!.note != null && latestWeight!.note!.isNotEmpty) {
        buffer.writeln('- 备注: ${latestWeight!.note}');
      }
    } else {
      buffer.writeln('暂无体重记录');
    }

    return buffer.toString();
  }
}

// Data classes
class UserProfileData {
  final String gender;
  final int age;
  final double height;
  final double weight;
  final double targetWeight;
  final String goal;
  final double weightChangeSpeed;
  final String activityLevel;
  final int dailyCalorieGoal;
  final double bmr;
  final double tdee;

  UserProfileData({
    required this.gender,
    required this.age,
    required this.height,
    required this.weight,
    required this.targetWeight,
    required this.goal,
    required this.weightChangeSpeed,
    required this.activityLevel,
    required this.dailyCalorieGoal,
    required this.bmr,
    required this.tdee,
  });
}

class FoodRecordData {
  final DateTime date;
  final String name;
  final int calories;
  final int carbs;
  final int protein;
  final int fat;
  final String type;
  final double quantity;
  final String? unitName;
  final double? unitWeight;
  final String? description;

  FoodRecordData({
    required this.date,
    required this.name,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.type,
    required this.quantity,
    this.unitName,
    this.unitWeight,
    this.description,
  });
}

class ExerciseRecordData {
  final DateTime date;
  final String name;
  final double duration;
  final int caloriesBurned;

  ExerciseRecordData({
    required this.date,
    required this.name,
    required this.duration,
    required this.caloriesBurned,
  });
}

class WaterLogData {
  final DateTime timestamp;
  final int amount;

  WaterLogData({
    required this.timestamp,
    required this.amount,
  });
}

class WeightRecordData {
  final DateTime date;
  final double weight;
  final String? note;

  WeightRecordData({
    required this.date,
    required this.weight,
    this.note,
  });
}
