import 'package:flutter/material.dart';
import '../models/artist.dart';
import '../services/api_service.dart';
import 'artist_detail_screen.dart';
import '../globals.dart';

class GenreDetailScreen extends StatefulWidget {
  final String genre;
  const GenreDetailScreen({super.key, required this.genre});

  @override
  State<GenreDetailScreen> createState() => _GenreDetailScreenState();
}

class _GenreDetailScreenState extends State<GenreDetailScreen> {
  late Future<List<Artist>> futureArtists;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futureArtists = apiService.fetchArtistsByGenre(widget.genre);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.genre)),
      body: FutureBuilder<List<Artist>>(
        future: futureArtists,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final artist = snapshot.data![index];
                return ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(artist.name),
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ArtistDetailScreen(artist: artist),
                    ));
                  },
                );
              },
            );
          } else {
            return const Center(child: Text('No artists found for this genre.'));
          }
        },
      ),
    );
  }
}
