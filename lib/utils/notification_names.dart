import 'package:flutter/material.dart';
/// 自定义通知名称
/// 用于跨组件通信的通知名称定义
class NotificationNames {
  NotificationNames._();

  /// 返回首页通知
  static const String goBackToHome = 'goBackToHome';

  /// 切换到指定Tab通知
  static const String switchToTab = 'switchToTab';
}

/// 简单的事件总线，用于替代 Swift 的 NotificationCenter
class EventBus {
  EventBus._();

  static final EventBus _instance = EventBus._();
  static EventBus get instance => _instance;

  final _observers = <String, void Function(dynamic)>{};

  /// 订阅通知
  void addObserver(String name, void Function(dynamic) callback) {
    _observers[name] = callback;
  }

  /// 移除订阅
  void removeObserver(String name) {
    _observers.remove(name);
  }

  /// 发送通知
  void post(String name, [dynamic data]) {
    final callback = _observers[name];
    if (callback != null) {
      callback(data);
    }
  }
}

/// 通知监听器小部件
class AppNotificationListener extends StatefulWidget {
  final Widget child;
  final void Function(String name, dynamic data)? onNotification;

  const AppNotificationListener({
    super.key,
    required this.child,
    this.onNotification,
  });

  @override
  State<AppNotificationListener> createState() => _AppNotificationListenerState();
}

class _AppNotificationListenerState extends State<AppNotificationListener> {
  @override
  void initState() {
    super.initState();
    _registerListeners();
  }

  @override
  void dispose() {
    _unregisterListeners();
    super.dispose();
  }

  void _registerListeners() {
    if (widget.onNotification != null) {
      _notificationCallback = widget.onNotification;
    }
  }

  void _unregisterListeners() {
    _notificationCallback = null;
  }

  static void Function(String name, dynamic data)? _notificationCallback;

  @override
  Widget build(BuildContext context) => widget.child;
}
