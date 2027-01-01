import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:resolve/core/run_calculator.dart';
import 'package:resolve/model/completed_run.dart';

class RunNotSignedInException implements Exception {
  final String message;

  const RunNotSignedInException([this.message = 'User is not signed in.']);

  @override
  String toString() => message;
}

class RunRepository {
  static const String _usersCollection = 'users';
  static const String _runsSubcollection = 'runs';

  final FirebaseAuth? _customAuth;
  final FirebaseFirestore? _customFirestore;

  RunRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _customAuth = auth,
      _customFirestore = firestore;

  FirebaseAuth get _auth => _customAuth ?? FirebaseAuth.instance;
  FirebaseFirestore get _db => _customFirestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _runsCollection() {
    final uid = _auth.currentUser?.uid;
    if (uid == null || uid.trim().isEmpty) {
      throw const RunNotSignedInException();
    }
    return _db
        .collection(_usersCollection)
        .doc(uid)
        .collection(_runsSubcollection);
  }

  Future<CompletedRun> save(CompletedRun run) async {
    final col = _runsCollection();

    final filtered = RunCalculator.filterPoints(run.route);
    final withDistance = RunCalculator.addCumulativeDistance(filtered);
    final totalDistance = withDistance.isEmpty
        ? 0.0
        : withDistance.last.cumulativeMeters;
    final splits = RunCalculator.computeSplits(withDistance);
    final movingDuration = run.durationSeconds > 0
        ? run.durationSeconds
        : (withDistance.length >= 2
              ? (withDistance.last.elapsedSeconds -
                        withDistance.first.elapsedSeconds)
                    .clamp(0, 1 << 30)
              : 0);
    final avgPace = (totalDistance > 0 && movingDuration > 0)
        ? movingDuration / (totalDistance / 1000.0)
        : 0.0;
    final simplifiedRoute = RunCalculator.simplifyRoute(
      withDistance,
      maxPoints: 1500,
    );

    final processed = run.copyWith(
      durationSeconds: movingDuration,
      distanceMeters: totalDistance,
      avgPaceSecPerKm: avgPace,
      elevationGainMeters: RunCalculator.elevationGainMeters(withDistance),
      route: simplifiedRoute,
      splits: splits,
    );

    if (processed.id.trim().isEmpty) {
      final docRef = await col.add(processed.toMap());
      return processed.copyWith(id: docRef.id);
    }

    await col.doc(processed.id).set(processed.toMap());
    return processed;
  }

  Future<List<CompletedRun>> fetchAll() async {
    final col = _runsCollection();
    final snapshot = await col.orderBy('startedAt', descending: true).get();

    final List<CompletedRun> runs = [];
    for (final doc in snapshot.docs) {
      runs.add(CompletedRun.fromMap(doc.id, doc.data()));
    }
    runs.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return runs;
  }

  Future<CompletedRun?> fetchById(String id) async {
    final col = _runsCollection();
    final doc = await col.doc(id).get();
    final data = doc.data();
    if (!doc.exists || data == null) return null;
    return CompletedRun.fromMap(doc.id, data);
  }

  Future<void> delete(String id) async {
    final col = _runsCollection();
    await col.doc(id).delete();
  }
}
