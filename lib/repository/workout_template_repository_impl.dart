// Owner: Rochak

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:resolve/model/workout_template.dart';
import 'package:resolve/repository/workout_template_repository.dart';

// Keeps each user's templates in Firestore, under users/{uid}/workoutTemplates.
class WorkoutTemplateRepositoryImpl implements WorkoutTemplateRepository {
  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;

  WorkoutTemplateRepositoryImpl({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  }) : _customAuth = auth,
       _customFirestore = firestore;

  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _customFirestore ?? FirebaseFirestore.instance;

  // ---------- The user's own folder of templates ----------
  CollectionReference<Map<String, dynamic>> get _collection {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw Exception('Please sign in to use your templates.');
    }
    return _db.collection('users').doc(user.uid).collection('workoutTemplates');
  }

  @override
  Future<List<WorkoutTemplate>> getTemplates() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _collection
        .get();

    final List<WorkoutTemplate> templates = [];
    for (final doc in snapshot.docs) {
      try {
        templates.add(WorkoutTemplate.fromMap(doc.id, doc.data()));
      } catch (_) {
        // A broken template is skipped so the others still show.
      }
    }

    templates.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return templates;
  }

  @override
  Future<void> saveTemplate(WorkoutTemplate template) async {
    final CollectionReference<Map<String, dynamic>> collection = _collection;
    final String id = template.id.isEmpty ? collection.doc().id : template.id;
    await collection.doc(id).set(template.copyWith(id: id).toMap());
  }

  @override
  Future<void> deleteTemplate(String id) async {
    await _collection.doc(id).delete();
  }
}
