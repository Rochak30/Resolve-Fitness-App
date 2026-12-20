import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../model/training_preferences.dart';

class TrainingPreferencesRepository {
  TrainingPreferencesRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  static const String _field = 'trainingPreferences';

  DocumentReference<Map<String, dynamic>> _userDoc() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw Exception('You must be signed in to use your training preferences.');
    }
    return _firestore.collection('users').doc(uid);
  }


  Future<TrainingPreferences?> load() async {
    final snap = await _userDoc().get();
    final data = snap.data()?[_field];
    if (data is! Map) return null;
    return TrainingPreferences.fromMap(Map<String, dynamic>.from(data));
  }


  Future<void> save(TrainingPreferences preferences) async {
    await _userDoc().set({_field: preferences.toMap()}, SetOptions(merge: true));
  }

  Future<void> clear() async {
    await _userDoc().set({_field: FieldValue.delete()}, SetOptions(merge: true));
  }
}