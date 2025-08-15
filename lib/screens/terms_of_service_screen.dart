import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Terms of Service')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Terms of Service',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            'By using Musify Musics, you agree to these terms. Please read them carefully.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),
          _buildSection(
            context,
            '1. Your Account',
            'You are responsible for safeguarding your account. Use a strong password and limit its use to this account. We cannot and will not be liable for any loss or damage arising from your failure to comply with the above.',
          ),
          _buildSection(
            context,
            '2. Content',
            'Our Service allows you to stream music provided by third-party APIs. We do not host any of the content and are not responsible for its accuracy, copyright compliance, legality, or decency.',
          ),
          _buildSection(
            context,
            '3. User Conduct',
            'You agree not to use the Service to:\n\n'
                '• Post or transmit any content that is unlawful, harmful, threatening, abusive, or otherwise objectionable.\n'
                '• Impersonate any person or entity, or falsely state or otherwise misrepresent your affiliation with a person or entity.\n'
                '• Interfere with or disrupt the Service or servers or networks connected to the Service.\n'
                '• Attempt to gain unauthorized access to the Service, other accounts, computer systems, or networks connected to the Service.',
          ),
          _buildSection(
            context,
            '4. Changes to Terms',
            'We may modify these terms or any additional terms that apply to a Service to, for example, reflect changes to the law or changes to our Services. You should look at the terms regularly. We’ll post notice of modifications to these terms on this page.',
          ),
          _buildSection(
            context,
            '5. Contact Us',
            'If you have any questions about these Terms, please contact us at contact@musify.com.',
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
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
