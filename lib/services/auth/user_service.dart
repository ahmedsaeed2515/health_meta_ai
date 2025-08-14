import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../models/user/user_profile.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  String? get _uid => _auth.currentUser?.uid;

  Future<UserProfile?> fetchProfile() async {
    final User? user = _auth.currentUser;
    if (user == null) return null;

    final DocumentSnapshot<Map<String, dynamic>> doc =
        await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      final UserProfile profile = UserProfile(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        phone: user.phoneNumber,
        photoUrl: user.photoURL,
        accountType: user.isAnonymous ? 'guest' : 'registered',
      );
      await _db
          .collection('users')
          .doc(user.uid)
          .set(profile.toMap(), SetOptions(merge: true));
      return profile;
    }
    return UserProfile.fromMap(doc.id, doc.data() as Map<String, dynamic>);
  }

  Future<void> updateProfile(UserProfile profile) async {
    await _db
        .collection('users')
        .doc(profile.uid)
        .set(profile.toMap(), SetOptions(merge: true));

    // Also update Firebase Auth display name and photo if provided
    final User? user = _auth.currentUser;
    if (user != null) {
      await user.updateDisplayName(profile.displayName);
      if ((profile.photoUrl ?? '').isNotEmpty) {
        await user.updatePhotoURL(profile.photoUrl);
      }
    }
  }

  Future<String> uploadAvatar(File file) async {
    final String? uid = _uid;
    if (uid == null) {
      throw Exception('Not authenticated');
    }
    final Reference ref =
        _storage.ref().child('user_avatars').child('$uid.jpg');
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    return await ref.getDownloadURL();
  }
}
