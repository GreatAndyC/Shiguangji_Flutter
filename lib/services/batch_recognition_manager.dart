import 'dart:async';
import 'package:flutter/foundation.dart';
import 'smart_recognition_service.dart';
import 'notification_manager.dart';

/// Batch Recognition Manager
/// Manages multi-image queue processing, background persistence, and result handling
class BatchRecognitionManager extends ChangeNotifier {
  static final BatchRecognitionManager shared = BatchRecognitionManager();

  // MARK: - State

  final List<SelectedFoodItem> _draftRecords = [];
  bool _isProcessing = false;
  int _totalImagesCount = 0;
  int _processedCount = 0;
  String _currentThinkingLog = '';

  ProcessingPhase _currentPhase = ProcessingPhase.idle;
  DateTime? _phaseStartTime;
  double _elapsedSeconds = 0;
  Timer? _timerTask;

  final List<_ProcessingItem> _processingQueue = [];

  // Throttle state
  String _logBuffer = '';
  double _lastLogUpdateTime = 0;

  // MARK: - Getters

  List<SelectedFoodItem> get draftRecords => _draftRecords;
  bool get isProcessing => _isProcessing;
  int get totalImagesCount => _totalImagesCount;
  int get processedCount => _processedCount;
  String get currentThinkingLog => _currentThinkingLog;
  ProcessingPhase get currentPhase => _currentPhase;
  double get elapsedSeconds => _elapsedSeconds;

  double get progress {
    if (_totalImagesCount <= 0) return 0;
    return _processedCount / _totalImagesCount;
  }

  BatchRecognitionManager();

  // MARK: - Public Methods

  /// Add images to processing queue
  Future<void> addToQueue({
    required List<Uint8List> imageBytesList,
    DateTime? captureTime,
  }) async {
    if (imageBytesList.isEmpty) return;

    // Request notification permission
    NotificationManager.shared.requestPermission();

    for (final imageBytes in imageBytesList) {
      _processingQueue.add(_ProcessingItem(
        imageBytes: imageBytes,
        captureTime: captureTime ?? DateTime.now(),
      ));
      _totalImagesCount++;
    }

    if (!_isProcessing) {
      _startProcessing();
    }

    notifyListeners();
  }

  /// Clear all drafts
  void clearDrafts() {
    _draftRecords.clear();
    notifyListeners();
  }

  /// Remove draft at index
  void removeDraftAt(int index) {
    if (index >= 0 && index < _draftRecords.length) {
      _draftRecords.removeAt(index);
      notifyListeners();
    }
  }

  /// Remove draft by ID
  void removeDraftById(String id) {
    _draftRecords.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  /// Skip remaining images
  void skipRemainingImages() {
    if (!_isProcessing) return;

    // Convert remaining queue items to unprocessed drafts
    for (final item in _processingQueue) {
      _draftRecords.add(SelectedFoodItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: '未识别图片',
        quantity: 100,
        calories: 0,
        carbs: 0,
        protein: 0,
        fat: 0,
        imageBytes: item.imageBytes,
        captureTime: item.captureTime,
        needsReview: true,
      ));
    }

    _processingQueue.clear();
    _cancelProcessing();
    _resetProgress();

    debugPrint('Skipped ${_processingQueue.length} queued images');
  }

  // MARK: - Timer Control

  void _startTimer(ProcessingPhase phase) {
    _currentPhase = phase;
    _phaseStartTime = DateTime.now();
    _elapsedSeconds = 0;

    _timerTask?.cancel();
    _timerTask = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_phaseStartTime != null) {
        _elapsedSeconds = DateTime.now().difference(_phaseStartTime!).inMilliseconds / 1000.0;
        notifyListeners();
      }
    });
  }

  void _switchPhase(ProcessingPhase phase) {
    _currentPhase = phase;
    _phaseStartTime = DateTime.now();
    _elapsedSeconds = 0;
    notifyListeners();
  }

  void _stopTimer() {
    _timerTask?.cancel();
    _timerTask = null;
    _currentPhase = ProcessingPhase.idle;
    _phaseStartTime = null;
    _elapsedSeconds = 0;
  }

  // MARK: - Core Logic

  Future<void> _startProcessing() async {
    if (_processingQueue.isEmpty) {
      _isProcessing = false;
      return;
    }

    _isProcessing = true;
    notifyListeners();

    while (_processingQueue.isNotEmpty) {
      final item = _processingQueue.removeAt(0);
      _currentThinkingLog = '';

      _startTimer(ProcessingPhase.preparing);

      try {
        // Recognition with retry (max 3 attempts)
        SmartFoodResult? result;
        Exception? lastError;

        for (int attempt = 0; attempt <= 2; attempt++) {
          if (attempt > 0) {
            debugPrint('Retry attempt $attempt');
            await Future.delayed(const Duration(seconds: 2));
          }

          _switchPhase(ProcessingPhase.uploading);

          try {
            result = await SmartRecognitionService.shared.identify(
              imageBytes: item.imageBytes,
              onThink: _appendThinkingLog,
            );
            break;
          } catch (e) {
            lastError = e as Exception?;
            debugPrint('Recognition attempt ${attempt + 1} failed: $e');
          }
        }

        if (result != null) {
          _draftRecords.add(SelectedFoodItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: result.name,
            quantity: result.estimatedWeight ?? 100,
            calories: result.baseNutrients?.calories.toInt() ?? 0,
            carbs: result.baseNutrients?.carbs.toInt() ?? 0,
            protein: result.baseNutrients?.protein.toInt() ?? 0,
            fat: result.baseNutrients?.fat.toInt() ?? 0,
            imageBytes: item.imageBytes,
            captureTime: item.captureTime,
            thinkingProcess: result.thinking,
          ));
        } else {
          _draftRecords.add(SelectedFoodItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: lastError?.toString() ?? '识别失败',
            quantity: 100,
            calories: 0,
            carbs: 0,
            protein: 0,
            fat: 0,
            imageBytes: item.imageBytes,
            captureTime: item.captureTime,
            needsReview: true,
          ));
        }

        _processedCount++;
      } catch (e) {
        debugPrint('Recognition error: $e');
        _draftRecords.add(SelectedFoodItem(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          name: '识别失败 (需人工确认)',
          quantity: 100,
          calories: 0,
          carbs: 0,
          protein: 0,
          fat: 0,
          imageBytes: item.imageBytes,
          captureTime: item.captureTime,
          needsReview: true,
        ));
        _processedCount++;
      }

      _flushThinkingLog();
      notifyListeners();

      // Delay between requests to avoid rate limiting
      await Future.delayed(const Duration(milliseconds: 500));
    }

    // Completion
    _stopTimer();
    _isProcessing = false;
    _totalImagesCount = 0;
    _processedCount = 0;

    // Send completion notification
    NotificationManager.shared.sendNotification(
      title: '识别完成',
      body: '已成功识别 ${_draftRecords.length} 个食物',
    );

    notifyListeners();
  }

  void _cancelProcessing() {
    _isProcessing = false;
    _stopTimer();
    notifyListeners();
  }

  void _resetProgress() {
    _totalImagesCount = 0;
    _processedCount = 0;
    notifyListeners();
  }

  // MARK: - Thinking Log

  void _appendThinkingLog(String text) {
    _logBuffer += text;
    final now = DateTime.now().millisecondsSinceEpoch / 1000.0;

    if (now - _lastLogUpdateTime > 0.033) {
      _currentThinkingLog += _logBuffer;
      _logBuffer = '';
      _lastLogUpdateTime = now;
      notifyListeners();
    }
  }

  void _flushThinkingLog() {
    if (_logBuffer.isNotEmpty) {
      _currentThinkingLog += _logBuffer;
      _logBuffer = '';
    }
  }
}

// MARK: - Helper Classes

class _ProcessingItem {
  final Uint8List imageBytes;
  final DateTime captureTime;

  _ProcessingItem({
    required this.imageBytes,
    required this.captureTime,
  });
}

/// Selected Food Item for drafts
class SelectedFoodItem {
  final String id;
  final String name;
  final double quantity;
  final int calories;
  final int carbs;
  final int protein;
  final int fat;
  final Uint8List? imageBytes;
  final DateTime captureTime;
  final String? thinkingProcess;
  final bool needsReview;

  SelectedFoodItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
    this.imageBytes,
    required this.captureTime,
    this.thinkingProcess,
    this.needsReview = false,
  });
}

// MARK: - Processing Phases
enum ProcessingPhase {
  idle(''),
  preparing('正在准备图片...'),
  uploading('正在调用识别服务...'),
  analyzing('AI 正在分析...'),
  streaming('AI 正在输出...');

  final String label;
  const ProcessingPhase(this.label);
}
