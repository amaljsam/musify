import 'package:flutter/material.dart';
import '../globals.dart';
import '../models/album.dart';
import '../models/track.dart';
import '../services/api_service.dart';
import 'login_screen.dart';

class AlbumDetailScreen extends StatefulWidget {
  final Album album;

  const AlbumDetailScreen({super.key, required this.album});

  @override
  State<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends State<AlbumDetailScreen> {
  late Future<List<Track>> futureTracks;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futureTracks = apiService.fetchAlbumTracks(widget.album.id);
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

  void _handlePlay(List<Track> tracks, int startIndex, bool shuffle) async {
    audioManager.setShuffle(shuffle);
    final success = await audioManager.playQueue(tracks, startIndex);
    if (!success && mounted) {
      showDialog(
        context: context,
        builder: (context) => const LoginOverlay(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.album.title, style: const TextStyle(fontSize: 16)),
              centerTitle: true,
              background: Image.network(
                widget.album.imageUrl,
                fit: BoxFit.cover,
                color: Colors.black.withOpacity(0.4),
                colorBlendMode: BlendMode.darken,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[800],
                    child: const Icon(Icons.album, size: 100, color: Colors.grey),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.album.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text("Album by ${widget.album.artistName}", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.grey[400])),
                  const SizedBox(height: 16),
                  FutureBuilder<List<Track>>(
                    future: futureTracks,
                    builder: (context, snapshot) {
                      if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _handlePlay(snapshot.data!, 0, false),
                              icon: const Icon(Icons.play_arrow),
                              label: const Text("Play"),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _handlePlay(snapshot.data!, 0, true),
                              icon: const Icon(Icons.shuffle),
                              label: const Text("Shuffle"),
                            ),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ),
          FutureBuilder<List<Track>>(
            future: futureTracks,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
              } else if (snapshot.hasError) {
                return SliverToBoxAdapter(child: Center(child: Text('Error: ${snapshot.error}')));
              } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final track = snapshot.data![index];
                      final isPlaying = audioManager.currentTrack?.id == track.id && audioManager.isPlaying;

                      return ListTile(
                        leading: isPlaying
                            ? const Icon(Icons.pause, color: Colors.green)
                            : Text('${index + 1}', style: TextStyle(color: Colors.grey[400])),
                        title: Text(track.title, style: TextStyle(color: isPlaying ? Colors.green : null)),
                        subtitle: Text(track.artistName),
                        onTap: () => _handlePlay(snapshot.data!, index, false),
                      );
                    },
                    childCount: snapshot.data!.length,
                  ),
                );
              } else {
                return const SliverToBoxAdapter(child: Center(child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text('No tracks found for this album.'),
                )));
              }
            },
          ),
        ],
      ),
    );
  }
}
