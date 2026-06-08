import 'package:flutter/material.dart';

import '../config/design_system.dart';

class AiExampleChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const AiExampleChip({
    super.key,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.base,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        ),
        child: Text(
          label,
          style: AppTextStyles.subheadline.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class AiChatBubble extends StatelessWidget {
  final bool isUser;
  final String text;

  const AiChatBubble({
    super.key,
    required this.isUser,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final alignment =
        isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final bubbleColor =
        isUser ? AppColors.primary : AppColors.primary.withValues(alpha: 0.1);
    final textColor = isUser ? AppColors.cardBg : AppColors.textPrimary;

    return Column(
      crossAxisAlignment: alignment,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.all(AppSpacing.base),
          decoration: BoxDecoration(
            color: bubbleColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
          child: Text(
            text,
            style: AppTextStyles.body.copyWith(color: textColor),
          ),
        ),
      ],
    );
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
        children: [
          IconButton(
            onPressed: null,
            icon: const Icon(Icons.add_circle_outline),
            color: AppColors.textSecondary,
          ),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: '和食光机聊聊饮食、体重或计划',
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
            onTap: isSending ? null : onSend,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryLight],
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
