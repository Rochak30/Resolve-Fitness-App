// Owner: Rochak

// The lifts a one-rep max can be saved for.
enum Lift {
  squat,
  benchPress,
  deadlift,
  overheadPress,
  barbellRow;

  String get label {
    switch (this) {
      case Lift.squat:
        return 'Squat';
      case Lift.benchPress:
        return 'Bench press';
      case Lift.deadlift:
        return 'Deadlift';
      case Lift.overheadPress:
        return 'Overhead press';
      case Lift.barbellRow:
        return 'Barbell row';
    }
  }
}

// Long sets say less about a single heavy rep, so this is the most accepted.
const int maxRepsForEstimate = 12;

// The Epley formula. A set of one rep already is the one-rep max.
double estimateOneRepMax(double kg, int reps) {
  if (reps == 1) return kg;
  return kg * (1 + reps / 30);
}

// A share of the one-rep max, rounded to the nearest 2.5 kg so that it can
// be loaded on a bar.
double workingWeight(double oneRepMax, int percent) {
  return (oneRepMax * percent / 100 / 2.5).round() * 2.5;
}

// One row of the working weights table.
class WorkingZone {
  final int percent;
  final String reps; // About how many reps can be done at this weight.
  final String purpose;

  const WorkingZone({
    required this.percent,
    required this.reps,
    required this.purpose,
  });
}

const List<WorkingZone> workingZones = [
  WorkingZone(percent: 95, reps: '2', purpose: 'Max strength'),
  WorkingZone(percent: 90, reps: '3-4', purpose: 'Max strength'),
  WorkingZone(percent: 85, reps: '5-6', purpose: 'Strength'),
  WorkingZone(percent: 80, reps: '7-8', purpose: 'Strength'),
  WorkingZone(percent: 75, reps: '9-10', purpose: 'Muscle'),
  WorkingZone(percent: 70, reps: '11-12', purpose: 'Muscle'),
  WorkingZone(percent: 65, reps: '13-15', purpose: 'Muscle'),
  WorkingZone(percent: 60, reps: '16-20', purpose: 'Light'),
  WorkingZone(percent: 55, reps: '20+', purpose: 'Light'),
];

// The set a one-rep max was worked out from.
class OneRepMaxRecord {
  final Lift lift;
  final double kg;
  final int reps;

  const OneRepMaxRecord({
    required this.lift,
    required this.kg,
    required this.reps,
  });

  double get oneRepMax => estimateOneRepMax(kg, reps);

  // The estimate is saved too, so it can be read straight from the database.
  Map<String, dynamic> toMap() {
    return {'kg': kg, 'reps': reps, 'oneRepMax': oneRepMax};
  }

  // The lift's name is the id of the saved record.
  factory OneRepMaxRecord.fromMap(String id, Map<String, dynamic> map) {
    return OneRepMaxRecord(
      lift: Lift.values.byName(id),
      kg: (map['kg'] as num).toDouble(),
      reps: (map['reps'] as num).toInt(),
    );
  }
}
