// Firestore test-data guard for calisthenics.
//
// The JSON files in test_data/ are importable into Firestore (console
// import or emulator importer) and mirror the app's bundled seed catalog.
//
// Regenerate them from the seed catalog with:
//   $env:GENERATE_CALISTHENICS_SEED='1'; flutter test test/calisthenics_seed_test.dart
//
// This test also permanently asserts the JSON matches the repository seed,
// so the test data can never silently drift from the app.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/model/calisthenics_program.dart';
import 'package:resolve/repository/calisthenics_repository_impl.dart';

CalisthenicsSetLog _set(
  String exerciseId,
  String exerciseName,
  String muscle,
  int levelIndex,
  String levelName,
  int reps, {
  int rpe = 8,
}) {
  return CalisthenicsSetLog(
    exerciseId: exerciseId,
    exerciseName: exerciseName,
    muscle: muscle,
    levelIndex: levelIndex,
    levelName: levelName,
    reps: reps,
    rpe: rpe,
  );
}

Map<String, dynamic> _sampleLogs() {
  return {
    'cal_log_001': CalisthenicsSessionLog(
      programId: 'cal_001',
      programTitle: 'Beginner Foundations',
      dayTitle: 'Full Body A',
      weekNumber: 1,
      completedAt: DateTime(2026, 12, 7, 18, 30),
      durationSeconds: 1800,
      bodyweightKg: 70,
      sets: [
        _set('cal_ex_incline_pushup', 'Push-Up Progression', 'Chest', 1, 'Incline Push-Up', 8, rpe: 7),
        _set('cal_ex_incline_pushup', 'Push-Up Progression', 'Chest', 1, 'Incline Push-Up', 8),
        _set('cal_ex_incline_pushup', 'Push-Up Progression', 'Chest', 1, 'Incline Push-Up', 7),
        _set('cal_ex_squat', 'Squat Progression', 'Quads', 1, 'Air Squat', 12, rpe: 7),
        _set('cal_ex_squat', 'Squat Progression', 'Quads', 1, 'Air Squat', 12),
        _set('cal_ex_squat', 'Squat Progression', 'Quads', 1, 'Air Squat', 11),
        _set('cal_ex_table_row', 'Horizontal Row', 'Back', 0, 'Table Row (bent knees)', 10, rpe: 7),
        _set('cal_ex_table_row', 'Horizontal Row', 'Back', 0, 'Table Row (bent knees)', 10),
        _set('cal_ex_table_row', 'Horizontal Row', 'Back', 0, 'Table Row (bent knees)', 9),
      ],
    ).toMap(),
    'cal_log_002': CalisthenicsSessionLog(
      programId: 'cal_001',
      programTitle: 'Beginner Foundations',
      dayTitle: 'Full Body A',
      weekNumber: 2,
      completedAt: DateTime(2026, 12, 14, 18, 30),
      durationSeconds: 1900,
      bodyweightKg: 70,
      sets: [
        _set('cal_ex_incline_pushup', 'Push-Up Progression', 'Chest', 1, 'Incline Push-Up', 12),
        _set('cal_ex_incline_pushup', 'Push-Up Progression', 'Chest', 1, 'Incline Push-Up', 12),
        _set('cal_ex_incline_pushup', 'Push-Up Progression', 'Chest', 1, 'Incline Push-Up', 12, rpe: 9),
        _set('cal_ex_squat', 'Squat Progression', 'Quads', 1, 'Air Squat', 15),
        _set('cal_ex_squat', 'Squat Progression', 'Quads', 1, 'Air Squat', 15),
        _set('cal_ex_squat', 'Squat Progression', 'Quads', 1, 'Air Squat', 14, rpe: 9),
      ],
    ).toMap(),
  };
}

void main() {
  test('calisthenics Firestore test data matches the bundled seed catalog', () async {
    final repo = CalisthenicsRepositoryImpl(useFirestore: false);
    final programs = await repo.fetchAll();
    final encoder = const JsonEncoder.withIndent('  ');

    if (Platform.environment['GENERATE_CALISTHENICS_SEED'] == '1') {
      final programsJson = {
        for (final program in programs) program.id: program.toMap(),
      };
      final programsFile = File('test_data/calisthenics_programs.json');
      await programsFile.create(recursive: true);
      await programsFile.writeAsString(encoder.convert(programsJson));

      final logsFile = File('test_data/calisthenics_logs.json');
      await logsFile.writeAsString(encoder.convert(_sampleLogs()));
    }

    final programsRaw = await File(
      'test_data/calisthenics_programs.json',
    ).readAsString();
    final decodedPrograms = json.decode(programsRaw) as Map<String, dynamic>;
    expect(decodedPrograms.keys, programs.map((p) => p.id).toSet());

    for (final program in programs) {
      final doc = Map<String, dynamic>.from(decodedPrograms[program.id] as Map);
      final parsed = CalisthenicsProgram.fromMap(program.id, doc);
      expect(parsed.title, program.title);
      expect(parsed.weeks, program.weeks);
      expect(parsed.daysPerWeek, program.daysPerWeek);
      expect(parsed.moveCount, program.moveCount);
      expect(parsed.week.length, 7);
    }

    final logsRaw = await File('test_data/calisthenics_logs.json').readAsString();
    final decodedLogs = json.decode(logsRaw) as Map<String, dynamic>;
    expect(decodedLogs.keys, containsAll(<String>['cal_log_001', 'cal_log_002']));
    for (final entry in decodedLogs.entries) {
      final log = CalisthenicsSessionLog.fromMap(
        Map<String, dynamic>.from(entry.value as Map),
      );
      expect(log.totalSets, greaterThan(0));
      expect(log.totalReps, greaterThan(0));
      expect(log.programId, 'cal_001');
    }
  });
}
