// Owner: Rochak

// Shows 15 as "15.0" and keeps the second decimal of 16.25.
String formatKg(double kg) {
  final bool needsTwoDecimals = (kg * 10) % 1 != 0;
  return kg.toStringAsFixed(needsTwoDecimals ? 2 : 1);
}
