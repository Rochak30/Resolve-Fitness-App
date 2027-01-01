// Owner: Rochak
// US-7.3 Run history.

// How far back the run history looks.
enum RunPeriod {
  week('Last 7 days', 7),
  month('Last 30 days', 30),
  all('All time', null);

  final String label;
  final int? days;

  const RunPeriod(this.label, this.days);

  // Today counts as the first day.
  bool includes(DateTime date, DateTime today) {
    final int? days = this.days;
    if (days == null) return true;
    final DateTime firstDay = DateTime(
      today.year,
      today.month,
      today.day - days + 1,
    );
    return !date.isBefore(firstDay);
  }
}
