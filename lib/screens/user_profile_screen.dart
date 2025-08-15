import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../globals.dart';
import '../models/user_profile.dart';

class UserProfileScreen extends StatefulWidget {
  final String userId;
  const UserProfileScreen({super.key, required this.userId});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Profile')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: firestoreService.getUserProfileStream(widget.userId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Could not load profile.'));
          }

          final userProfile = UserProfile.fromFirestore(snapshot.data!);

          return StreamBuilder<DocumentSnapshot>(
            stream: firestoreService.getUserProfileStream(authManager.currentUser!.uid),
            builder: (context, currentUserSnapshot) {
              if (!currentUserSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final currentUserProfile = UserProfile.fromFirestore(currentUserSnapshot.data!);
              final isFollowing = currentUserProfile.following.contains(userProfile.uid);

              return ListView(
                children: [
                  const SizedBox(height: 20),
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[800],
                    child: userProfile.imageUrl != null
                        ? ClipOval(
                      child: Image.network(
                        userProfile.imageUrl!,
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                      ),
                    )
                        : const Icon(Icons.person, size: 50),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      userProfile.username,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      userProfile.email,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn('Songs Played', userProfile.songsPlayedCount.toString()),
                      _buildStatColumn('Followers', userProfile.followers.length.toString()),
                      _buildStatColumn('Following', userProfile.following.length.toString()),
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (authManager.isLoggedIn && authManager.currentUser!.uid != userProfile.uid)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32.0),
                      child: ElevatedButton(
                        onPressed: () async {
                          if (isFollowing) {
                            await firestoreService.unfollowUser(authManager.currentUser!.uid, userProfile.uid);
                          } else {
                            await firestoreService.followUser(authManager.currentUser!.uid, userProfile.uid);
                          }
                        },
                        child: Text(isFollowing ? 'Unfollow' : 'Follow'),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[400]),
        ),
      ],
    );
  }
}
