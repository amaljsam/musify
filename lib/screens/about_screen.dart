import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Musify Musics')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'About Musify Musics',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const Text(
            'Musify Musics is a portfolio project designed to showcase a modern, feature-rich music streaming application built with Flutter.',
            style: TextStyle(fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 24),
          const Text(
            'Key Technologies',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildTechListItem(Icons.phone_android, 'Flutter', 'for the entire cross-platform application.'),
          _buildTechListItem(Icons.local_fire_department, 'Firebase', 'for authentication and database services.'),
          _buildTechListItem(Icons.cloud, 'Cloud Firestore', 'for real-time data syncing and user profiles.'),
          _buildTechListItem(Icons.audiotrack, 'audioplayers', 'for handling all audio playback.'),
          const SizedBox(height: 24),
          const Text(
            'Developed By',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          const ListTile(
            leading: Icon(Icons.person, size: 30),
            title: Text('Amal J Sam', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Icon(Icons.link, size: 30),
            title: const Text('LinkedIn', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Connect on LinkedIn'),
            onTap: () => _launchUrl("https://www.linkedin.com/in/amaljsam/"),
          ),
          ListTile(
            leading: const Icon(Icons.code, size: 30),
            title: const Text('GitHub', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('View on GitHub'),
            onTap: () => _launchUrl("https://github.com/amaljsam"),
          ),
        ],
      ),
    );
  }

  Widget _buildTechListItem(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon, size: 30),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
    );
  }
}
