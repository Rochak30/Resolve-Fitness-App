import 'dart:convert';
import 'dart:io';

import 'package:resolve/model/running_program.dart';
import 'package:resolve/model/running_progress.dart';
import 'package:resolve/repository/running_program_backend.dart';

List<RunningProgram> loadSeedRunningPrograms() {
  final raw = File('test_data/running_programs.json').readAsStringSync();
  final decoded = json.decode(raw) as Map<String, dynamic>;
  final programs = <RunningProgram>[];
  for (final entry in decoded.entries) {
    programs.add(
      RunningProgram.fromMap(
        entry.key,
        Map<String, dynamic>.from(entry.value as Map),
      ),
    );
  }
  programs.sort((a, b) {
    final order = a.sortOrder.compareTo(b.sortOrder);
    return order != 0 ? order : a.title.compareTo(b.title);
  });
  return programs;
}

/// In-memory [RunningProgramBackend] mirroring the Firestore layout per user.
class InMemoryRunningProgramBackend implements RunningProgramBackend {
  @override
  String? userId;

  List<RunningProgram> catalog;

  final Map<String, Map<String, RunningProgress>> _progressByUser = {};
  final Map<String, String?> activeByUser = {};

  bool failFetchCatalog = false;
  Future<void>? loadGate;

  int saveProgressCalls = 0;
  int saveActiveCalls = 0;
  int clearActiveCalls = 0;

  InMemoryRunningProgramBackend({
    this.userId = 'user-1',
    List<RunningProgram>? catalog,
  }) : catalog = catalog ?? loadSeedRunningPrograms();

  Map<String, RunningProgress> progressFor(String uid) =>
      _progressByUser.putIfAbsent(uid, () => {});

  String? activeFor(String uid) => activeByUser[uid];

  @override
  Future<List<RunningProgram>> fetchCatalog() async {
    final gate = loadGate;
    if (gate != null) await gate;
    if (failFetchCatalog) throw StateError('catalog failed');
    return List.unmodifiable(catalog);
  }

  @override
  Future<Map<String, RunningProgress>> fetchAllProgress() async {
    final uid = userId;
    if (uid == null) throw StateError('signed out');
    return Map.unmodifiable(progressFor(uid));
  }

  @override
  Future<RunningProgress?> fetchProgress(String programId) async {
    final uid = userId;
    if (uid == null) throw StateError('signed out');
    return progressFor(uid)[programId];
  }

  @override
  Future<void> saveProgress(RunningProgress progress) async {
    final uid = userId;
    if (uid == null) throw StateError('signed out');
    saveProgressCalls++;
    progressFor(uid)[progress.programId] = progress;
  }

  @override
  Future<String?> fetchActiveProgramId() async {
    final uid = userId;
    if (uid == null) throw StateError('signed out');
    return activeByUser[uid];
  }

  @override
  Future<void> saveActiveProgramId(String programId) async {
    final uid = userId;
    if (uid == null) throw StateError('signed out');
    saveActiveCalls++;
    activeByUser[uid] = programId;
  }

  @override
  Future<void> clearActiveProgramId() async {
    final uid = userId;
    if (uid == null) throw StateError('signed out');
    clearActiveCalls++;
    activeByUser[uid] = null;
  }
}
