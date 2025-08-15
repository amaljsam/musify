import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Privacy Policy for Musify Musics',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            'Your privacy is important to us. This policy explains what information we collect and how we use it.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),
          _buildPolicySection(
            context,
            'Information We Collect',
            'When you use Musify Musics, we may collect anonymous data to improve the app experience. This includes:\n\n'
                '• **Usage Data:** We collect anonymous information about how you interact with the app, such as features you use and session duration. This helps us understand what is working and what can be improved.\n'
                '• **Crash Reports:** If the app crashes, we collect anonymous reports that help us diagnose and fix bugs.\n\n'
                'This data is collected through third-party services like Firebase Analytics and is not linked to your personal identity.',
          ),
          _buildPolicySection(
            context,
            'Personal Information',
            'If you choose to create an account, we collect your email address for authentication purposes. This information is securely stored using Firebase Authentication and is not sold or shared with third parties. This allows you to sign in, sync your data, and use social features like following other users.',
          ),
          _buildPolicySection(
            context,
            'Data Security',
            'We are committed to protecting your information. We use industry-standard measures, including those provided by Firebase, to secure your data. However, please be aware that no method of transmission over the internet or method of electronic storage is 100% secure.',
          ),
        ],
      ),
    );
  }

  Widget _buildPolicySection(BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
