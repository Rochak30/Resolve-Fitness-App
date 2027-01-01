// Owner: Aayusha

import 'package:resolve/model/run_entry.dart';

class RunEntryRepository {
  static final List<RunEntry> _entries = [
    RunEntry(
      id: 'r1',
      type: 'Manual',
      date: DateTime(2026, 12, 28),
      distanceKm: 5,
      durationSeconds: 1680,
      notes: 'Morning run',
    ),
    RunEntry(
      id: 'r2',
      type: 'Treadmill',
      date: DateTime(2026, 12, 30),
      distanceKm: 3,
      durationSeconds: 1080,
      incline: 2,
    ),
  ];

  static List<RunEntry> getAll() => List.of(_entries);

  static void add(RunEntry entry) => _entries.insert(0, entry);
}