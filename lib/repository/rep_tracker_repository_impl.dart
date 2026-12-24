import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/repository/rep_tracker_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RepTrackerRepositoryImpl implements RepTrackerRepository {
  static const String _usersCollection = 'users';
  static const String _sessionsCollection = 'rep_sessions';
  static const String _settingsCollection = 'rep_tracker_settings';
  static const String _settingsDocId = 'preferences';
  static const String _sessionsKeyPrefix = 'resolve_rep_tracker_sessions_v1';
  static const String _settingsKeyPrefix = 'resolve_rep_tracker_settings_v1';
  static const String _pendingUpsertsKeyPrefix =
      'resolve_rep_tracker_pending_upserts_v1';
  static const String _pendingDeletesKeyPrefix =
      'resolve_rep_tracker_pending_deletes_v1';

  final FirebaseFirestore? _customFirestore;
  final FirebaseAuth? _customAuth;
  final bool _useFirestore;
  final Random _random = Random();

  RepTrackerRepositoryImpl({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    this._useFirestore = true,
  })  : _customFirestore = firestore,
        _customAuth = auth;

  FirebaseFirestore? get _db {
    if (!_useFirestore) return null;
    if (_customFirestore != null) return _customFirestore;
    if (Firebase.apps.isEmpty) return null;
    return FirebaseFirestore.instance;
  }

  String? get _uid {
    if (!_useFirestore) return null;
    try {
      final auth = _customAuth ??
          (Firebase.apps.isEmpty ? null : FirebaseAuth.instance);
      final uid = auth?.currentUser?.uid;
      if (uid == null || uid.trim().isEmpty) return null;
      return uid;
    } catch (_) {
      return null;
    }
  }

  String get _scope => _uid ?? 'local';

  CollectionReference<Map<String, dynamic>>? get _remoteSessions {
    final db = _db;
    final uid = _uid;
    if (db == null || uid == null) return null;
    return db
        .collection(_usersCollection)
        .doc(uid)
        .collection(_sessionsCollection);
  }

  DocumentReference<Map<String, dynamic>>? get _remoteSettings {
    final db = _db;
    final uid = _uid;
    if (db == null || uid == null) return null;
    return db
        .collection(_usersCollection)
        .doc(uid)
        .collection(_settingsCollection)
        .doc(_settingsDocId);
  }

  String get _sessionsKey => '${_sessionsKeyPrefix}_$_scope';

  String get _settingsKey => '${_settingsKeyPrefix}_$_scope';

  String get _pendingUpsertsKey => '${_pendingUpsertsKeyPrefix}_$_scope';

  String get _pendingDeletesKey => '${_pendingDeletesKeyPrefix}_$_scope';

  List<RepSession> _sorted(List<RepSession> sessions) {
    final copy = List<RepSession>.from(sessions)
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    return List<RepSession>.unmodifiable(copy);
  }

  Future<List<RepSession>> _readLocalSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionsKey);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = json.decode(raw);
      if (decoded is! List) return [];
      final result = <RepSession>[];
      for (final item in decoded) {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        final id = map['id'];
        if (id is! String) continue;
        try {
          result.add(RepSession.fromMap(id, map));
        } catch (_) {}
      }
      return result;
    } catch (_) {
      return [];
    }
  }

  Future<void> _writeLocalSessions(List<RepSession> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = _sorted(sessions);
    final encoded = sorted
        .map((session) => {...session.toJson(), 'id': session.id})
        .toList();
    final success = await prefs.setString(_sessionsKey, json.encode(encoded));
    if (!success) {
      throw Exception('Could not save reps on this device.');
    }
  }

  Future<Set<String>> _readIdSet(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.trim().isEmpty) return <String>{};
    try {
      final decoded = json.decode(raw);
      if (decoded is! List) return <String>{};
      return decoded.whereType<String>().toSet();
    } catch (_) {
      return <String>{};
    }
  }

  Future<void> _writeIdSet(String key, Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = ids.toList()..sort();
    await prefs.setString(key, json.encode(sorted));
  }

  Future<void> _addPendingUpsert(String sessionId) async {
    final pending = await _readIdSet(_pendingUpsertsKey);
    pending.add(sessionId);
    await _writeIdSet(_pendingUpsertsKey, pending);
  }

  Future<void> _removePendingUpsert(String sessionId) async {
    final pending = await _readIdSet(_pendingUpsertsKey);
    if (pending.remove(sessionId)) {
      await _writeIdSet(_pendingUpsertsKey, pending);
    }
  }

  Future<void> _addPendingDelete(String sessionId) async {
    final pending = await _readIdSet(_pendingDeletesKey);
    pending.add(sessionId);
    await _writeIdSet(_pendingDeletesKey, pending);
  }

  Future<void> _removePendingDelete(String sessionId) async {
    final pending = await _readIdSet(_pendingDeletesKey);
    if (pending.remove(sessionId)) {
      await _writeIdSet(_pendingDeletesKey, pending);
    }
  }

  @override
  Future<List<RepSession>> fetchSessions() async {
    final local = await _readLocalSessions();
    final remote = _remoteSessions;
    if (remote == null) return _sorted(local);

    final pendingDeletes = await _readIdSet(_pendingDeletesKey);
    final remainingDeletes = <String>{};
    for (final id in pendingDeletes) {
      try {
        await remote.doc(id).delete();
      } catch (_) {
        remainingDeletes.add(id);
      }
    }
    if (remainingDeletes.length != pendingDeletes.length) {
      await _writeIdSet(_pendingDeletesKey, remainingDeletes);
    }

    final localById = <String, RepSession>{
      for (final session in local) session.id: session,
    };
    final pendingUpserts = await _readIdSet(_pendingUpsertsKey);
    final remainingUpserts = <String>{};
    for (final id in pendingUpserts) {
      final session = localById[id];
      if (session == null) continue;
      try {
        await remote.doc(id).set(session.toMap());
      } catch (_) {
        remainingUpserts.add(id);
      }
    }
    if (remainingUpserts.length != pendingUpserts.length) {
      await _writeIdSet(_pendingUpsertsKey, remainingUpserts);
    }

    final merged = <String, RepSession>{};
    try {
      final snapshot = await remote.get();
      for (final doc in snapshot.docs) {
        try {
          merged[doc.id] = RepSession.fromMap(doc.id, doc.data());
        } catch (_) {}
      }
    } catch (_) {
      return _sorted(local);
    }

    for (final id in remainingDeletes) {
      merged.remove(id);
    }
    for (final id in remainingUpserts) {
      final session = localById[id];
      if (session != null) merged[id] = session;
    }

    final result = _sorted(merged.values.toList());
    try {
      await _writeLocalSessions(result);
    } catch (_) {}
    return result;
  }

  @override
  Future<RepSession> saveSession(RepSession session) async {
    final id = session.id.trim().isNotEmpty
        ? session.id.trim()
        : 'rep_${session.type.name}_'
            '${DateTime.now().microsecondsSinceEpoch}_'
            '${1000 + _random.nextInt(9000)}';
    final saved = session.copyWith(id: id);

    final local = await _readLocalSessions();
    final byId = <String, RepSession>{
      for (final item in local) item.id: item,
    };
    byId[saved.id] = saved;
    await _writeLocalSessions(byId.values.toList());

    await _removePendingDelete(saved.id);
    await _addPendingUpsert(saved.id);

    final remote = _remoteSessions;
    if (remote != null) {
      try {
        await remote.doc(saved.id).set(saved.toMap());
        await _removePendingUpsert(saved.id);
      } catch (_) {}
    }
    return saved;
  }

  @override
  Future<void> deleteSession(String sessionId) async {
    final local = await _readLocalSessions();
    await _writeLocalSessions(
      local.where((item) => item.id != sessionId).toList(),
    );

    await _removePendingUpsert(sessionId);
    await _addPendingDelete(sessionId);

    final remote = _remoteSessions;
    if (remote != null) {
      try {
        await remote.doc(sessionId).delete();
        await _removePendingDelete(sessionId);
      } catch (_) {}
    }
  }

  Future<RepTrackerSettings?> _readLocalSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map) return null;
      return RepTrackerSettings.fromMap(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeLocalSettings(RepTrackerSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final success = await prefs.setString(
      _settingsKey,
      json.encode(settings.toMap()),
    );
    if (!success) {
      throw Exception('Could not save tracker settings on this device.');
    }
  }

  @override
  Future<RepTrackerSettings> loadSettings() async {
    final local = await _readLocalSettings();
    final remote = _remoteSettings;
    if (remote == null) return local ?? RepTrackerSettings.defaults;

    try {
      final doc = await remote.get();
      final remoteSettings = doc.exists
          ? RepTrackerSettings.fromMap(doc.data() ?? const {})
          : null;

      if (remoteSettings != null &&
          (local == null ||
              !remoteSettings.updatedAt.isBefore(local.updatedAt))) {
        try {
          await _writeLocalSettings(remoteSettings);
        } catch (_) {}
        return remoteSettings;
      }

      if (local != null) {
        try {
          await remote.set(local.toMap());
        } catch (_) {}
        return local;
      }

      return RepTrackerSettings.defaults;
    } catch (_) {
      return local ?? RepTrackerSettings.defaults;
    }
  }

  @override
  Future<RepTrackerSettings> saveSettings(RepTrackerSettings settings) async {
    final stamped = settings.copyWith(updatedAt: DateTime.now());
    await _writeLocalSettings(stamped);

    final remote = _remoteSettings;
    if (remote != null) {
      try {
        await remote.set(stamped.toMap());
      } catch (_) {}
    }
    return stamped;
  }
}
