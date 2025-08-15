import 'package:flutter/material.dart';
import '../globals.dart';
import '../widgets/marquee_text.dart';
import '../widgets/queue_sheet.dart';

class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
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

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return "$minutes:$seconds";
  }

  void _showQueueBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (context) {
        return const QueueSheet();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final track = audioManager.currentTrack;
    if (track == null) {
      return const Scaffold(
        body: Center(child: Text("No track selected")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text("Now Playing"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.queue_music),
            onPressed: () => _showQueueBottomSheet(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (track.albumCoverUrl != null)
              Image.network(
                track.albumCoverUrl!.replaceAll('100x100', '600x600'),
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => const Icon(Icons.music_note, size: 200),
              )
            else
              const Icon(Icons.music_note, size: 200),
            const SizedBox(height: 40),
            MarqueeText(
              text: track.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(track.artistName, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[400])),
            const SizedBox(height: 20),
            Slider(
              value: audioManager.currentPosition.inSeconds.toDouble(),
              max: audioManager.totalDuration.inSeconds.toDouble(),
              onChanged: (value) {
                audioManager.seek(Duration(seconds: value.toInt()));
              },
              activeColor: Theme.of(context).colorScheme.secondary,
              inactiveColor: Colors.grey[800],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDuration(audioManager.currentPosition)),
                  Text(_formatDuration(audioManager.totalDuration)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                    icon: Icon(Icons.shuffle, color: audioManager.isShuffleOn ? Colors.green : null),
                    onPressed: audioManager.toggleShuffle
                ),
                IconButton(
                    icon: const Icon(Icons.skip_previous, size: 40),
                    onPressed: audioManager.hasPrevious ? audioManager.playPrevious : null
                ),
                IconButton(
                  icon: Icon(
                    audioManager.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                    size: 70,
                  ),
                  onPressed: () {
                    if (audioManager.isPlaying) {
                      audioManager.pause();
                    } else {
                      audioManager.resume();
                    }
                  },
                ),
                IconButton(
                    icon: const Icon(Icons.skip_next, size: 40),
                    onPressed: audioManager.hasNext ? audioManager.playNext : null
                ),
                IconButton(
                    icon: Icon(Icons.repeat, color: audioManager.isRepeatOn ? Colors.green : null),
                    onPressed: audioManager.toggleRepeat
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Autoplay"),
                Switch(
                  value: audioManager.isAutoplayOn,
                  onChanged: (value) {
                    audioManager.toggleAutoplay();
                  },
                  activeColor: Colors.green,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
