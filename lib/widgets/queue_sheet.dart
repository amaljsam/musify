import 'package:flutter/material.dart';
import '../globals.dart';

class QueueSheet extends StatefulWidget {
  const QueueSheet({super.key});

  @override
  State<QueueSheet> createState() => _QueueSheetState();
}

class _QueueSheetState extends State<QueueSheet> {
  @override
  void initState() {
    super.initState();
    audioManager.addListener(_onAudioStateChanged);
  }

  @override
  void dispose() {
    audioManager.removeListener(_onAudioStateChanged);
    super.dispose();
  }

  void _onAudioStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: audioManager.queue.length,
      itemBuilder: (context, index) {
        final track = audioManager.queue[index];
        final isCurrentlyPlaying = audioManager.currentIndex == index;
        return ListTile(
          leading: isCurrentlyPlaying
              ? const Icon(Icons.volume_up, color: Colors.green)
              : null,
          title: Text(
            track.title,
            style: TextStyle(color: isCurrentlyPlaying ? Colors.green : null),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(track.artistName),
          trailing: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              audioManager.removeFromQueue(track.id);
            },
          ),
          onTap: () {
            audioManager.playQueue(audioManager.queue, index);
            Navigator.of(context).pop(); // Close the sheet on tap.
          },
        );
      },
    );
  }
}
