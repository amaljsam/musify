import 'package:flutter/material.dart';
import '../globals.dart';
import '../models/notification.dart';
import 'login_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    audioManager.addListener(_onHistoryChanged);
  }

  @override
  void dispose() {
    audioManager.removeListener(_onHistoryChanged);
    super.dispose();
  }

  void _onHistoryChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recently Played'),
        actions: [
          if (audioManager.history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all),
              onPressed: () {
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
        ],
      ),
      body: audioManager.history.isEmpty
          ? const Center(child: Text('No recently played tracks.', style: TextStyle(color: Colors.grey)))
          : ListView.builder(
        itemCount: audioManager.history.length,
        itemBuilder: (context, index) {
          final track = audioManager.history[index];
          return ListTile(
            leading: track.albumCoverUrl != null
                ? Image.network(track.albumCoverUrl!)
                : const Icon(Icons.music_note),
            title: Text(track.title),
            subtitle: Text(track.artistName),
            onTap: () async {
              final success = await audioManager.playQueue(audioManager.history, index);
              if (!success && mounted) {
                showDialog(
                  context: context,
                  builder: (context) => const LoginOverlay(),
                );
              }
            },
          );
        },
      ),
    );
  }
}
