import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config/design_system.dart';
import '../models/ai/ai_chat_session.dart';
import '../viewmodels/ai_chat_viewmodel.dart';

class AiTopNavigationBar extends StatelessWidget {
  static const double _titleFontSize = 19;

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
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.huge,
        AppSpacing.xl,
        AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg.withValues(alpha: 0.96),
        border: Border(
          bottom: BorderSide(
            color: AppColors.separator.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Row(
        children: [
          _AiIconGhostButton(
            icon: Icons.menu,
            onTap: onMenuTap,
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.headline.copyWith(
                color: AppColors.textPrimary,
                fontSize: _titleFontSize,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
          ),
          _AiIconGhostButton(
            icon: Icons.edit_outlined,
            onTap: onNewChatTap,
          ),
        ],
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
    if (!hasMessages) {
      return _AiEmptyState(
        userName: userName,
        briefing: briefing,
        quickActions: quickActions,
        onQuickActionTap: onQuickActionTap,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiOverviewCard(
          briefing: briefing,
          compact: true,
        ),
        const SizedBox(height: AppSpacing.sectionSpacing),
        ...messages.map((message) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xl),
            child: Align(
              alignment: message.role == AiChatRole.user
                  ? Alignment.centerRight
                  : Alignment.centerLeft,
              child: AiChatBubble(message: message),
            ),
          );
        }),
      ],
    );
  }
}

class _AiEmptyState extends StatelessWidget {
  static const double _headlineFontSize = 27;

  final String userName;
  final AiDailyBriefing briefing;
  final List<AiQuickAction> quickActions;
  final ValueChanged<AiQuickAction> onQuickActionTap;

  const _AiEmptyState({
    required this.userName,
    required this.briefing,
    required this.quickActions,
    required this.onQuickActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: AppSpacing.xxl),
        const _AiHeroSparkles(),
        const SizedBox(height: AppSpacing.xl + AppSpacing.sm),
        Text(
          '$userName，今天想先看哪部分健康情况？',
          textAlign: TextAlign.center,
          maxLines: 2,
          style: AppTextStyles.largeTitle.copyWith(
            fontSize: _headlineFontSize,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
            height: 1.12,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        AiOverviewCard(briefing: briefing),
        const SizedBox(height: AppSpacing.sectionSpacing + AppSpacing.base),
        AiQuickActionPanel(
          actions: quickActions,
          onTap: onQuickActionTap,
        ),
      ],
    );
  }
}

class _AiHeroSparkles extends StatelessWidget {
  static const double _containerWidth = AppSpacing.huge * 3;
  static const double _containerHeight = AppSpacing.huge * 2 + AppSpacing.xxl;

  const _AiHeroSparkles();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _containerWidth,
      height: _containerHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
            top: AppSpacing.sm,
            left: AppSpacing.base,
            child: Icon(
              Icons.auto_awesome,
              size: 18,
              color: AppColors.primaryLight,
            ),
          ),
          const Positioned(
            top: 0,
            child: Icon(
              Icons.auto_awesome,
              size: 24,
              color: AppColors.primary,
            ),
          ),
          ShaderMask(
            shaderCallback: (bounds) {
              return const LinearGradient(
                colors: [AppColors.primaryLight, AppColors.danger],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ).createShader(bounds);
            },
            child: const Icon(
              Icons.auto_awesome,
              size: 72,
              color: AppColors.cardBg,
            ),
          ),
        ],
      ),
    );
  }
}

class AiOverviewCard extends StatelessWidget {
  final AiDailyBriefing briefing;
  final bool compact;

  const AiOverviewCard({
    super.key,
    required this.briefing,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final heroSize = compact
        ? AppSpacing.huge + AppSpacing.xxl + AppSpacing.sm
        : AppSpacing.huge * 2 + AppSpacing.sm;
    final heroIconSize = compact
        ? AppSpacing.xxl + AppSpacing.sm
        : AppSpacing.huge + AppSpacing.sm;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(compact ? AppSpacing.xl : AppSpacing.xxl),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Container(
            width: heroSize,
            height: heroSize,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(
              Icons.local_fire_department_rounded,
              size: heroIconSize,
              color: AppColors.cardBg,
            ),
          ),
          const SizedBox(width: AppSpacing.xl),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      TextSpan(
                        text: briefing.consumedCalories.toStringAsFixed(0),
                        style: AppTextStyles.title1.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(text: ' / '),
                      TextSpan(text: '${briefing.calorieTarget} kcal'),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
                  child: LinearProgressIndicator(
                    value: briefing.calorieProgress,
                    minHeight: 7,
                    backgroundColor: AppColors.fill,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.monitor_weight_outlined,
                    size: compact ? AppSpacing.base : AppSpacing.lg,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.stackSm),
                  Text(
                    '体重',
                    style: AppTextStyles.subheadline.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                briefing.currentWeightKg == null
                    ? '--'
                    : '${briefing.currentWeightKg!.toStringAsFixed(1)} kg',
                style: AppTextStyles.title3.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(width: AppSpacing.stackSm),
            Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
              size: AppSpacing.xxl,
            ),
          ],
        ],
      ),
    );
  }
}

class AiQuickActionPanel extends StatelessWidget {
  final List<AiQuickAction> actions;
  final ValueChanged<AiQuickAction> onTap;

  const AiQuickActionPanel({
    super.key,
    required this.actions,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxl,
        AppSpacing.xxl,
        AppSpacing.xxl,
        AppSpacing.xxl,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        children: [
          Text(
            '快捷提问',
            style: AppTextStyles.title2.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xl + AppSpacing.base),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: actions.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppSpacing.xl,
              crossAxisSpacing: AppSpacing.xl,
              childAspectRatio: 0.86,
            ),
            itemBuilder: (context, index) {
              final action = actions[index];
              return _AiQuickActionTile(
                action: action,
                onTap: () => onTap(action),
              );
            },
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            '可以直接点快捷问题，也可以自己输入。',
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiQuickActionTile extends StatelessWidget {
  static const double _tileArtSize = AppSpacing.huge * 3 + AppSpacing.md;
  static const double _titleFontSize = 18;

  final AiQuickAction action;
  final VoidCallback onTap;

  const _AiQuickActionTile({
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = _quickActionPaletteFor(action.tag);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _tileArtSize,
            height: _tileArtSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              gradient: LinearGradient(
                colors: [palette.color, palette.color.withValues(alpha: 0.82)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: palette.color.withValues(alpha: 0.22),
                  blurRadius: AppSpacing.xl,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              palette.icon,
              size: 44,
              color: AppColors.cardBg,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            action.title,
            textAlign: TextAlign.center,
            style: AppTextStyles.title2.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: _titleFontSize,
            ),
          ),
        ],
      ),
    );
  }
}

class AiSessionDrawer extends StatelessWidget {
  static const double _drawerWidth = 296;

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
                width: _drawerWidth,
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
                                  fontWeight: FontWeight.w700,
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
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.base,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: TextField(
                            onChanged: onSearchChanged,
                            decoration: InputDecoration(
                              hintText: '搜索对话内容',
                              hintStyle: AppTextStyles.subheadline.copyWith(
                                color: AppColors.textSecondary,
                              ),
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
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                            ),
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
  static const double _assistantAvatarSize = AppSpacing.xl + AppSpacing.base;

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
                  width: _assistantAvatarSize,
                  height: _assistantAvatarSize,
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
                isUser ? AppSpacing.radiusLg : AppSpacing.radiusMd,
              ),
              topRight: Radius.circular(
                isUser ? AppSpacing.radiusMd : AppSpacing.radiusLg,
              ),
              bottomLeft: Radius.circular(
                isUser ? AppSpacing.radiusLg : AppSpacing.sm,
              ),
              bottomRight: Radius.circular(
                isUser ? AppSpacing.sm : AppSpacing.radiusLg,
              ),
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

class AiConsentReminderBanner extends StatelessWidget {
  static const double _iconBoxSize =
      AppSpacing.huge + AppSpacing.sm + AppSpacing.stackXs;

  final VoidCallback onReviewTap;

  const AiConsentReminderBanner({
    super.key,
    required this.onReviewTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        0,
        AppSpacing.pageHorizontal,
        AppSpacing.base,
      ),
      padding: const EdgeInsets.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Container(
            width: _iconBoxSize,
            height: _iconBoxSize,
            decoration: BoxDecoration(
              color: AppColors.info.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: const Icon(
              Icons.lock_outline,
              color: AppColors.info,
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Text(
              '需要同意 AI 服务授权后，才能继续使用顾问对话与快捷提问。',
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          TextButton(
            onPressed: onReviewTap,
            child: Text(
              '查看授权',
              style: AppTextStyles.subheadline.copyWith(
                color: AppColors.info,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AiInputShell extends StatelessWidget {
  static const double _sendButtonSize = AppSpacing.huge + AppSpacing.xxl;

  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSend;
  final bool isSending;
  final bool enabled;

  const AiInputShell({
    super.key,
    required this.controller,
    this.onChanged,
    this.onSend,
    this.isSending = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageHorizontal,
        AppSpacing.base,
        AppSpacing.pageHorizontal,
        AppSpacing.base,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardBg.withValues(alpha: 0.96),
        border: Border(
          top: BorderSide(
            color: AppColors.separator.withValues(alpha: 0.5),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.base,
              ),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppSpacing.radiusXxl),
              ),
              child: TextField(
                controller: controller,
                enabled: enabled,
                onChanged: onChanged,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: enabled ? '可以问我饮食、运动或今日总结' : '同意 AI 授权后可开始提问',
                  hintStyle: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary.withValues(alpha: 0.82),
                  ),
                ),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.base),
          GestureDetector(
            onTap: (!enabled || !hasText || isSending) ? null : onSend,
            child: Container(
              width: _sendButtonSize,
              height: _sendButtonSize,
              decoration: BoxDecoration(
                color: (!enabled || !hasText || isSending)
                    ? AppColors.textSecondary.withValues(alpha: 0.42)
                    : AppColors.textSecondary,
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
                      Icons.arrow_upward_rounded,
                      color: AppColors.cardBg,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class AiConsentOverlay extends StatelessWidget {
  static const double _shieldSize = AppSpacing.huge + AppSpacing.xl;

  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const AiConsentOverlay({
    super.key,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.textPrimary.withValues(alpha: 0.5),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxxl),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 620,
            maxHeight: MediaQuery.sizeOf(context).height * 0.72,
          ),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            boxShadow: AppShadows.floating,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppSpacing.xxxl),
              Container(
                width: _shieldSize,
                height: _shieldSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.info, AppColors.premium],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  boxShadow: AppShadows.card,
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: AppColors.cardBg,
                  size: 28,
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                'AI 服务授权',
                style: AppTextStyles.title2.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xxl,
                    0,
                    AppSpacing.xxl,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _ConsentSection(
                        icon: Icons.keyboard_arrow_up_rounded,
                        title: '发送的数据',
                        body:
                            '为了提供 AI 识别和智能对话功能，我们需要将以下数据发送给第三方 AI 服务提供商（可能包括火山引擎、DeepSeek、OpenAI 等）：',
                        rows: [
                          _ConsentRowData(
                            icon: Icons.photo_outlined,
                            text: '您拍摄的食物照片',
                          ),
                          _ConsentRowData(
                            icon: Icons.chat_bubble_outline,
                            text: '您输入的健康问题',
                          ),
                          _ConsentRowData(
                            icon: Icons.person_outline,
                            text: '您的个人健康信息（如有提供）',
                          ),
                        ],
                      ),
                      _ConsentDivider(),
                      _ConsentSection(
                        icon: Icons.apartment_rounded,
                        title: '数据接收方',
                        body: '数据将发送给以下第三方 AI 服务提供商：',
                        rows: [
                          _ConsentRowData(
                            icon: Icons.cloud_outlined,
                            text: '火山引擎（字节跳动）- 图像识别',
                          ),
                          _ConsentRowData(
                            icon: Icons.memory_outlined,
                            text: 'DeepSeek / OpenAI - 智能对话',
                          ),
                        ],
                      ),
                      _ConsentDivider(),
                      _ConsentSection(
                        icon: Icons.verified_user_rounded,
                        title: '隐私保护',
                        body: '我们要求所有第三方 AI 服务提供商：',
                        rows: [
                          _ConsentRowData(
                            icon: Icons.verified_user_outlined,
                            text: '不对数据用于模型训练',
                          ),
                          _ConsentRowData(
                            icon: Icons.verified_user_outlined,
                            text: '在合理期限内保留后删除',
                          ),
                          _ConsentRowData(
                            icon: Icons.verified_user_outlined,
                            text: '提供与苹果隐私政策相当的保护',
                          ),
                        ],
                      ),
                      SizedBox(height: AppSpacing.base),
                      _ConsentLinkButton(),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  AppSpacing.xl,
                  AppSpacing.xxl,
                  AppSpacing.base,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: onAccept,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.info,
                          minimumSize: const Size.fromHeight(50),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                        ),
                        child: Text(
                          '同意并继续',
                          style: AppTextStyles.headline.copyWith(
                            color: AppColors.cardBg,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    TextButton(
                      onPressed: onDecline,
                      child: Text(
                        '不同意',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final List<_ConsentRowData> rows;

  const _ConsentSection({
    required this.icon,
    required this.title,
    required this.body,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: AppColors.textPrimary,
              size: AppSpacing.xl,
            ),
            const SizedBox(width: AppSpacing.base),
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.headline.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.base),
        Text(
          body,
          style: AppTextStyles.subheadline.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        ...rows.map((row) => _ConsentDataRow(data: row)),
      ],
    );
  }
}

class _ConsentDivider extends StatelessWidget {
  const _ConsentDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.base),
      child: Divider(
        color: AppColors.separator.withValues(alpha: 0.55),
        height: 1,
      ),
    );
  }
}

class _ConsentDataRow extends StatelessWidget {
  final _ConsentRowData data;

  const _ConsentDataRow({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.stackSm),
      child: Row(
        children: [
          Icon(
            data.icon,
            size: AppSpacing.md,
            color: AppColors.info.withValues(alpha: 0.72),
          ),
          const SizedBox(width: AppSpacing.base),
          Expanded(
            child: Text(
              data.text,
              style: AppTextStyles.caption1.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsentLinkButton extends StatelessWidget {
  const _ConsentLinkButton();

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _handleTap(context),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        alignment: Alignment.centerLeft,
      ),
      icon: const Icon(
        Icons.open_in_new_rounded,
        size: AppSpacing.xl,
        color: AppColors.info,
      ),
      label: Text(
        '了解更多关于隐私政策',
        style: AppTextStyles.subheadline.copyWith(
          color: AppColors.info,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void _handleTap(BuildContext context) {
    const privacyUrl = 'https://www.shiguangjiapp.com/privacy.html';
    Clipboard.setData(const ClipboardData(text: privacyUrl));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '隐私政策链接已复制，可在浏览器打开',
          style: AppTextStyles.subheadline.copyWith(color: AppColors.cardBg),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _ConsentRowData {
  final IconData icon;
  final String text;

  const _ConsentRowData({
    required this.icon,
    required this.text,
  });
}

class _AiIconGhostButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _AiIconGhostButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Icon(
          icon,
          color: AppColors.textPrimary,
          size: 28,
        ),
      ),
    );
  }
}

class _QuickActionPalette {
  final Color color;
  final IconData icon;

  const _QuickActionPalette({
    required this.color,
    required this.icon,
  });
}

_QuickActionPalette _quickActionPaletteFor(String tag) {
  switch (tag) {
    case '建议':
      return const _QuickActionPalette(
        color: AppColors.warning,
        icon: Icons.lightbulb_rounded,
      );
    case '皮肤':
      return const _QuickActionPalette(
        color: AppColors.danger,
        icon: Icons.sentiment_satisfied_alt_rounded,
      );
    case '饮食':
      return const _QuickActionPalette(
        color: AppColors.success,
        icon: Icons.eco_rounded,
      );
    case '总结':
      return const _QuickActionPalette(
        color: AppColors.info,
        icon: Icons.assignment_rounded,
      );
    default:
      return const _QuickActionPalette(
        color: AppColors.primary,
        icon: Icons.auto_awesome,
      );
  }
}
