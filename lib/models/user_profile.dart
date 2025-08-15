import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String email;
  final String username;
  final int songsPlayedCount;
  final List<String> followers;
  final List<String> following;
  final String? imageUrl;
  final List<dynamic> recentlyPlayedAlbums;

  UserProfile({
    required this.uid,
    required this.email,
    required this.username,
    required this.songsPlayedCount,
    required this.followers,
    required this.following,
    this.imageUrl,
    required this.recentlyPlayedAlbums,
  });

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      email: data['email'] ?? '',
      username: data['username'] ?? '',
      songsPlayedCount: data['songsPlayedCount'] ?? 0,
      followers: List<String>.from(data['followers'] ?? []),
      following: List<String>.from(data['following'] ?? []),
      imageUrl: data['imageUrl'],
      recentlyPlayedAlbums: List<dynamic>.from(data['recentlyPlayedAlbums'] ?? []),
    );
  }
}
