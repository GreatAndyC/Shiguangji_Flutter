import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/ai/ai_chat_session.dart';
import '../models/core/exercise_record.dart';
import '../models/core/food_record.dart';
import '../models/core/water_log.dart';
import '../models/user/user_profile.dart';
import '../services/local_advisor_service.dart';
import '../services/local_db.dart';

enum AiChatPageStatus { idle, loading, success, error }

enum AiComposeStatus { idle, sending, error }

enum AiSidebarStatus { hidden, visible }

enum AiConsentStatus { required, accepted, declined }

class AiQuickAction {
  final String title;
  final String description;
  final String prompt;
  final String tag;

  const AiQuickAction({
    required this.title,
    required this.description,
    required this.prompt,
    required this.tag,
  });
}

class AiDailyBriefing {
  final String greeting;
  final String summary;
  final String calorieSummary;
  final String waterSummary;
  final String exerciseSummary;
  final String recommendation;
  final double consumedCalories;
  final int calorieTarget;
  final double calorieProgress;
  final double? currentWeightKg;

  const AiDailyBriefing({
    required this.greeting,
    required this.summary,
    required this.calorieSummary,
    required this.waterSummary,
    required this.exerciseSummary,
    required this.recommendation,
    required this.consumedCalories,
    required this.calorieTarget,
    required this.calorieProgress,
    required this.currentWeightKg,
  });
}

class AiChatViewState {
  final AiChatPageStatus status;
  final AiComposeStatus composeStatus;
  final AiSidebarStatus sidebarStatus;
  final AiConsentStatus consentStatus;
  final List<AiQuickAction> quickActions;
  final List<AiChatSession> sessions;
  final List<AiChatSession> visibleSessions;
  final String currentSessionId;
  final String currentSessionTitle;
  final List<AiChatMessage> messages;
  final String searchQuery;
  final String draft;
  final UserProfile? profile;
  final AiDailyBriefing briefing;
  final List<FoodRecord> todayFoodRecords;
  final List<WaterLog> todayWaterLogs;
  final List<ExerciseRecord> todayExerciseRecords;
  final String? errorMessage;

  const AiChatViewState({
    this.status = AiChatPageStatus.idle,
    this.composeStatus = AiComposeStatus.idle,
    this.sidebarStatus = AiSidebarStatus.hidden,
    this.consentStatus = AiConsentStatus.required,
    this.quickActions = const [],
    this.sessions = const [],
    this.visibleSessions = const [],
    this.currentSessionId = '',
    this.currentSessionTitle = '新对话',
    this.messages = const [],
    this.searchQuery = '',
    this.draft = '',
    this.profile,
    this.briefing = const AiDailyBriefing(
      greeting: '',
      summary: '',
      calorieSummary: '',
      waterSummary: '',
      exerciseSummary: '',
      recommendation: '',
      consumedCalories: 0,
      calorieTarget: 2000,
      calorieProgress: 0,
      currentWeightKg: null,
    ),
    this.todayFoodRecords = const [],
    this.todayWaterLogs = const [],
    this.todayExerciseRecords = const [],
    this.errorMessage,
  });

  bool get hasMessages => messages.isNotEmpty;

  AiChatViewState copyWith({
    AiChatPageStatus? status,
    AiComposeStatus? composeStatus,
    AiSidebarStatus? sidebarStatus,
    AiConsentStatus? consentStatus,
    List<AiQuickAction>? quickActions,
    List<AiChatSession>? sessions,
    List<AiChatSession>? visibleSessions,
    String? currentSessionId,
    String? currentSessionTitle,
    List<AiChatMessage>? messages,
    String? searchQuery,
    String? draft,
    UserProfile? profile,
    AiDailyBriefing? briefing,
    List<FoodRecord>? todayFoodRecords,
    List<WaterLog>? todayWaterLogs,
    List<ExerciseRecord>? todayExerciseRecords,
    String? errorMessage,
  }) {
    return AiChatViewState(
      status: status ?? this.status,
      composeStatus: composeStatus ?? this.composeStatus,
      sidebarStatus: sidebarStatus ?? this.sidebarStatus,
      consentStatus: consentStatus ?? this.consentStatus,
      quickActions: quickActions ?? this.quickActions,
      sessions: sessions ?? this.sessions,
      visibleSessions: visibleSessions ?? this.visibleSessions,
      currentSessionId: currentSessionId ?? this.currentSessionId,
      currentSessionTitle: currentSessionTitle ?? this.currentSessionTitle,
      messages: messages ?? this.messages,
      searchQuery: searchQuery ?? this.searchQuery,
      draft: draft ?? this.draft,
      profile: profile ?? this.profile,
      briefing: briefing ?? this.briefing,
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
      final profile = LocalDbService.getUserProfile();
      final foodRecords = LocalDbService.getFoodRecordsByDate(today);
      final waterLogs = LocalDbService.getWaterLogsByDate(today);
      final exerciseRecords = LocalDbService.getExerciseRecordsByDate(today);
      final latestWeightRecord =
          LocalDbService.getRecentWeightRecords(limit: 1);
      final sessions = LocalDbService.getAllAiChatSessions();
      final hasAiConsent = LocalDbService.getAiConsentGranted();
      final currentSessionId = _resolveCurrentSessionId(
        currentSessionId: state.currentSessionId,
        sessions: sessions,
      );
      final currentSession = _findSession(sessions, currentSessionId);

      state = AiChatViewState(
        status: AiChatPageStatus.success,
        composeStatus: AiComposeStatus.idle,
        sidebarStatus: state.sidebarStatus,
        consentStatus:
            hasAiConsent ? AiConsentStatus.accepted : AiConsentStatus.required,
        quickActions: _buildQuickActions(),
        sessions: sessions,
        visibleSessions: _filterSessions(sessions, state.searchQuery),
        currentSessionId: currentSessionId,
        currentSessionTitle: currentSession?.title ?? '新对话',
        messages: currentSession?.messages ?? const [],
        searchQuery: state.searchQuery,
        draft: state.draft,
        profile: profile,
        briefing: _buildBriefing(
          profile: profile,
          foodRecords: foodRecords,
          waterLogs: waterLogs,
          exerciseRecords: exerciseRecords,
          currentWeightKg: latestWeightRecord.isNotEmpty
              ? latestWeightRecord.first.weight
              : profile?.weightKg,
        ),
        todayFoodRecords: foodRecords,
        todayWaterLogs: waterLogs,
        todayExerciseRecords: exerciseRecords,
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

  void updateSearchQuery(String value) {
    state = state.copyWith(
      searchQuery: value,
      visibleSessions: _filterSessions(state.sessions, value),
    );
  }

  void showSidebar() {
    state = state.copyWith(sidebarStatus: AiSidebarStatus.visible);
  }

  void hideSidebar() {
    state = state.copyWith(sidebarStatus: AiSidebarStatus.hidden);
  }

  void toggleSidebar() {
    state = state.copyWith(
      sidebarStatus: state.sidebarStatus == AiSidebarStatus.visible
          ? AiSidebarStatus.hidden
          : AiSidebarStatus.visible,
    );
  }

  void startNewChat() {
    state = state.copyWith(
      currentSessionId: '',
      currentSessionTitle: '新对话',
      messages: const [],
      draft: '',
      composeStatus: AiComposeStatus.idle,
      errorMessage: null,
      sidebarStatus: AiSidebarStatus.hidden,
    );
  }

  void selectSession(String sessionId) {
    final session = _findSession(state.sessions, sessionId);
    if (session == null) {
      return;
    }

    state = state.copyWith(
      currentSessionId: session.id,
      currentSessionTitle: session.title,
      messages: session.messages,
      sidebarStatus: AiSidebarStatus.hidden,
      composeStatus: AiComposeStatus.idle,
      errorMessage: null,
    );
  }

  Future<void> deleteSession(String sessionId) async {
    try {
      await LocalDbService.deleteAiChatSession(sessionId);
      final remainingSessions = state.sessions
          .where((session) => session.id != sessionId)
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      final nextCurrentSessionId = state.currentSessionId == sessionId
          ? (remainingSessions.isNotEmpty ? remainingSessions.first.id : '')
          : state.currentSessionId;
      final nextCurrentSession =
          _findSession(remainingSessions, nextCurrentSessionId);

      state = state.copyWith(
        sessions: remainingSessions,
        visibleSessions: _filterSessions(remainingSessions, state.searchQuery),
        currentSessionId: nextCurrentSessionId,
        currentSessionTitle: nextCurrentSession?.title ?? '新对话',
        messages: nextCurrentSession?.messages ?? const [],
        sidebarStatus: remainingSessions.isEmpty
            ? AiSidebarStatus.hidden
            : state.sidebarStatus,
      );
    } catch (error) {
      state = state.copyWith(
        composeStatus: AiComposeStatus.error,
        errorMessage: '删除会话失败，请稍后重试',
      );
    }
  }

  Future<void> acceptConsent() async {
    await LocalDbService.saveAiConsentGranted(true);
    state = state.copyWith(
      consentStatus: AiConsentStatus.accepted,
      errorMessage: null,
    );
  }

  Future<void> declineConsent() async {
    await LocalDbService.saveAiConsentGranted(false);
    state = state.copyWith(
      consentStatus: AiConsentStatus.declined,
      draft: '',
      composeStatus: AiComposeStatus.idle,
      errorMessage: null,
    );
  }

  void reopenConsent() {
    state = state.copyWith(
      consentStatus: AiConsentStatus.required,
      errorMessage: null,
    );
  }

  Future<void> triggerQuickAction(AiQuickAction action) async {
    state = state.copyWith(draft: action.prompt);
    await sendMessage(forcedPrompt: action.prompt);
  }

  Future<void> sendMessage({String? forcedPrompt}) async {
    final prompt = (forcedPrompt ?? state.draft).trim();
    if (prompt.isEmpty) {
      state = state.copyWith(
        composeStatus: AiComposeStatus.error,
        errorMessage: '先输入一个问题再发送',
      );
      return;
    }

    final now = DateTime.now();
    final sessionId = state.currentSessionId.isNotEmpty
        ? state.currentSessionId
        : 'session_${now.microsecondsSinceEpoch}';
    final userMessage = AiChatMessage(
      id: 'user_${now.microsecondsSinceEpoch}',
      role: AiChatRole.user,
      text: prompt,
      createdAt: now,
    );
    final baseSession = _findSession(state.sessions, sessionId) ??
        AiChatSession(
          id: sessionId,
          title: _buildSessionTitle(prompt),
          createdAt: now,
          updatedAt: now,
          messages: const [],
        );
    final optimisticMessages = [...baseSession.messages, userMessage];

    state = state.copyWith(
      composeStatus: AiComposeStatus.sending,
      currentSessionId: sessionId,
      currentSessionTitle: baseSession.title,
      draft: '',
      errorMessage: null,
      messages: optimisticMessages,
      sidebarStatus: AiSidebarStatus.hidden,
    );

    try {
      await Future<void>.delayed(const Duration(milliseconds: 200));

      final reply = LocalAdvisorService.buildReply(
        prompt: prompt,
        profile: state.profile,
        foodRecords: state.todayFoodRecords,
        waterLogs: state.todayWaterLogs,
        exerciseRecords: state.todayExerciseRecords,
      );
      final assistantMessage = AiChatMessage(
        id: 'assistant_${DateTime.now().microsecondsSinceEpoch}',
        role: AiChatRole.assistant,
        text: reply,
        createdAt: DateTime.now(),
      );
      final updatedSession = baseSession.copyWith(
        updatedAt: DateTime.now(),
        messages: [...optimisticMessages, assistantMessage],
      );

      await LocalDbService.saveAiChatSession(updatedSession);

      final updatedSessions = [
        updatedSession,
        ...state.sessions.where((session) => session.id != updatedSession.id),
      ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      state = state.copyWith(
        composeStatus: AiComposeStatus.idle,
        sessions: updatedSessions,
        visibleSessions: _filterSessions(updatedSessions, state.searchQuery),
        currentSessionId: updatedSession.id,
        currentSessionTitle: updatedSession.title,
        messages: updatedSession.messages,
      );
    } catch (error) {
      state = state.copyWith(
        composeStatus: AiComposeStatus.error,
        errorMessage: '生成建议失败，请稍后重试',
      );
    }
  }

  List<AiQuickAction> _buildQuickActions() {
    return const [
      AiQuickAction(
        title: '健康建议',
        description: '根据今天的饮食和运动给出建议',
        prompt: '根据我今天的记录，给我一些健康建议。',
        tag: '建议',
      ),
      AiQuickAction(
        title: '皮肤状态',
        description: '看看饮食和作息会不会影响皮肤',
        prompt: '结合我今天的记录，皮肤状态需要注意什么？',
        tag: '皮肤',
      ),
      AiQuickAction(
        title: '饮食复盘',
        description: '快速回顾今天饮食结构是否均衡',
        prompt: '帮我复盘一下今天的饮食结构。',
        tag: '饮食',
      ),
      AiQuickAction(
        title: '今日总结',
        description: '总结今天的热量、饮水和运动情况',
        prompt: '总结一下我今天的健康记录。',
        tag: '总结',
      ),
    ];
  }

  List<AiChatSession> _filterSessions(
    List<AiChatSession> sessions,
    String searchQuery,
  ) {
    final keyword = searchQuery.trim().toLowerCase();
    if (keyword.isEmpty) {
      return sessions;
    }

    return sessions.where((session) {
      final inTitle = session.title.toLowerCase().contains(keyword);
      final inMessages = session.messages.any(
        (message) => message.text.toLowerCase().contains(keyword),
      );
      return inTitle || inMessages;
    }).toList();
  }

  String _resolveCurrentSessionId({
    required String currentSessionId,
    required List<AiChatSession> sessions,
  }) {
    if (sessions.isEmpty) {
      return '';
    }
    if (currentSessionId.isEmpty) {
      return sessions.first.id;
    }
    final hasCurrent =
        sessions.any((session) => session.id == currentSessionId);
    return hasCurrent ? currentSessionId : sessions.first.id;
  }

  AiChatSession? _findSession(List<AiChatSession> sessions, String sessionId) {
    for (final session in sessions) {
      if (session.id == sessionId) {
        return session;
      }
    }
    return null;
  }

  AiDailyBriefing _buildBriefing({
    required UserProfile? profile,
    required List<FoodRecord> foodRecords,
    required List<WaterLog> waterLogs,
    required List<ExerciseRecord> exerciseRecords,
    required double? currentWeightKg,
  }) {
    final userName = (profile?.nickname ?? '').trim().isNotEmpty
        ? profile!.nickname.trim()
        : '你';
    final calorieTarget = profile?.dailyCalorieTarget ?? 2000;
    final waterTarget = profile?.dailyWaterTarget ?? 2000;
    final consumedCalories = foodRecords.fold<double>(
      0,
      (sum, record) => sum + record.calories,
    );
    final waterTotal = waterLogs.fold<int>(
      0,
      (sum, log) => sum + log.amountMl,
    );
    final exerciseCalories = exerciseRecords.fold<double>(
      0,
      (sum, record) => sum + record.caloriesBurned,
    );
    final exerciseMinutes = exerciseRecords.fold<int>(
      0,
      (sum, record) => sum + record.durationMinutes,
    );
    final remainingCalories = calorieTarget - consumedCalories;
    final remainingWater = waterTarget - waterTotal;
    final calorieProgress = calorieTarget == 0
        ? 0.0
        : (consumedCalories / calorieTarget).clamp(0, 1).toDouble();
    final recommendation = remainingCalories > 400
        ? '今天热量空间还比较充足，下一餐优先补蛋白质和蔬菜，避免随手吃高糖零食。'
        : remainingCalories > 0
            ? '今天已经接近目标，接下来建议清淡一点，主食和油脂都收一收。'
            : '今天热量已经超出目标，晚些时候尽量不再追加高热量加餐。';

    return AiDailyBriefing(
      greeting: '$userName，今天继续把记录走稳就很好。',
      summary:
          '你今天已经记录了 ${foodRecords.length} 餐、${waterLogs.length} 次饮水、${exerciseRecords.length} 次运动。',
      calorieSummary: remainingCalories >= 0
          ? '已摄入 ${consumedCalories.toStringAsFixed(0)} / $calorieTarget kcal，还剩 ${remainingCalories.toStringAsFixed(0)} kcal。'
          : '已摄入 ${consumedCalories.toStringAsFixed(0)} / $calorieTarget kcal，已超出 ${remainingCalories.abs().toStringAsFixed(0)} kcal。'
              '',
      waterSummary: remainingWater > 0
          ? '已喝水 $waterTotal / $waterTarget ml，还差 $remainingWater ml。'
          : '已喝水 $waterTotal / $waterTarget ml，今天饮水目标已完成。',
      exerciseSummary: exerciseRecords.isEmpty
          ? '今天还没有运动记录，可以考虑安排 20 到 30 分钟轻运动。'
          : '今天累计运动 $exerciseMinutes 分钟，约消耗 ${exerciseCalories.toStringAsFixed(0)} kcal。',
      recommendation: recommendation,
      consumedCalories: consumedCalories,
      calorieTarget: calorieTarget,
      calorieProgress: calorieProgress,
      currentWeightKg: currentWeightKg,
    );
  }

  String _buildSessionTitle(String prompt) {
    final normalized = prompt.replaceAll('\n', ' ').trim();
    if (normalized.length <= 16) {
      return normalized;
    }
    return '${normalized.substring(0, 16)}...';
  }
}
