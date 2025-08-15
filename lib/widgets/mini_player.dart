import 'package:flutter/material.dart';
import '../globals.dart';
import '../models/track.dart';
import '../screens/player_screen.dart';
import '../screens/login_screen.dart';

class MiniPlayer extends StatelessWidget {
  final Track track;

  const MiniPlayer({
    super.key,
    required this.track,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (audioManager.totalDuration.inMilliseconds > 0)
        ? audioManager.currentPosition.inMilliseconds / audioManager.totalDuration.inMilliseconds
        : 0.0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const PlayerScreen(),
            fullscreenDialog: true, // This makes the screen slide up from the bottom.
          ),
        );
      },
      child: Container(
        height: 60,
        color: Theme.of(context).brightness == Brightness.dark ? Colors.grey[850] : Colors.grey[200],
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[700],
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 2,
            ),
            Expanded(
              child: Row(
                children: [
                  track.albumCoverUrl != null
                      ? Image.network(track.albumCoverUrl!, errorBuilder: (c, e, s) => const Icon(Icons.music_note))
                      : const SizedBox(width: 58, child: Icon(Icons.music_note)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          track.artistName,
                          style: TextStyle(color: Colors.grey[400], fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      audioManager.isPlaying ? Icons.pause : Icons.play_arrow,
                    ),
                    onPressed: () async {
                      if (audioManager.isPlaying) {
                        audioManager.pause();
                      } else {
                        final success = await audioManager.resume();
                        if (!success && context.mounted) {
                          showDialog(
                            context: context,
                            builder: (context) => const LoginOverlay(),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
