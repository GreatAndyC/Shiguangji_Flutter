import 'package:flutter/foundation.dart';

/// Cloud Sync Status Enum
enum SyncStatus {
  synced('已同步'),
  syncing('同步中...'),
  error('同步出错'),
  unknown('检查中...');

  final String label;
  const SyncStatus(this.label);
}

/// Cloud Sync Service
/// Manages iCloud sync status and operations
class CloudSyncService extends ChangeNotifier {
  static final CloudSyncService shared = CloudSyncService();

  SyncStatus _syncStatus = SyncStatus.unknown;
  DateTime? _lastSyncDate;
  String? _lastErrorMessage;

  SyncStatus get syncStatus => _syncStatus;
  DateTime? get lastSyncDate => _lastSyncDate;
  String? get lastErrorMessage => _lastErrorMessage;

  CloudSyncService();

  /// Trigger manual sync
  Future<void> triggerSync() async {
    debugPrint('Manual sync triggered...');
    _syncStatus = SyncStatus.syncing;
    notifyListeners();

    // Simulate sync delay
    await Future.delayed(const Duration(seconds: 1));

    // In real implementation, this would trigger CloudKit sync
    _syncStatus = SyncStatus.synced;
    _lastSyncDate = DateTime.now();
    _lastErrorMessage = null;
    notifyListeners();
  }

  /// Handle remote change notification
  void handleRemoteChange() {
    debugPrint('Remote data change received');
    _lastSyncDate = DateTime.now();
    _syncStatus = SyncStatus.synced;
    notifyListeners();
  }

  /// Handle sync error
  void handleSyncError(String error) {
    debugPrint('Cloud sync error: $error');
    _syncStatus = SyncStatus.error;
    _lastErrorMessage = error;
    notifyListeners();
  }

  /// Reset sync status
  void reset() {
    _syncStatus = SyncStatus.unknown;
    _lastSyncDate = null;
    _lastErrorMessage = null;
    notifyListeners();
  }
}

void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
