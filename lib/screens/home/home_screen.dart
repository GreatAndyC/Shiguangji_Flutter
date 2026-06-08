import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../models/core/exercise_record.dart';
import '../../providers/providers.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../widgets/activity_carousel.dart';
import '../../widgets/date_navigator.dart';
import '../../widgets/diet_timeline.dart';
import '../../widgets/floating_menu.dart';
import '../../widgets/home_exercise_detail_sheet.dart';
import '../../widgets/home_greeting_header.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/summary_card.dart';
import '../records/exercise_entry_screen.dart';
import '../records/food_entry_screen.dart';
import '../records/water_entry_screen.dart';
import '../records/weight_entry_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isMenuExpanded = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeViewModelProvider);
    final viewModel = ref.read(homeViewModelProvider.notifier);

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
      body: state.status == HomePageStatus.loading &&
              state.foodRecords.isEmpty &&
              state.waterLogs.isEmpty &&
              state.exerciseRecords.isEmpty
          ? const AppLoadingView()
          : Stack(
              children: [
                AnimatedScale(
                  duration: const Duration(milliseconds: 220),
                  scale: _isMenuExpanded ? 0.985 : 1,
                  child: RefreshIndicator(
                    onRefresh: viewModel.refresh,
                    child: ListView(
                      padding: const EdgeInsets.only(
                        top: AppSpacing.md,
                        bottom: 120,
                      ),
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
                            child: AppInlineErrorBanner(
                                message: state.errorMessage!),
                          ),
                        SummaryCard(
                          consumedCalories: state.consumedCalories,
                          goalCalories:
                              state.profile?.dailyCalorieTarget ?? 2000,
                          burnedCalories: state.burnedCalories,
                          consumedCarbs: state.consumedCarbs,
                          consumedProtein: state.consumedProtein,
                          consumedFat: state.consumedFat,
                          targetCarbs: state.macroTargets.carbs,
                          targetProtein: state.macroTargets.protein,
                          targetFat: state.macroTargets.fat,
                        ),
                        const SizedBox(height: AppSpacing.sectionSpacing),
                        ActivityCarousel(
                          date: state.selectedDate,
                          waterLogs: state.waterLogs,
                          currentWaterMl: state.waterMl,
                          waterTargetMl:
                              state.profile?.dailyWaterTarget ?? 2000,
                          exerciseRecords: state.exerciseRecords,
                          exerciseCalories: state.burnedCalories.toDouble(),
                          exerciseMinutes: state.exerciseMinutes,
                          onQuickAddWater: (amount) async {
                            await viewModel.quickAddWater(amount);
                            if (!mounted) {
                              return;
                            }
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text('已快速记录 $amount ml 饮水'),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                          onAddExercise: () {
                            _openScreen(context, const ExerciseEntryScreen());
                          },
                          onOpenExerciseDetail: state.exerciseRecords.isEmpty
                              ? null
                              : () => _showExerciseDetailSheet(
                                    context,
                                    state.selectedDate,
                                    state.exerciseRecords,
                                  ),
                        ),
                        const SizedBox(height: AppSpacing.sectionSpacing),
                        DietTimeline(
                          date: state.selectedDate,
                          timelineRecords: state.timelineFoodRecords,
                          totalCalories: state.consumedCalories,
                          totalCarbs: state.consumedCarbs,
                          totalProtein: state.consumedProtein,
                          totalFat: state.consumedFat,
                          onAddMeal: (mealType) => _openScreen(
                            context,
                            FoodEntryScreen(initialMealType: mealType),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (_isMenuExpanded)
                  Positioned.fill(
                    child: GestureDetector(
                      onTap: () => setState(() => _isMenuExpanded = false),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                        child: Container(
                          color: AppColors.textPrimary.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  right: AppSpacing.xxl,
                  bottom: AppSpacing.xxxl,
                  child: FloatingMenu(
                    isExpanded: _isMenuExpanded,
                    onExpandedChanged: (expanded) {
                      setState(() => _isMenuExpanded = expanded);
                    },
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
                        title: state.suggestedMealTitle,
                        color: AppColors.primary,
                        onTap: () {
                          _openScreen(
                            context,
                            FoodEntryScreen(
                                initialMealType: state.suggestedMealType),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _showExerciseDetailSheet(
    BuildContext context,
    DateTime date,
    List<ExerciseRecord> exerciseRecords,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      builder: (_) {
        return HomeExerciseDetailSheet(
          date: date,
          records: exerciseRecords,
        );
      },
    );
  }

  Future<void> _openScreen(BuildContext context, Widget screen) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => screen),
    );
  }
}
