import 'package:flutter/material.dart';
import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';

/// Step 13: 计划摘要
class Step13PlanSummary extends StatelessWidget {
  static const double _heroBadgeSize =
      AppSpacing.huge * 2 + AppSpacing.xl + AppSpacing.sm;
  static const double _primaryButtonHeight =
      AppSpacing.huge + AppSpacing.xxl + AppSpacing.sm;

  final UserProfile profile;
  final VoidCallback onFinish;
  final VoidCallback onBack;

  const Step13PlanSummary({
    super.key,
    required this.profile,
    required this.onFinish,
    required this.onBack,
  });

  // 简单 BMR 计算（Mifflin-St Jeor）
  double _calcBMR() {
    final weight = profile.weightKg;
    final height = profile.heightCm;
    final age = profile.birthday != null
        ? DateTime.now().difference(profile.birthday!).inDays ~/ 365
        : 25;
    if (profile.gender == UserGender.male) {
      return 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      return 10 * weight + 6.25 * height - 5 * age - 161;
    }
  }

  // TDEE 计算
  double _calcTDEE() {
    final bmr = _calcBMR();
    const multipliers = [1.2, 1.375, 1.55, 1.725, 1.9];
    final idx = (profile.activityLevel - 1).clamp(0, 4);
    return bmr * multipliers[idx];
  }

  @override
  Widget build(BuildContext context) {
    final bmr = _calcBMR();
    final tdee = _calcTDEE();
    final targetCalories = profile.goal == UserGoal.maintain
        ? tdee
        : profile.goal == UserGoal.loseWeight
            ? tdee - 500
            : tdee + 500;

    return Scaffold(
      backgroundColor: AppColors.warmTint,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.huge),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.xxl),
              Row(
                children: [
                  _BackButton(onTap: onBack),
                  const SizedBox(width: AppSpacing.base),
                  Expanded(
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusFull),
                      child: LinearProgressIndicator(
                        value: 1,
                        minHeight: 10,
                        backgroundColor: AppColors.fill.withValues(alpha: 0.55),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.huge),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(bottom: AppSpacing.huge),
                  children: [
                    _SummaryCard(
                      child: Column(
                        children: [
                          Container(
                            width: _heroBadgeSize,
                            height: _heroBadgeSize,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.textPrimary,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: AppColors.cardBg,
                              size: 56,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            '恭喜！您的专属计划已准备好',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.title2.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.base),
                          Text(
                            '您的目标是保持当前体重，维持健康生活！',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.huge),
                    _SummaryCard(
                      child: Column(
                        children: [
                          Text(
                            '您的基础代谢率 (BMR) 为',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.title3.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.18,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg + AppSpacing.sm,
                              vertical: AppSpacing.xl,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.warmTint,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusLg),
                            ),
                            child: Text(
                              '${_formatInt(bmr)} kcal',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.largeTitle.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                                letterSpacing: -0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Text(
                            '根据 Mifflin-St Jeor 公式计算得出：\n10×体重 + 6.25×身高 - 5×年龄 - 161',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.subheadline.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.huge),
                    _SummaryCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '每日推荐摄入',
                            style: AppTextStyles.title3.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.base),
                          Text(
                            '${_formatInt(targetCalories)} kcal',
                            style: AppTextStyles.title1.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.base),
                          Text(
                            '为了帮助你更稳定地完成目标，我们为你预留了更适合日常执行的热量配额。',
                            style: AppTextStyles.footnote.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Row(
                            children: [
                              Expanded(
                                child: _MacroChip(
                                  label: '蛋白质',
                                  value:
                                      '${_formatInt(targetCalories * 0.3 / 4)}g',
                                  color: AppColors.info,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.base),
                              Expanded(
                                child: _MacroChip(
                                  label: '脂肪',
                                  value:
                                      '${_formatInt(targetCalories * 0.3 / 9)}g',
                                  color: AppColors.warning,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.base),
                              Expanded(
                                child: _MacroChip(
                                  label: '碳水',
                                  value:
                                      '${_formatInt(targetCalories * 0.4 / 4)}g',
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.huge),
                    _SummaryCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '参考资料与延伸阅读',
                            style: AppTextStyles.title3.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          ..._referenceLinks.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xl,
                              ),
                              child: _ReferenceLinkRow(item: item),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                child: SizedBox(
                  width: double.infinity,
                  height: _primaryButtonHeight,
                  child: ElevatedButton(
                    onPressed: onFinish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.cardBg,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusFull,
                        ),
                      ),
                    ),
                    child: Text(
                      '继续',
                      style: AppTextStyles.headline.copyWith(
                        color: AppColors.cardBg,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatInt(num value) {
    final text = value.toStringAsFixed(0);
    return text.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );
  }
}

class _BackButton extends StatelessWidget {
  static const double _buttonSize = AppSpacing.huge + AppSpacing.xl;

  final VoidCallback onTap;

  const _BackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBg,
      shape: const CircleBorder(),
      elevation: 3,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: const SizedBox(
          width: _buttonSize,
          height: _buttonSize,
          child: Icon(
            Icons.chevron_left_rounded,
            color: AppColors.textPrimary,
            size: 34,
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final Widget child;

  const _SummaryCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.huge,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
      ),
      child: child,
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MacroChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            style: AppTextStyles.caption1.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceLinkRow extends StatelessWidget {
  static const double _suffixIconBoxSize = AppSpacing.xxl + AppSpacing.sm;

  final _ReferenceLinkData item;

  const _ReferenceLinkRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Row(
        children: [
          Expanded(
            child: Text(
              item.label,
              style: AppTextStyles.body.copyWith(
                color: AppColors.info,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.info,
                decorationThickness: 1.1,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          Container(
            width: _suffixIconBoxSize,
            height: _suffixIconBoxSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              border: Border.all(color: AppColors.separator, width: 1.1),
            ),
            child: const Icon(
              Icons.open_in_new_rounded,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReferenceLinkData {
  final String label;

  const _ReferenceLinkData(this.label);
}

const List<_ReferenceLinkData> _referenceLinks = [
  _ReferenceLinkData('中国居民膳食指南 (2022)'),
  _ReferenceLinkData('基础代谢率计算工具'),
  _ReferenceLinkData('WHO 热量摄入建议'),
  _ReferenceLinkData('国际运动营养学会 ISSN'),
];
