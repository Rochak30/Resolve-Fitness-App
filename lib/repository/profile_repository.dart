import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../model/user_profile.dart';

class ProfileRepository {
  ProfileRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  static const String _field = 'profile';

  DocumentReference<Map<String, dynamic>> _userDoc() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw Exception('You must be signed in to use your profile.');
    }
    return _firestore.collection('users').doc(uid);
  }


  Future<UserProfile?> loadProfile() async {
    final snap = await _userDoc().get();
    final data = snap.data()?[_field];
    if (data is! Map) return null;
    return UserProfile.fromMap(Map<String, dynamic>.from(data));
  }


  Future<void> saveProfile(UserProfile profile) async {
    await _userDoc().set({_field: profile.toMap()}, SetOptions(merge: true));
  }

  Future<void> clearProfile() async {
    await _userDoc().set({_field: FieldValue.delete()}, SetOptions(merge: true));
  }
}