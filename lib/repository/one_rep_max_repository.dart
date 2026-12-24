// Owner: Rochak

import 'package:resolve/model/one_rep_max.dart';

// Keeps one saved one-rep max for each lift.
abstract class OneRepMaxRepository {
  Future<List<OneRepMaxRecord>> getRecords();

  // Replaces what was saved for the same lift.
  Future<void> saveRecord(OneRepMaxRecord record);

  Future<void> deleteRecord(Lift lift);
}
