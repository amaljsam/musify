import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../globals.dart';
import '../models/album.dart';
import '../models/user_profile.dart';
import '../services/api_service.dart';
import 'album_detail_screen.dart';
import 'notifications_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Album>> futureTopAlbums;
  late Future<List<Album>> futureNewReleases;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futureTopAlbums = apiService.fetchTopAlbums();
    futureNewReleases = apiService.fetchNewReleases();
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
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100.0),
        child: AppBar(
          automaticallyImplyLeading: false,
          flexibleSpace: _buildHeader(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (authManager.isLoggedIn) ...[
                _buildSectionTitle("Recently Played"),
                const SizedBox(height: 20),
                _buildRecentlyPlayedAlbumsList(),
                const SizedBox(height: 30),
              ],
              _buildSectionTitle("Top Albums"),
              const SizedBox(height: 20),
              _buildDynamicHorizontalList(futureTopAlbums),
              const SizedBox(height: 30),
              _buildSectionTitle("New Releases"),
              const SizedBox(height: 20),
              _buildDynamicHorizontalList(futureNewReleases),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDynamicHorizontalList(Future<List<Album>> future) {
    return FutureBuilder<List<Album>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator()),
          );
        } else if (snapshot.hasError) {
          return SizedBox(
            height: 220,
            child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('Error: ${snapshot.error}', textAlign: TextAlign.center),
                )
            ),
          );
        } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          return _buildHorizontalAlbumList(snapshot.data!);
        } else {
          return const SizedBox(
            height: 220,
            child: Center(child: Text('No albums found.')),
          );
        }
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    String greeting = "Good evening";
    final hour = DateTime.now().hour;
    if (hour < 12) {
      greeting = "Good morning";
    } else if (hour < 17) {
      greeting = "Good afternoon";
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.person),
                  onPressed: () {
                    if (authManager.isLoggedIn) {
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
                    } else {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return const LoginOverlay();
                        },
                      );
                    }
                  },
                ),
                Row(
                  children: [
                    IconButton(
                        icon: const Icon(Icons.notifications_outlined),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen()))
                    ),
                    IconButton(
                        icon: const Icon(Icons.history),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HistoryScreen()))
                    ),
                    IconButton(
                        icon: const Icon(Icons.settings_outlined),
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()))
                    ),
                  ],
                ),
              ],
            ),
            Text(
              greeting,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildRecentlyPlayedAlbumsList() {
    return StreamBuilder<DocumentSnapshot>(
      stream: firestoreService.getUserProfileStream(authManager.currentUser!.uid),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 220);
        }
        final userProfile = UserProfile.fromFirestore(snapshot.data!);
        final history = userProfile.recentlyPlayedAlbums.reversed.take(10).toList();

        if (history.isEmpty) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          height: 220,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: history.length,
            itemBuilder: (context, index) {
              final albumData = history[index];
              final album = Album(
                id: albumData['id'],
                artistId: 0, // Not needed for display here
                title: albumData['title'],
                artistName: albumData['artistName'],
                imageUrl: albumData['imageUrl'],
              );
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AlbumDetailScreen(album: album),
                    ),
                  );
                },
                child: Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.network(
                        album.imageUrl,
                        width: 160,
                        height: 160,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          width: 160,
                          height: 160,
                          color: Colors.grey[800],
                          child: const Icon(Icons.album, size: 80),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        album.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        album.artistName,
                        style: TextStyle(color: Colors.grey[400], fontSize: 14),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHorizontalAlbumList(List<Album> albums) {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: albums.length,
        itemBuilder: (context, index) {
          final album = albums[index];
          return GestureDetector(
            onTap: () {
              Navigator.of(context).push( // Use Navigator.of(context) to navigate within the tab
                MaterialPageRoute(
                  builder: (context) => AlbumDetailScreen(album: album),
                ),
              );
            },
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.network(
                    album.imageUrl,
                    width: 160,
                    height: 160,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 160,
                      height: 160,
                      color: Colors.grey[800],
                      child: const Icon(Icons.album, size: 80),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    album.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    album.artistName,
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
