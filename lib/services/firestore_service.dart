import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/user_profile.dart';
import '../models/album.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<void> createUserProfile(User user) async {
    await _db.collection('users').doc(user.uid).set({
      'username': user.email!.split('@').first,
      'email': user.email,
      'songsPlayedCount': 0,
      'followers': [],
      'following': [],
      'imageUrl': null,
      'recentlyPlayedAlbums': [],
    });
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserProfile.fromFirestore(doc);
    }
    return null;
  }

  Stream<DocumentSnapshot> getUserProfileStream(String uid) {
    return _db.collection('users').doc(uid).snapshots();
  }

  Future<void> incrementSongsPlayed(String uid) async {
    await _db.collection('users').doc(uid).update({'songsPlayedCount': FieldValue.increment(1)});
  }

  Future<void> updateUserProfile(String uid, String newUsername) async {
    await _db.collection('users').doc(uid).update({'username': newUsername});
  }

  Future<String> uploadProfileImage(String uid, File imageFile) async {
    final ref = _storage.ref().child('profile_images').child('$uid.jpg');
    await ref.putFile(imageFile);
    return await ref.getDownloadURL();
  }

  Future<void> updateUserProfileImage(String uid, String imageUrl) async {
    await _db.collection('users').doc(uid).update({'imageUrl': imageUrl});
  }

  Future<void> followUser(String currentUserId, String targetUserId) async {
    // Add target to current user's following list
    await _db.collection('users').doc(currentUserId).update({
      'following': FieldValue.arrayUnion([targetUserId])
    });
    // Add current user to target's followers list
    await _db.collection('users').doc(targetUserId).update({
      'followers': FieldValue.arrayUnion([currentUserId])
    });
  }

  Future<void> unfollowUser(String currentUserId, String targetUserId) async {
    // Remove target from current user's following list
    await _db.collection('users').doc(currentUserId).update({
      'following': FieldValue.arrayRemove([targetUserId])
    });
    // Remove current user from target's followers list
    await _db.collection('users').doc(targetUserId).update({
      'followers': FieldValue.arrayRemove([currentUserId])
    });
  }

  Future<void> removeFollower(String currentUserId, String followerId) async {
    // Remove follower from current user's followers list
    await _db.collection('users').doc(currentUserId).update({
      'followers': FieldValue.arrayRemove([followerId])
    });
    // Remove current user from the follower's following list
    await _db.collection('users').doc(followerId).update({
      'following': FieldValue.arrayRemove([currentUserId])
    });
  }

  Future<List<UserProfile>> getFollowingProfiles(List<String> userIds) async {
    if (userIds.isEmpty) {
      return [];
    }
    final querySnapshot = await _db.collection('users').where(FieldPath.documentId, whereIn: userIds).get();
    return querySnapshot.docs.map((doc) => UserProfile.fromFirestore(doc)).toList();
  }

  Future<List<UserProfile>> getAllUsers() async {
    final querySnapshot = await _db.collection('users').get();
    return querySnapshot.docs.map((doc) => UserProfile.fromFirestore(doc)).toList();
  }

  Future<void> addAlbumToHistory(String uid, Album album) async {
    final userRef = _db.collection('users').doc(uid);
    final albumData = {
      'id': album.id,
      'title': album.title,
      'artistName': album.artistName,
      'imageUrl': album.imageUrl,
    };

    await userRef.update({
      'recentlyPlayedAlbums': FieldValue.arrayRemove([albumData])
    });
    await userRef.update({
      'recentlyPlayedAlbums': FieldValue.arrayUnion([albumData])
    });
  }

  Future<void> clearRecentlyPlayed(String uid) async {
    await _db.collection('users').doc(uid).update({'recentlyPlayedAlbums': []});
  }
}
