import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../providers/providers.dart';
import '../../viewmodels/ai_chat_viewmodel.dart';
import '../../widgets/ai_chat_widgets.dart';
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
      body: switch (state.status) {
        AiChatPageStatus.loading => const SafeArea(child: AppLoadingView()),
        AiChatPageStatus.error => SafeArea(
            child: AppErrorView(
              message: state.errorMessage ?? 'AI 页面加载失败',
              onRetry: viewModel.load,
            ),
          ),
        _ => Stack(
            children: [
              SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    AiTopNavigationBar(
                      title: state.currentSessionTitle,
                      onMenuTap: viewModel.toggleSidebar,
                      onNewChatTap: viewModel.startNewChat,
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: FocusScope.of(context).unfocus,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.pageHorizontal,
                            AppSpacing.pageTop,
                            AppSpacing.pageHorizontal,
                            AppSpacing.huge,
                          ),
                          children: [
                            if (!state.hasMessages) ...[
                              AiBriefingCard(briefing: state.briefing),
                              const SizedBox(height: AppSpacing.sectionSpacing),
                              Text(
                                '快速开始',
                                style: AppTextStyles.footnote.copyWith(
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              ...state.quickActions.map((action) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: AppSpacing.base),
                                  child: AiQuickActionCard(
                                    action: action,
                                    onTap: () =>
                                        viewModel.triggerQuickAction(action),
                                  ),
                                );
                              }),
                            ] else ...[
                              AiBriefingCard(briefing: state.briefing),
                              const SizedBox(height: AppSpacing.sectionSpacing),
                              ...state.messages.map((message) {
                                return Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: AppSpacing.base),
                                  child: Align(
                                    alignment: message.role.name == 'user'
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: AiChatBubble(message: message),
                                  ),
                                );
                              }),
                            ],
                            if (state.composeStatus == AiComposeStatus.error &&
                                state.errorMessage != null) ...[
                              const SizedBox(height: AppSpacing.base),
                              AppInlineErrorBanner(
                                  message: state.errorMessage!),
                            ],
                          ],
                        ),
                      ),
                    ),
                    SafeArea(
                      top: false,
                      child: Padding(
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
                          isSending:
                              state.composeStatus == AiComposeStatus.sending,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: AiSessionDrawer(
                  key: ValueKey(state.sidebarStatus),
                  isVisible: state.sidebarStatus == AiSidebarStatus.visible,
                  currentSessionId: state.currentSessionId,
                  searchQuery: state.searchQuery,
                  sessions: state.visibleSessions,
                  onSearchChanged: viewModel.updateSearchQuery,
                  onClose: viewModel.hideSidebar,
                  onNewChat: viewModel.startNewChat,
                  onSessionTap: viewModel.selectSession,
                  onDeleteSession: viewModel.deleteSession,
                ),
              ),
            ],
          ),
      },
    );
  }
}
