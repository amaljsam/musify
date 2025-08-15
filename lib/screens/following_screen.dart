import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../globals.dart';
import '../models/user_profile.dart';
import 'user_profile_screen.dart';

class FollowingScreen extends StatefulWidget {
  final UserProfile currentUserProfile;
  final bool isFollowersList; // To differentiate between followers and following
  const FollowingScreen({super.key, required this.currentUserProfile, this.isFollowersList = false});

  @override
  State<FollowingScreen> createState() => _FollowingScreenState();
}

class _FollowingScreenState extends State<FollowingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.isFollowersList ? 'Followers' : 'Find Users')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: firestoreService.getUserProfileStream(authManager.currentUser!.uid),
        builder: (context, currentUserSnapshot) {
          if (!currentUserSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final currentUserProfile = UserProfile.fromFirestore(currentUserSnapshot.data!);

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, allUsersSnapshot) {
              if (allUsersSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (allUsersSnapshot.hasError) {
                return const Center(child: Text('Could not load users.'));
              }

              final allUsers = allUsersSnapshot.data!.docs.map((doc) => UserProfile.fromFirestore(doc)).toList();

              if (widget.isFollowersList) {
                final followersList = allUsers.where((user) => currentUserProfile.followers.contains(user.uid)).toList();
                return _buildFollowersList(followersList, currentUserProfile);
              } else {
                final followingList = allUsers.where((user) => currentUserProfile.following.contains(user.uid)).toList();
                final suggestionsList = allUsers.where((user) => user.uid != currentUserProfile.uid && !currentUserProfile.following.contains(user.uid)).toList();
                return _buildFollowingAndSuggestionsList(followingList, suggestionsList, currentUserProfile);
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildFollowersList(List<UserProfile> followers, UserProfile currentUserProfile) {
    if (followers.isEmpty) {
      return const Center(child: Text('No followers yet.'));
    }
    return ListView.builder(
      itemCount: followers.length,
      itemBuilder: (context, index) {
        final user = followers[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: user.imageUrl != null ? NetworkImage(user.imageUrl!) : null,
            child: user.imageUrl == null ? const Icon(Icons.person) : null,
          ),
          title: Text(user.username),
          subtitle: Text(user.email),
          trailing: ElevatedButton(
            onPressed: () async {
              await firestoreService.removeFollower(currentUserProfile.uid, user.uid);
            },
            child: const Text('Remove'),
          ),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => UserProfileScreen(userId: user.uid))),
        );
      },
    );
  }

  Widget _buildFollowingAndSuggestionsList(List<UserProfile> following, List<UserProfile> suggestions, UserProfile currentUserProfile) {
    return ListView(
      children: [
        if (following.isNotEmpty) ...[
          _buildSectionHeader('Following'),
          ...following.map((user) => _buildUserTile(user, true, currentUserProfile)),
        ],
        if (suggestions.isNotEmpty) ...[
          _buildSectionHeader('Suggested'),
          ...suggestions.map((user) => _buildUserTile(user, false, currentUserProfile)),
        ]
      ],
    );
  }

  Widget _buildUserTile(UserProfile user, bool isFollowing, UserProfile currentUserProfile) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: user.imageUrl != null ? NetworkImage(user.imageUrl!) : null,
        child: user.imageUrl == null ? const Icon(Icons.person) : null,
      ),
      title: Text(user.username),
      subtitle: Text(user.email),
      trailing: ElevatedButton(
        onPressed: () async {
          if (isFollowing) {
            await firestoreService.unfollowUser(currentUserProfile.uid, user.uid);
          } else {
            await firestoreService.followUser(currentUserProfile.uid, user.uid);
          }
        },
        child: Text(isFollowing ? 'Unfollow' : 'Follow'),
      ),
      onTap: () {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => UserProfileScreen(userId: user.uid),
        ));
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey[400],
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
