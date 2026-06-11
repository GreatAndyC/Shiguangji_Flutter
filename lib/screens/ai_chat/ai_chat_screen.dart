import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/design_system.dart';
import '../../models/user/user_profile.dart';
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
    final userName = _displayName(state);
    final isAiUnlocked = state.consentStatus == AiConsentStatus.accepted;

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
              Container(
                color: AppColors.background,
                child: SafeArea(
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
                              AiConversationCanvas(
                                hasMessages: state.hasMessages,
                                userName: userName,
                                briefing: state.briefing,
                                quickActions: state.quickActions,
                                messages: state.messages,
                                onQuickActionTap: isAiUnlocked
                                    ? viewModel.triggerQuickAction
                                    : (_) => viewModel.reopenConsent(),
                              ),
                              if (state.composeStatus ==
                                      AiComposeStatus.error &&
                                  state.errorMessage != null) ...[
                                const SizedBox(height: AppSpacing.base),
                                AppInlineErrorBanner(
                                  message: state.errorMessage!,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (state.consentStatus == AiConsentStatus.declined)
                        AiConsentReminderBanner(
                          onReviewTap: viewModel.reopenConsent,
                        ),
                      SafeArea(
                        top: false,
                        child: AiInputShell(
                          controller: _controller,
                          onChanged: viewModel.updateDraft,
                          onSend: isAiUnlocked ? viewModel.sendMessage : null,
                          isSending:
                              state.composeStatus == AiComposeStatus.sending,
                          enabled: isAiUnlocked,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              AiSessionDrawer(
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
              if (state.consentStatus == AiConsentStatus.required)
                AiConsentOverlay(
                  onAccept: viewModel.acceptConsent,
                  onDecline: viewModel.declineConsent,
                ),
            ],
          ),
      },
    );
  }

  String _displayName(AiChatViewState state) {
    final profile = state.profile;
    final nickname = (profile?.nickname ?? '').trim();
    if (nickname.isNotEmpty) {
      return nickname;
    }
    if (profile?.gender == UserGender.female) {
      return '女士';
    }
    return '先生';
  }
}
