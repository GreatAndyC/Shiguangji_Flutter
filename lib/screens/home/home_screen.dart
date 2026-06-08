import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/design_system.dart';
import '../../models/core/food_record.dart';
import '../../providers/providers.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../records/exercise_entry_screen.dart';
import '../records/food_entry_screen.dart';
import '../records/water_entry_screen.dart';
import '../records/weight_entry_screen.dart';
import '../../widgets/home_greeting_header.dart';
import '../../widgets/summary_card.dart';
import '../../widgets/activity_carousel.dart';
import '../../widgets/diet_timeline.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/floating_menu.dart';
import '../../widgets/date_navigator.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final viewModel = ref.read(homeViewModelProvider.notifier);
    final consumedCalories =
        state.foodRecords.fold<double>(0, (sum, item) => sum + item.calories);
    final consumedCarbs =
        state.foodRecords.fold<double>(0, (sum, item) => sum + item.carbs);
    final consumedProtein =
        state.foodRecords.fold<double>(0, (sum, item) => sum + item.protein);
    final consumedFat =
        state.foodRecords.fold<double>(0, (sum, item) => sum + item.fat);
    final burnedCalories = state.exerciseRecords.fold<double>(
      0,
      (sum, item) => sum + item.caloriesBurned,
    );
    final waterMl =
        state.waterLogs.fold<int>(0, (sum, item) => sum + item.amountMl);
    final exerciseMinutes = state.exerciseRecords.fold<int>(
      0,
      (sum, item) => sum + item.durationMinutes,
    );
    final groupedRecords = {
      for (final mealType in MealType.values)
        mealType: state.foodRecords
            .where((record) => record.mealType == mealType)
            .toList(),
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Text(''),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xl),
            child: DateNavigator(
              selectedDate: state.selectedDate,
              onDateChanged: (date) {
                ref.read(selectedDateProvider.notifier).state = date;
                viewModel.loadForDate(date);
              },
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: viewModel.refresh,
            child: ListView(
              padding: const EdgeInsets.only(top: AppSpacing.md, bottom: 100),
              children: [
                HomeGreetingHeader(
                  userName: state.profile?.nickname.isNotEmpty == true
                      ? state.profile!.nickname
                      : '朋友',
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                if (state.status == HomePageStatus.error &&
                    state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xl,
                    ),
                    child: AppInlineErrorBanner(message: state.errorMessage!),
                  ),
                SummaryCard(
                  consumedCalories: consumedCalories.round(),
                  goalCalories: state.profile?.dailyCalorieTarget ?? 2000,
                  burnedCalories: burnedCalories.round(),
                  consumedCarbs: consumedCarbs.round(),
                  consumedProtein: consumedProtein.round(),
                  consumedFat: consumedFat.round(),
                  targetCarbs: 250,
                  targetProtein: 100,
                  targetFat: 67,
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                ActivityCarousel(
                  currentWaterMl: waterMl,
                  waterTargetMl: state.profile?.dailyWaterTarget ?? 2000,
                  exerciseCalories: burnedCalories,
                  exerciseMinutes: exerciseMinutes,
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                DietTimeline(
                  groupedRecords: groupedRecords,
                  onAddMeal: (mealType) => _openScreen(
                      context, FoodEntryScreen(initialMealType: mealType)),
                ),
              ],
            ),
          ),
          Positioned(
            right: AppSpacing.xxl,
            bottom: AppSpacing.xxxl,
            child: FloatingMenu(
              items: [
                FloatingMenuItemData(
                  icon: Icons.water_drop,
                  title: '记录饮水',
                  color: AppColors.water,
                  onTap: () {
                    _openScreen(context, const WaterEntryScreen());
                  },
                ),
                FloatingMenuItemData(
                  icon: Icons.monitor_weight_outlined,
                  title: '记录体重',
                  color: AppColors.info,
                  onTap: () {
                    _openScreen(context, const WeightEntryScreen());
                  },
                ),
                FloatingMenuItemData(
                  icon: Icons.directions_run,
                  title: '记录运动',
                  color: AppColors.success,
                  onTap: () {
                    _openScreen(context, const ExerciseEntryScreen());
                  },
                ),
                FloatingMenuItemData(
                  icon: Icons.restaurant,
                  title: '记录饮食',
                  color: AppColors.primary,
                  onTap: () {
                    _openScreen(context, const FoodEntryScreen());
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openScreen(BuildContext context, Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }
}
