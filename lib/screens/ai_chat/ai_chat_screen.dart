import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/ai_chat_viewmodel.dart';
import '../../widgets/ai_chat_widgets.dart';
import '../../widgets/app_section_card.dart';
import '../../widgets/page_state_views.dart';

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key});

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(aiChatViewModelProvider);
    final viewModel = ref.read(aiChatViewModelProvider.notifier);

    if (_controller.text != state.draft) {
      _controller.text = state.draft;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        title: const Text('AI 顾问'),
      ),
      body: switch (state.status) {
        AiChatPageStatus.loading => const AppLoadingView(),
        AiChatPageStatus.error => AppErrorView(
            message: state.errorMessage ?? 'AI 页面加载失败',
            onRetry: viewModel.load,
          ),
        _ => SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      AppSpacing.pageTop,
                      AppSpacing.pageHorizontal,
                      AppSpacing.pageHorizontal,
                    ),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xxl),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryLight],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusXl),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.auto_awesome,
                              color: AppColors.cardBg,
                              size: AppSpacing.huge,
                            ),
                            const SizedBox(height: AppSpacing.base),
                            Text(
                              '随时问我饮食、热量和减脂节奏',
                              style: AppTextStyles.title3.copyWith(
                                color: AppColors.cardBg,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '当前是演示版 UI，先提供高保真聊天体验，不接真实 AI 请求。',
                              style: AppTextStyles.subheadline.copyWith(
                                color: AppColors.cardBg.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      AppSectionCard(
                        title: '快速开始',
                        child: Wrap(
                          spacing: AppSpacing.base,
                          runSpacing: AppSpacing.base,
                          children: state.examplePrompts.map((prompt) {
                            return AiExampleChip(
                              label: prompt,
                              onTap: () {
                                viewModel.applyExamplePrompt(prompt);
                              },
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      AppSectionCard(
                        title: '对话预览',
                        child: Column(
                          children: state.messages.map((message) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.base,
                              ),
                              child: Align(
                                alignment: message.isUser
                                    ? Alignment.centerRight
                                    : Alignment.centerLeft,
                                child: AiChatBubble(
                                  isUser: message.isUser,
                                  text: message.text,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageHorizontal,
                    0,
                    AppSpacing.pageHorizontal,
                    AppSpacing.pageHorizontal,
                  ),
                  child: AiInputShell(
                    controller: _controller,
                    onChanged: viewModel.updateDraft,
                    onSend: viewModel.sendMessage,
                    isSending: state.composeStatus == AiComposeStatus.sending,
                  ),
                ),
                if (state.errorMessage != null &&
                    state.composeStatus == AiComposeStatus.error)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.pageHorizontal,
                      0,
                      AppSpacing.pageHorizontal,
                      AppSpacing.pageHorizontal,
                    ),
                    child: AppInlineErrorBanner(message: state.errorMessage!),
                  ),
              ],
            ),
          ),
      },
    );
  }
}
