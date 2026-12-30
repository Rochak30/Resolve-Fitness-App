import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:resolve/model/running_program.dart';

const String runningProgramsAssetPath = 'test_data/running_programs.json';

Future<List<RunningProgram>> loadBundledRunningPrograms({
  AssetBundle? bundle,
}) async {
  final raw = await (bundle ?? rootBundle).loadString(runningProgramsAssetPath);
  return parseRunningProgramsCatalog(raw);
}

List<RunningProgram> parseRunningProgramsCatalog(String raw) {
  final decoded = json.decode(raw);
  if (decoded is! Map) {
    throw const FormatException(
      'Running programs catalog must be a JSON object.',
    );
  }
  final programs = <RunningProgram>[];
  for (final entry in decoded.entries) {
    final key = entry.key;
    final value = entry.value;
    if (key is! String || value is! Map) continue;
    try {
      programs.add(
        RunningProgram.fromMap(key, Map<String, dynamic>.from(value)),
      );
    } on FormatException {
      // Skip malformed entries instead of failing the whole catalog.
    }
  }
  programs.sort((a, b) {
    final order = a.sortOrder.compareTo(b.sortOrder);
    if (order != 0) return order;
    return a.title.compareTo(b.title);
  });
  return List.unmodifiable(programs);
}
