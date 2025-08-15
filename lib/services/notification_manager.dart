import 'package:flutter/material.dart';
import '../models/notification.dart';

class NotificationManager extends ChangeNotifier {
  static final NotificationManager _instance = NotificationManager._internal();
  factory NotificationManager() => _instance;
  NotificationManager._internal();

  final List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => _notifications;
  bool _loginNotificationSent = false;
  bool get loginNotificationSent => _loginNotificationSent;

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }

  void setLoginNotificationSent() {
    _loginNotificationSent = true;
  }

  void clearGeneralNotifications() {
    _notifications.removeWhere((n) => !n.isUrgent);
    notifyListeners();
  }
}
