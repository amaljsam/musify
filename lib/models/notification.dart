class AppNotification {
  final String title;
  final String body;
  final DateTime timestamp;
  final bool isUrgent;

  AppNotification({
    required this.title,
    required this.body,
    required this.timestamp,
    this.isUrgent = false,
  });
}
