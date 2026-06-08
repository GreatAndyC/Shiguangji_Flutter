import 'package:flutter/material.dart';

import '../config/design_system.dart';
import '../models/ai/ai_chat_session.dart';
import '../viewmodels/ai_chat_viewmodel.dart';

class AiTopNavigationBar extends StatelessWidget {
  final String title;
  final VoidCallback onMenuTap;
  final VoidCallback onNewChatTap;

  const AiTopNavigationBar({
    super.key,
    required this.title,
    required this.onMenuTap,
    required this.onNewChatTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardBg.withValues(alpha: 0.86),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.base,
          AppSpacing.xxl,
          AppSpacing.base,
          AppSpacing.base,
        ),
        decoration: BoxDecoration(
          color: AppColors.cardBg.withValues(alpha: 0.8),
          border: Border(
            bottom: BorderSide(
              color: AppColors.separator.withValues(alpha: 0.5),
            ),
          ),
        ),
        child: Row(
          children: [
            _AiCircleIconButton(
              icon: Icons.menu_rounded,
              onTap: onMenuTap,
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.base),
            _AiCircleIconButton(
              icon: Icons.edit_square,
              onTap: onNewChatTap,
            ),
          ],
        ),
      ),
    );
  }
}

class AiConversationCanvas extends StatelessWidget {
  final bool hasMessages;
  final String userName;
  final AiDailyBriefing briefing;
  final List<AiQuickAction> quickActions;
  final List<AiChatMessage> messages;
  final ValueChanged<AiQuickAction> onQuickActionTap;

  const AiConversationCanvas({
    super.key,
    required this.hasMessages,
    required this.userName,
    required this.briefing,
    required this.quickActions,
    required this.messages,
    required this.onQuickActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hasMessages) ...[
          AiWelcomeHero(
            userName: userName,
            briefing: briefing,
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          Text(
            '你可以从这些方向开始',
            style: AppTextStyles.footnote.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          AiQuickActionGrid(
            actions: quickActions,
            onTap: onQuickActionTap,
          ),
        ] else ...[
          AiBriefingCard(
            briefing: briefing,
            compact: true,
          ),
          const SizedBox(height: AppSpacing.sectionSpacing),
          ...messages.map((message) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Align(
                alignment: message.role == AiChatRole.user
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: AiChatBubble(message: message),
              ),
            );
          }),
        ],
      ],
    );
  }
}

class AiWelcomeHero extends StatelessWidget {
  final String userName;
  final AiDailyBriefing briefing;

  const AiWelcomeHero({
    super.key,
    required this.userName,
    required this.briefing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: AppShadows.floating,
            ),
            child: const Icon(
              Icons.auto_awesome,
              size: AppSpacing.huge + AppSpacing.sm,
              color: AppColors.cardBg,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Center(
          child: Text(
            '$userName，今天想从哪一块开始聊？',
            textAlign: TextAlign.center,
            style: AppTextStyles.title2.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: Text(
            '我会基于你今天的饮食、饮水和运动记录，给你更像教练的建议。',
            textAlign: TextAlign.center,
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sectionSpacing),
        AiBriefingCard(briefing: briefing),
      ],
    );
  }
}

class AiBriefingCard extends StatelessWidget {
  final AiDailyBriefing briefing;
  final bool compact;

  const AiBriefingCard({
    super.key,
    required this.briefing,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? AppSpacing.base : AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.darkBrown2, AppColors.darkBrown1],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.floating,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: compact
                    ? AppSpacing.xxl + AppSpacing.md
                    : AppSpacing.huge + AppSpacing.base,
                height: compact
                    ? AppSpacing.xxl + AppSpacing.md
                    : AppSpacing.huge + AppSpacing.base,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: Icon(
                  compact ? Icons.insights_rounded : Icons.auto_awesome,
                  color: AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: AppSpacing.base),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      compact ? '今日简报' : '今日健康简报',
                      style: AppTextStyles.caption1.copyWith(
                        color: AppColors.primaryLight,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.stackXs),
                    Text(
                      briefing.greeting,
                      style: (compact
                              ? AppTextStyles.subheadline
                              : AppTextStyles.headline)
                          .copyWith(
                        color: AppColors.cardBg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            briefing.summary,
            style: AppTextStyles.subheadline.copyWith(
              color: AppColors.cardBg.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            runSpacing: AppSpacing.sm,
            children: [
              _BriefingLine(text: briefing.calorieSummary),
              _BriefingLine(text: briefing.waterSummary),
              _BriefingLine(text: briefing.exerciseSummary),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.base),
            decoration: BoxDecoration(
              color: AppColors.cardBg.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Text(
              briefing.recommendation,
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.cardBg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BriefingLine extends StatelessWidget {
  final String text;

  const _BriefingLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: AppSpacing.xs),
          child: Icon(
            Icons.brightness_1,
            size: AppSpacing.md,
            color: AppColors.primaryLight,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.footnote.copyWith(
              color: AppColors.cardBg.withValues(alpha: 0.92),
            ),
          ),
        ),
      ],
    );
  }
}

class AiQuickActionGrid extends StatelessWidget {
  final List<AiQuickAction> actions;
  final ValueChanged<AiQuickAction> onTap;

  const AiQuickActionGrid({
    super.key,
    required this.actions,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.base,
      runSpacing: AppSpacing.base,
      children: actions.map((action) {
        return SizedBox(
          width: (MediaQuery.sizeOf(context).width -
                  (AppSpacing.pageHorizontal * 2) -
                  AppSpacing.base) /
              2,
          child: AiQuickActionCard(
            action: action,
            onTap: () => onTap(action),
          ),
        );
      }).toList(),
    );
  }
}

class AiQuickActionCard extends StatelessWidget {
  final AiQuickAction action;
  final VoidCallback onTap;

  const AiQuickActionCard({
    super.key,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = _accentFor(action.tag);
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: accent.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(accent.icon, size: AppSpacing.base, color: accent.color),
                  const SizedBox(width: AppSpacing.stackSm),
                  Text(
                    action.tag,
                    style: AppTextStyles.caption1.copyWith(
                      color: accent.color,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              action.title,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              action.description,
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AiSessionDrawer extends StatelessWidget {
  final bool isVisible;
  final String currentSessionId;
  final String searchQuery;
  final List<AiChatSession> sessions;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClose;
  final VoidCallback onNewChat;
  final ValueChanged<String> onSessionTap;
  final ValueChanged<String> onDeleteSession;

  const AiSessionDrawer({
    super.key,
    required this.isVisible,
    required this.currentSessionId,
    required this.searchQuery,
    required this.sessions,
    required this.onSearchChanged,
    required this.onClose,
    required this.onNewChat,
    required this.onSessionTap,
    required this.onDeleteSession,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !isVisible,
      child: Stack(
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 220),
            opacity: isVisible ? 1 : 0,
            child: GestureDetector(
              onTap: onClose,
              child: Container(
                color: AppColors.textPrimary.withValues(alpha: 0.18),
              ),
            ),
          ),
          AnimatedSlide(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            offset: isVisible ? Offset.zero : const Offset(-1, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 280,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.textPrimary.withValues(alpha: 0.08),
                      blurRadius: AppSpacing.base,
                      offset: const Offset(2, 0),
                    ),
                  ],
                ),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.xl,
                          AppSpacing.xl,
                          AppSpacing.base,
                          AppSpacing.base,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '对话历史',
                                style: AppTextStyles.headline.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: onClose,
                              icon: const Icon(Icons.close),
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xl,
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: TextField(
                            onChanged: onSearchChanged,
                            decoration: InputDecoration(
                              hintText: '搜索对话内容',
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: searchQuery.isEmpty
                                  ? null
                                  : IconButton(
                                      onPressed: () => onSearchChanged(''),
                                      icon: const Icon(Icons.close),
                                    ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: FilledButton.icon(
                          onPressed: onNewChat,
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                AppColors.primary.withValues(alpha: 0.12),
                            foregroundColor: AppColors.primary,
                            minimumSize: const Size.fromHeight(48),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                            ),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.add_comment_outlined),
                          label: const Text('新建对话'),
                        ),
                      ),
                      Expanded(
                        child: sessions.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.xl),
                                  child: Text(
                                    '还没有历史对话，先发出第一个问题吧。',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.subheadline.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  AppSpacing.base,
                                  0,
                                  AppSpacing.base,
                                  AppSpacing.xl,
                                ),
                                itemCount: sessions.length,
                                itemBuilder: (context, index) {
                                  final session = sessions[index];
                                  final isSelected =
                                      session.id == currentSessionId;
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppSpacing.sm,
                                    ),
                                    child: _AiSessionTile(
                                      session: session,
                                      isSelected: isSelected,
                                      onTap: () => onSessionTap(session.id),
                                      onDelete: () =>
                                          onDeleteSession(session.id),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiSessionTile extends StatelessWidget {
  final AiChatSession session;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _AiSessionTile({
    required this.session,
    required this.isSelected,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.subheadline.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.stackXs),
                  Text(
                    _updatedLabel(session.updatedAt),
                    style: AppTextStyles.caption1.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }

  String _updatedLabel(DateTime updatedAt) {
    final month = updatedAt.month.toString().padLeft(2, '0');
    final day = updatedAt.day.toString().padLeft(2, '0');
    final hour = updatedAt.hour.toString().padLeft(2, '0');
    final minute = updatedAt.minute.toString().padLeft(2, '0');
    return '$month-$day $hour:$minute';
  }
}

class AiChatBubble extends StatelessWidget {
  final AiChatMessage message;

  const AiChatBubble({
    super.key,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AiChatRole.user;
    final maxBubbleWidth = MediaQuery.sizeOf(context).width * 0.78;

    return Column(
      crossAxisAlignment:
          isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (!isUser)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withValues(alpha: 0.12),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    size: AppSpacing.base,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  '食光顾问',
                  style: AppTextStyles.caption1.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        Container(
          constraints: BoxConstraints(maxWidth: maxBubbleWidth),
          padding: const EdgeInsets.all(AppSpacing.base),
          decoration: BoxDecoration(
            color: isUser ? AppColors.primary : AppColors.cardBg,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(
                  isUser ? AppSpacing.radiusLg : AppSpacing.radiusMd),
              topRight: Radius.circular(
                  isUser ? AppSpacing.radiusMd : AppSpacing.radiusLg),
              bottomLeft:
                  Radius.circular(isUser ? AppSpacing.radiusLg : AppSpacing.sm),
              bottomRight:
                  Radius.circular(isUser ? AppSpacing.sm : AppSpacing.radiusLg),
            ),
            boxShadow: isUser ? null : AppShadows.card,
          ),
          child: Text(
            message.text,
            style: AppTextStyles.body.copyWith(
              color: isUser ? AppColors.cardBg : AppColors.textPrimary,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.stackXs),
        Text(
          _timeLabel(message.createdAt),
          style: AppTextStyles.caption1.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  String _timeLabel(DateTime createdAt) {
    final hour = createdAt.hour.toString().padLeft(2, '0');
    final minute = createdAt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class AiInputShell extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSend;
  final bool isSending;

  const AiInputShell({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSend,
    this.isSending = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.base,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg.withValues(alpha: 0.94),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _AiCircleIconButton(
            icon: Icons.auto_awesome_outlined,
            onTap: null,
            foregroundColor: AppColors.textSecondary,
            backgroundColor: AppColors.fill.withValues(alpha: 0.8),
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                border: Border.all(
                  color: AppColors.separator.withValues(alpha: 0.35),
                ),
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                decoration: InputDecoration(
                  hintText: '和顾问聊聊热量、饮食、运动恢复或减脂节奏',
                  hintStyle: AppTextStyles.subheadline.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  border: InputBorder.none,
                ),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textPrimary,
                ),
                minLines: 1,
                maxLines: 4,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          GestureDetector(
            onTap: (!hasText || isSending) ? null : onSend,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: (!hasText || isSending)
                    ? AppColors.textSecondary.withValues(alpha: 0.35)
                    : AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: isSending
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.base),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.cardBg,
                      ),
                    )
                  : const Icon(
                      Icons.arrow_upward,
                      color: AppColors.cardBg,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiCircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color? foregroundColor;
  final Color? backgroundColor;

  const _AiCircleIconButton({
    required this.icon,
    required this.onTap,
    this.foregroundColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? AppColors.fill.withValues(alpha: 0.65);
    final fg = foregroundColor ?? AppColors.textPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: fg, size: AppSpacing.xl),
      ),
    );
  }
}

class _QuickActionAccent {
  final Color color;
  final IconData icon;

  const _QuickActionAccent({
    required this.color,
    required this.icon,
  });
}

_QuickActionAccent _accentFor(String tag) {
  switch (tag) {
    case '热量':
      return const _QuickActionAccent(
        color: AppColors.primary,
        icon: Icons.local_fire_department,
      );
    case '饮食':
      return const _QuickActionAccent(
        color: AppColors.warning,
        icon: Icons.restaurant_menu,
      );
    case '饮水':
      return const _QuickActionAccent(
        color: AppColors.info,
        icon: Icons.water_drop,
      );
    case '恢复':
      return const _QuickActionAccent(
        color: AppColors.success,
        icon: Icons.fitness_center,
      );
    default:
      return const _QuickActionAccent(
        color: AppColors.primary,
        icon: Icons.auto_awesome,
      );
  }
}
