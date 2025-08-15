import 'package:flutter/material.dart';
import '../globals.dart';
import '../models/notification.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    notificationManager.addListener(_onNotificationAdded);
    if (!authManager.isLoggedIn && !notificationManager.loginNotificationSent) {
      notificationManager.addNotification(
        AppNotification(
          title: 'Login Required',
          body: 'Please log in to sync your data and get the full experience.',
          timestamp: DateTime.now(),
          isUrgent: true,
        ),
      );
      notificationManager.setLoginNotificationSent();
    }
  }

  @override
  void dispose() {
    notificationManager.removeListener(_onNotificationAdded);
    super.dispose();
  }

  void _onNotificationAdded() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasGeneralNotifications = notificationManager.notifications.any((n) => !n.isUrgent);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (hasGeneralNotifications)
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: () {
                notificationManager.clearGeneralNotifications();
              },
            ),
        ],
      ),
      body: notificationManager.notifications.isEmpty
          ? const Center(
        child: Text('No new notifications.', style: TextStyle(color: Colors.grey)),
      )
          : ListView.builder(
        itemCount: notificationManager.notifications.length,
        itemBuilder: (context, index) {
          final notification = notificationManager.notifications[index];
          return ListTile(
            leading: Icon(
              notification.isUrgent ? Icons.warning_amber_rounded : Icons.info_outline,
              color: notification.isUrgent ? Colors.amber : null,
            ),
            title: Text(notification.title),
            subtitle: Text(notification.body),
          );
        },
      ),
    );
  }
}
