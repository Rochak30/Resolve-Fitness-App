/// Pure formatting helpers for Run Details and Run History UI.
class RunFormatters {
  RunFormatters._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatClock(int totalSeconds) {
    if (totalSeconds < 0) totalSeconds = 0;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) return '$hours:$mm:$ss';
    return '$mm:$ss';
  }

  static String formatDistanceKm(double meters) {
    return (meters / 1000.0).toStringAsFixed(2);
  }

  static String formatDate(DateTime date) {
    return '${_months[date.month - 1]} ${date.day}, ${date.year}';
  }

  static String formatTime(DateTime date) {
    final hour24 = date.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  /// Formats difference from average pace in seconds per km (negative = faster).
  static String formatPaceDiff(
    double splitPaceSecPerKm,
    double avgPaceSecPerKm,
  ) {
    final diff = (splitPaceSecPerKm - avgPaceSecPerKm).round();
    if (diff == 0) return '0s';
    final sign = diff > 0 ? '+' : '-';
    return '$sign${diff.abs()}s';
  }
}
