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
      color: AppColors.cardBg.withValues(alpha: 0.92),
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.base,
          AppSpacing.xxl,
          AppSpacing.base,
          AppSpacing.base,
        ),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.separator),
          ),
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: onMenuTap,
              icon: const Icon(Icons.menu),
              color: AppColors.textPrimary,
            ),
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
            IconButton(
              onPressed: onNewChatTap,
              icon: const Icon(Icons.edit_square),
              color: AppColors.textPrimary,
            ),
          ],
        ),
      ),
    );
  }
}

class AiBriefingCard extends StatelessWidget {
  final AiDailyBriefing briefing;

  const AiBriefingCard({
    super.key,
    required this.briefing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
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
                width: AppSpacing.huge + AppSpacing.base,
                height: AppSpacing.huge + AppSpacing.base,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: AppSpacing.base),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '今日健康简报',
                      style: AppTextStyles.caption1.copyWith(
                        color: AppColors.primaryLight,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.stackXs),
                    Text(
                      briefing.greeting,
                      style: AppTextStyles.headline.copyWith(
                        color: AppColors.cardBg,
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
              color: AppColors.cardBg.withValues(alpha: 0.86),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _BriefingLine(text: briefing.calorieSummary),
          const SizedBox(height: AppSpacing.sm),
          _BriefingLine(text: briefing.waterSummary),
          const SizedBox(height: AppSpacing.sm),
          _BriefingLine(text: briefing.exerciseSummary),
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
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      onTap: onTap,
      child: Ink(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          boxShadow: AppShadows.card,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
    if (!isVisible) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onClose,
            child: Container(
              color: AppColors.textPrimary.withValues(alpha: 0.18),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: 304,
            height: double.infinity,
            color: AppColors.cardBg,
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
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          borderSide: BorderSide.none,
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
                              final isSelected = session.id == currentSessionId;
                              return Padding(
                                padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm),
                                child: _AiSessionTile(
                                  session: session,
                                  isSelected: isSelected,
                                  onTap: () => onSessionTap(session.id),
                                  onDelete: () => onDeleteSession(session.id),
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
      ],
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
    final alignment =
        isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor = isUser ? AppColors.primary : AppColors.cardBg;
    final textColor = isUser ? AppColors.cardBg : AppColors.textPrimary;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 320),
          padding: const EdgeInsets.all(AppSpacing.base),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            boxShadow: isUser ? null : AppShadows.card,
          ),
          child: Text(
            message.text,
            style: AppTextStyles.body.copyWith(
              color: textColor,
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
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.base,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.fill.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
            ),
            child: const Icon(
              Icons.auto_awesome_outlined,
              size: AppSpacing.xl,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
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
          GestureDetector(
            onTap: (!hasText || isSending) ? null : onSend,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: (!hasText || isSending)
                      ? [
                          AppColors.textSecondary.withValues(alpha: 0.5),
                          AppColors.textSecondary.withValues(alpha: 0.4),
                        ]
                      : const [AppColors.primary, AppColors.primaryLight],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: AppShadows.floating,
              ),
              child: isSending
                  ? const Padding(
                      padding: EdgeInsets.all(AppSpacing.base),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.cardBg,
                      ),
                    )
                  : const Icon(Icons.arrow_upward, color: AppColors.cardBg),
            ),
          ),
        ],
      ),
    );
  }
}
