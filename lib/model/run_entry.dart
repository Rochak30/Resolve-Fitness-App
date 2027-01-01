// Owner: Aayusha

class RunEntry {
  final String id;
  final String type;
  final DateTime date;
  final double distanceKm;
  final int durationSeconds;
  final double incline;
  final double? paceOverride;
  final int? caloriesOverride;
  final String notes;

  const RunEntry({
    required this.id,
    required this.type,
    required this.date,
    required this.distanceKm,
    required this.durationSeconds,
    this.incline = 0,
    this.paceOverride,
    this.caloriesOverride,
    this.notes = '',
  });

  bool get isTreadmill => type == 'Treadmill';

  double get paceMinPerKm =>
      paceOverride ??
          (distanceKm == 0 ? 0 : (durationSeconds / 60) / distanceKm);

  int get calories =>
      caloriesOverride ?? (distanceKm * 62 * (1 + incline * 0.03)).round();

  String get paceLabel {
    final total = (paceMinPerKm * 60).round();
    final m = total ~/ 60;
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s /km';
  }

  String get durationLabel {
    final h = durationSeconds ~/ 3600;
    final m = (durationSeconds % 3600) ~/ 60;
    final s = durationSeconds % 60;
    if (h > 0) return '${h}h ${m}m';
    return '${m}m ${s}s';
  }

  String get dateLabel {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    return '$d/$m/${date.year}';
  }

  String get timeLabel {
    final h = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final m = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }
}