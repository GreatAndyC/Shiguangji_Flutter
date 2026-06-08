import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/history_viewmodel.dart';
import '../../widgets/page_state_views.dart';
import '../../widgets/record_list_item.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyViewModelProvider);
    final viewModel = ref.read(historyViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('历史'),
      ),
      body: switch (state.status) {
        HistoryPageStatus.loading when state.visibleItems.isEmpty =>
          const AppLoadingView(),
        HistoryPageStatus.error when state.visibleItems.isEmpty => AppErrorView(
            message: state.errorMessage ?? '历史记录加载失败',
            onRetry: viewModel.load,
          ),
        HistoryPageStatus.empty => AppEmptyView(
            icon: Icons.history_outlined,
            title: '还没有历史记录',
            description: '先去首页添加饮食、饮水、体重或运动记录，这里会自动汇总。',
            onRefresh: viewModel.load,
          ),
        _ => RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.pageTop,
                AppSpacing.pageHorizontal,
                AppSpacing.huge,
              ),
              children: [
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: HistoryFilterType.values.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: AppSpacing.base),
                    itemBuilder: (context, index) {
                      final filter = HistoryFilterType.values[index];
                      final selected = state.selectedFilter == filter;
                      return ChoiceChip(
                        label: Text(_filterLabel(filter)),
                        selected: selected,
                        onSelected: (_) => viewModel.updateFilter(filter),
                        selectedColor:
                            AppColors.primary.withValues(alpha: 0.16),
                        labelStyle: AppTextStyles.subheadline.copyWith(
                          color: selected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                        side: BorderSide.none,
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sectionSpacing),
                ...state.visibleItems.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.base),
                    child: Dismissible(
                      key: ValueKey('${item.type.name}-${item.id}'),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: AppColors.cardBg,
                        ),
                      ),
                      onDismissed: (_) => viewModel.deleteRecord(item),
                      child: RecordListItem(
                        icon: _iconForType(item.type),
                        color: _colorForType(item.type),
                        title: item.title,
                        subtitle: item.subtitle,
                        trailing: item.trailing,
                      ),
                    ),
                  );
                }),
                if (state.status == HistoryPageStatus.error &&
                    state.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.sectionSpacing),
                  AppInlineErrorBanner(message: state.errorMessage!),
                ],
              ],
            ),
          ),
      },
    );
  }

  String _filterLabel(HistoryFilterType filter) {
    switch (filter) {
      case HistoryFilterType.all:
        return '全部';
      case HistoryFilterType.food:
        return '饮食';
      case HistoryFilterType.water:
        return '饮水';
      case HistoryFilterType.weight:
        return '体重';
      case HistoryFilterType.exercise:
        return '运动';
    }
  }

  IconData _iconForType(HistoryFilterType type) {
    switch (type) {
      case HistoryFilterType.food:
        return Icons.restaurant;
      case HistoryFilterType.water:
        return Icons.water_drop_outlined;
      case HistoryFilterType.weight:
        return Icons.monitor_weight_outlined;
      case HistoryFilterType.exercise:
        return Icons.directions_run;
      case HistoryFilterType.all:
        return Icons.history_outlined;
    }
  }

  Color _colorForType(HistoryFilterType type) {
    switch (type) {
      case HistoryFilterType.food:
        return AppColors.primary;
      case HistoryFilterType.water:
        return AppColors.water;
      case HistoryFilterType.weight:
        return AppColors.info;
      case HistoryFilterType.exercise:
        return AppColors.success;
      case HistoryFilterType.all:
        return AppColors.textSecondary;
    }
  }
}
