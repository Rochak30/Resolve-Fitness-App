import 'package:resolve/model/rep_tracker.dart';

abstract class RepTrackerRepository {
  Future<List<RepSession>> fetchSessions();

  Future<RepSession> saveSession(RepSession session);

  Future<void> deleteSession(String sessionId);

  Future<RepTrackerSettings> loadSettings();

  Future<RepTrackerSettings> saveSettings(RepTrackerSettings settings);
}
