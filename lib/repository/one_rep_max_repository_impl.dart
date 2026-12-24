// Owner: Rochak

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:resolve/model/one_rep_max.dart';
import 'package:resolve/repository/one_rep_max_repository.dart';

// Keeps each user's lifts in Firestore, under users/{uid}/oneRepMaxes.
class OneRepMaxRepositoryImpl implements OneRepMaxRepository {
  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;

  OneRepMaxRepositoryImpl({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _customAuth = auth,
      _customFirestore = firestore;

  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _customFirestore ?? FirebaseFirestore.instance;

  // ---------- The user's own folder of lifts ----------
  CollectionReference<Map<String, dynamic>> get _collection {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception('Please sign in to save your lifts.');
    }
    return _db.collection('users').doc(user.uid).collection('oneRepMaxes');
  }

  @override
  Future<List<OneRepMaxRecord>> getRecords() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _collection
        .get();

    final List<OneRepMaxRecord> records = [];
    for (final doc in snapshot.docs) {
      try {
        records.add(OneRepMaxRecord.fromMap(doc.id, doc.data()));
      } catch (_) {
        // A broken record is skipped so the others still show.
      }
    }
    return records;
  }

  @override
  Future<void> saveRecord(OneRepMaxRecord record) async {
    await _collection.doc(record.lift.name).set(record.toMap());
  }

  @override
  Future<void> deleteRecord(Lift lift) async {
    await _collection.doc(lift.name).delete();
  }
}
