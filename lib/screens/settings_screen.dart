import 'package:flutter/material.dart';
import '../globals.dart';
import 'about_screen.dart';
import 'privacy_policy_screen.dart';
import 'terms_of_service_screen.dart';
import 'login_screen.dart';
import '../models/notification.dart';
import '../widgets/change_password_dialog.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  void initState() {
    super.initState();
    authManager.addListener(_onAuthStateChanged);
  }

  @override
  void dispose() {
    authManager.removeListener(_onAuthStateChanged);
    super.dispose();
  }

  void _onAuthStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeManager.themeMode,
        builder: (context, mode, child) {
          return ListView(
            children: [
              _buildSectionHeader('Display'),
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: mode == ThemeMode.dark,
                onChanged: (bool value) {
                  themeManager.toggleTheme(value);
                  notificationManager.addNotification(AppNotification(
                    title: 'Theme Changed',
                    body: 'Dark mode has been ${value ? "enabled" : "disabled"}.',
                    timestamp: DateTime.now(),
                  ));
                },
                secondary: const Icon(Icons.dark_mode_outlined),
              ),
              _buildSectionHeader('History'),
              ListTile(
                leading: const Icon(Icons.delete_sweep_outlined),
                title: const Text('Clear Listening History'),
                onTap: () {
                  audioManager.clearHistory();
                  notificationManager.addNotification(AppNotification(
                    title: 'History Cleared',
                    body: 'Your listening history has been cleared.',
                    timestamp: DateTime.now(),
                  ));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Listening history cleared.')),
                  );
                },
              ),
              _buildSectionHeader('User Profile'),
              if (authManager.isLoggedIn) ...[
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('View Profile'),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Change Password'),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => const ChangePasswordDialog(),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout),
                  title: const Text('Logout'),
                  onTap: () {
                    authManager.signOut();
                  },
                ),
              ] else
                ListTile(
                  leading: const Icon(Icons.login),
                  title: const Text('Login'),
                  onTap: () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (BuildContext context) {
                        return const LoginOverlay();
                      },
                    );
                  },
                ),
              _buildSectionHeader('Notifications'),
              SwitchListTile(
                title: const Text('Push Notifications'),
                value: _notificationsEnabled,
                onChanged: (bool value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                  if (value) {
                    notificationService.showNotification(
                        'Notifications Enabled',
                        'You will now receive updates from Musify Musics.'
                    );
                  }
                  notificationManager.addNotification(AppNotification(
                    title: 'Settings Updated',
                    body: 'Push notifications have been ${value ? "enabled" : "disabled"}.',
                    timestamp: DateTime.now(),
                  ));
                },
                secondary: const Icon(Icons.notifications_active_outlined),
              ),
              _buildSectionHeader('About'),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('About Musify Musics'),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AboutScreen())),
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: const Text('Privacy Policy'),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Terms of Service'),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TermsOfServiceScreen())),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey[400],
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
