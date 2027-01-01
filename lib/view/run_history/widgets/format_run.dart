// Owner: Rochak

// Metres as kilometres: 5240 becomes 5.24.
String formatKm(double meters) => (meters / 1000).toStringAsFixed(2);

// Seconds as a clock: 1725 becomes 28:45, and 3725 becomes 1:02:05.
String formatRunTime(int totalSeconds) {
  final int hours = totalSeconds ~/ 3600;
  final String minutes = '${(totalSeconds % 3600) ~/ 60}';
  final String seconds = '${totalSeconds % 60}'.padLeft(2, '0');
  if (hours == 0) return '$minutes:$seconds';
  return '$hours:${minutes.padLeft(2, '0')}:$seconds';
}
