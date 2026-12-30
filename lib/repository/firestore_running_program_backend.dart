import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/running_progress.dart';
import 'package:resolve/repository/running_program_backend.dart';

/// Firestore layout for Running Programs:
/// - `running_programs/{programId}` — shared catalog seeded by an admin
///   script. Clients can only read it; rules deny all client writes.
/// - `users/{uid}/running_progress/{programId}` — per-program progress.
///   Kept when leaving or switching programs.
/// - `users/{uid}/running_active/current` — the single active program id.
class FirestoreRunningProgramBackend implements RunningProgramBackend {
  static const String catalogCollection = 'running_programs';
  static const String progressCollection = 'running_progress';
  static const String activeCollection = 'running_active';
  static const String activeDocId = 'current';

  final FirebaseFirestore? firestore;
  final FirebaseAuth? auth;
  final bool useFirestore;

  FirestoreRunningProgramBackend({
    this.firestore,
    this.auth,
    this.useFirestore = true,
  });

  FirebaseFirestore? get _db {
    if (!useFirestore) return null;
    if (firestore != null) return firestore;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance;
  }

  @override
  String? get userId {
    if (auth != null) return auth!.currentUser?.uid;
    if (Firebase.apps.isEmpty) return null;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  FirebaseFirestore _requireDb() {
    final db = _db;
    if (db == null) {
      throw StateError('Firestore is not available.');
    }
    return db;
  }

  String _requireUid() {
    final uid = userId;
    if (uid == null || uid.isEmpty) {
      throw StateError('No signed-in user.');
    }
    return uid;
  }

  DocumentReference<Map<String, dynamic>> _progressDoc(
    String uid,
    String programId,
  ) {
    return _requireDb()
        .collection('users')
        .doc(uid)
        .collection(progressCollection)
        .doc(programId);
  }

  DocumentReference<Map<String, dynamic>> _activeDoc(String uid) {
    return _requireDb()
        .collection('users')
        .doc(uid)
        .collection(activeCollection)
        .doc(activeDocId);
  }

  @override
  Future<List<RunningProgram>> fetchCatalog() async {
    final db = _requireDb();
    final snapshot = await db.collection(catalogCollection).get();
    final programs = <RunningProgram>[];
    for (final doc in snapshot.docs) {
      try {
        programs.add(RunningProgram.fromMap(doc.id, doc.data()));
      } on FormatException {
        // Skip malformed catalog documents instead of failing the list.
      }
    }
    programs.sort((a, b) {
      final order = a.sortOrder.compareTo(b.sortOrder);
      if (order != 0) return order;
      return a.title.compareTo(b.title);
    });
    return List.unmodifiable(programs);
  }

  @override
  Future<Map<String, RunningProgress>> fetchAllProgress() async {
    final uid = _requireUid();
    final snapshot = await _requireDb()
        .collection('users')
        .doc(uid)
        .collection(progressCollection)
        .get();
    final result = <String, RunningProgress>{};
    for (final doc in snapshot.docs) {
      final parsed = _progressFromDoc(doc.id, doc.data());
      if (parsed != null) result[parsed.programId] = parsed;
    }
    return Map.unmodifiable(result);
  }

  @override
  Future<RunningProgress?> fetchProgress(String programId) async {
    final uid = _requireUid();
    final snapshot = await _progressDoc(uid, programId).get();
    if (!snapshot.exists) return null;
    final data = snapshot.data();
    if (data == null) return null;
    return _progressFromDoc(programId, data);
  }

  @override
  Future<void> saveProgress(RunningProgress progress) async {
    final uid = _requireUid();
    final completed = <String, Timestamp>{
      for (final entry in progress.completedSessions.entries)
        entry.key: Timestamp.fromDate(entry.value),
    };
    await _progressDoc(uid, progress.programId).set({
      'programId': progress.programId,
      'startedAt': Timestamp.fromDate(progress.startedAt),
      'completedSessions': completed,
      'updatedAt': Timestamp.fromDate(progress.updatedAt ?? DateTime.now()),
    });
  }

  @override
  Future<String?> fetchActiveProgramId() async {
    final uid = _requireUid();
    final snapshot = await _activeDoc(uid).get();
    if (!snapshot.exists) return null;
    final value = snapshot.data()?['programId'];
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  @override
  Future<void> saveActiveProgramId(String programId) async {
    final uid = _requireUid();
    await _activeDoc(uid).set({
      'programId': programId,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  @override
  Future<void> clearActiveProgramId() async {
    final uid = _requireUid();
    await _activeDoc(uid).delete();
  }

  RunningProgress? _progressFromDoc(String docId, Map<String, dynamic> data) {
    final programId = (data['programId'] as String?)?.trim();
    if (programId == null || programId.isEmpty || programId != docId) {
      return null;
    }
    final startedAt = _toDateTime(data['startedAt']);
    if (startedAt == null) return null;

    final completed = <String, DateTime>{};
    final rawCompleted = data['completedSessions'];
    if (rawCompleted is Map) {
      for (final entry in rawCompleted.entries) {
        final key = entry.key;
        if (key is! String || key.trim().isEmpty) continue;
        final completedAt = _toDateTime(entry.value);
        if (completedAt != null) completed[key] = completedAt;
      }
    }
    return RunningProgress(
      programId: programId,
      startedAt: startedAt,
      completedSessions: Map.unmodifiable(completed),
      updatedAt: _toDateTime(data['updatedAt']),
    );
  }

  DateTime? _toDateTime(Object? value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
