import '../models/core/exercise_record.dart';
import '../models/core/food_record.dart';
import '../models/core/water_log.dart';
import '../models/user/user_profile.dart';

/// 本地顾问服务：在未接入远端 AI 前，基于当前记录给出可执行建议。
class LocalAdvisorService {
  static String buildReply({
    required String prompt,
    required UserProfile? profile,
    required List<FoodRecord> foodRecords,
    required List<WaterLog> waterLogs,
    required List<ExerciseRecord> exerciseRecords,
  }) {
    final normalizedPrompt = prompt.trim().toLowerCase();
    final consumedCalories = foodRecords.fold<double>(
      0,
      (sum, item) => sum + item.calories,
    );
    final targetCalories = profile?.dailyCalorieTarget ?? 2000;
    final remainingCalories = targetCalories - consumedCalories;
    final consumedWaterMl = waterLogs.fold<int>(
      0,
      (sum, item) => sum + item.amountMl,
    );
    final waterTargetMl = profile?.dailyWaterTarget ?? 2000;
    final exerciseCalories = exerciseRecords.fold<double>(
      0,
      (sum, item) => sum + item.caloriesBurned,
    );
    final consumedProtein = foodRecords.fold<double>(
      0,
      (sum, item) => sum + item.protein,
    );

    if (_containsAny(normalizedPrompt, ['热量', '卡路里', '吃了多少'])) {
      final balanceText = remainingCalories >= 0
          ? '还剩 ${remainingCalories.toStringAsFixed(0)} kcal'
          : '已超出 ${remainingCalories.abs().toStringAsFixed(0)} kcal';
      return '今天你已摄入 ${consumedCalories.toStringAsFixed(0)} kcal，目标是 $targetCalories kcal，$balanceText。${remainingCalories >= 0 ? '接下来优先补蛋白质和蔬菜，避免高油高糖加餐。' : '下一餐建议清淡一些，控制主食和油脂。'}';
    }

    if (_containsAny(normalizedPrompt, ['喝水', '饮水', '补水'])) {
      final remainWater = waterTargetMl - consumedWaterMl;
      return remainWater > 0
          ? '今天已喝水 $consumedWaterMl ml，距离目标 $waterTargetMl ml 还差 $remainWater ml。建议分 2 到 3 次补齐，每次 200 到 300 ml。'
          : '今天已喝水 $consumedWaterMl ml，已经达到目标 $waterTargetMl ml。接下来按口渴程度少量多次补水即可。';
    }

    if (_containsAny(normalizedPrompt, ['运动', '锻炼', '跑步'])) {
      if (exerciseRecords.isEmpty) {
        return '今天还没有运动记录。如果现在时间允许，先做 20 到 30 分钟快走、慢跑或自重训练，比完全不动更重要。';
      }
      return '今天你已记录运动消耗 ${exerciseCalories.toStringAsFixed(0)} kcal。接下来优先关注恢复：补水、补一点蛋白质，并避免因为“运动了”而额外高热量奖励。';
    }

    if (_containsAny(normalizedPrompt, ['蛋白', '营养', '搭配', '晚餐', '午餐', '早餐'])) {
      final proteinHint = consumedProtein < 60
          ? '今天蛋白质偏少，下一餐优先鸡蛋、鸡胸、牛奶、豆制品或鱼虾。'
          : '今天蛋白质基础还可以，下一餐重点控制油脂和精制主食。';
      return '建议用“蛋白质 + 蔬菜 + 适量主食”的组合来配餐。$proteinHint 如果你告诉我是早餐、午餐还是晚餐，我可以给你更具体的搭配。';
    }

    if (_containsAny(normalizedPrompt, ['体重', '减脂', '增重', '计划'])) {
      final goalText = switch (profile?.goal) {
        UserGoal.loseWeight => '减脂',
        UserGoal.gainWeight => '增重',
        UserGoal.maintain || null => '维持体重',
      };
      return '你当前的目标更接近“$goalText”。建议先把每日记录稳定下来：热量不要大起大落，蛋白质保持稳定，饮水和运动维持基本节奏。只要你继续记录，我就能给出更具体的调整建议。';
    }

    return '我现在可以先根据本地记录给你做基础建议。你可以直接问我今天的热量、饮水、运动恢复，或者让我给你一份下一餐的搭配建议。';
  }

  static bool _containsAny(String prompt, List<String> keywords) {
    return keywords.any(prompt.contains);
  }
}
