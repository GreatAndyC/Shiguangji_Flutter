import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/core/exercise_record.dart';
import '../models/core/food_record.dart';
import '../models/core/water_log.dart';
import '../models/user/user_profile.dart';
import '../services/local_advisor_service.dart';
import '../services/local_db.dart';

enum AiChatPageStatus { idle, loading, success, error, empty }

enum AiComposeStatus { idle, sending, error }

class AiPreviewMessage {
  final bool isUser;
  final String text;

  const AiPreviewMessage({
    required this.isUser,
    required this.text,
  });
}

class AiChatViewState {
  final AiChatPageStatus status;
  final AiComposeStatus composeStatus;
  final List<String> examplePrompts;
  final List<AiPreviewMessage> messages;
  final String draft;
  final UserProfile? profile;
  final List<FoodRecord> todayFoodRecords;
  final List<WaterLog> todayWaterLogs;
  final List<ExerciseRecord> todayExerciseRecords;
  final String? errorMessage;

  const AiChatViewState({
    this.status = AiChatPageStatus.idle,
    this.composeStatus = AiComposeStatus.idle,
    this.examplePrompts = const [],
    this.messages = const [],
    this.draft = '',
    this.profile,
    this.todayFoodRecords = const [],
    this.todayWaterLogs = const [],
    this.todayExerciseRecords = const [],
    this.errorMessage,
  });

  AiChatViewState copyWith({
    AiChatPageStatus? status,
    AiComposeStatus? composeStatus,
    List<String>? examplePrompts,
    List<AiPreviewMessage>? messages,
    String? draft,
    UserProfile? profile,
    List<FoodRecord>? todayFoodRecords,
    List<WaterLog>? todayWaterLogs,
    List<ExerciseRecord>? todayExerciseRecords,
    String? errorMessage,
  }) {
    return AiChatViewState(
      status: status ?? this.status,
      composeStatus: composeStatus ?? this.composeStatus,
      examplePrompts: examplePrompts ?? this.examplePrompts,
      messages: messages ?? this.messages,
      draft: draft ?? this.draft,
      profile: profile ?? this.profile,
      todayFoodRecords: todayFoodRecords ?? this.todayFoodRecords,
      todayWaterLogs: todayWaterLogs ?? this.todayWaterLogs,
      todayExerciseRecords: todayExerciseRecords ?? this.todayExerciseRecords,
      errorMessage: errorMessage,
    );
  }
}

class AiChatViewModel extends StateNotifier<AiChatViewState> {
  AiChatViewModel() : super(const AiChatViewState()) {
    load();
  }

  Future<void> load() async {
    state = state.copyWith(
      status: AiChatPageStatus.loading,
      errorMessage: null,
    );

    try {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      state = AiChatViewState(
        status: AiChatPageStatus.success,
        composeStatus: AiComposeStatus.idle,
        examplePrompts: const [
          '帮我看看今天的热量还差多少？',
          '晚餐想吃面，怎么搭配更均衡？',
          '最近体重波动正常吗？',
          '给我一个明天的轻断食建议。',
        ],
        messages: const [
          AiPreviewMessage(
            isUser: false,
            text: '我是你的饮食顾问。你可以问我热量、营养搭配、减脂节奏和饮食计划。',
          ),
        ],
        profile: LocalDbService.getUserProfile(),
        todayFoodRecords: LocalDbService.getFoodRecordsByDate(today),
        todayWaterLogs: LocalDbService.getWaterLogsByDate(today),
        todayExerciseRecords: LocalDbService.getExerciseRecordsByDate(today),
      );
    } catch (error) {
      state = state.copyWith(
        status: AiChatPageStatus.error,
        errorMessage: 'AI 页面加载失败，请稍后重试',
      );
    }
  }

  void updateDraft(String value) {
    state = state.copyWith(
      draft: value,
      composeStatus: AiComposeStatus.idle,
      errorMessage: null,
    );
  }

  void applyExamplePrompt(String value) {
    state = state.copyWith(draft: value);
  }

  Future<void> sendMessage() async {
    final prompt = state.draft.trim();
    if (prompt.isEmpty) {
      state = state.copyWith(
        composeStatus: AiComposeStatus.error,
        errorMessage: '先输入一个问题再发送',
      );
      return;
    }

    final userMessage = AiPreviewMessage(
      isUser: true,
      text: prompt,
    );

    state = state.copyWith(
      composeStatus: AiComposeStatus.sending,
      draft: '',
      errorMessage: null,
      messages: [...state.messages, userMessage],
    );

    try {
      final reply = LocalAdvisorService.buildReply(
        prompt: prompt,
        profile: state.profile,
        foodRecords: state.todayFoodRecords,
        waterLogs: state.todayWaterLogs,
        exerciseRecords: state.todayExerciseRecords,
      );

      state = state.copyWith(
        composeStatus: AiComposeStatus.idle,
        messages: [
          ...state.messages,
          AiPreviewMessage(isUser: false, text: reply),
        ],
      );
    } catch (error) {
      state = state.copyWith(
        composeStatus: AiComposeStatus.error,
        errorMessage: '生成建议失败，请稍后重试',
      );
    }
  }
}
