// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/model/difficulty_level.dart';
import 'package:resolve/model/level_workout.dart';
import 'package:resolve/repository/level_workout_repository.dart';
import 'package:resolve/view/difficulty/widgets/level_card.dart';

class DifficultyLevelsScreen extends StatefulWidget {
  const DifficultyLevelsScreen({super.key});

  @override
  State<DifficultyLevelsScreen> createState() => _DifficultyLevelsScreenState();
}

class _DifficultyLevelsScreenState extends State<DifficultyLevelsScreen> {
  static const Color _primary = Color(0xFF006B5A);
  static const Color _primaryLight = Color(0xFF2E9C86);
  static const Color _bg = Color(0xFFEEF3F2);
  static const Color _text = Color(0xFF1F2D2B);
  static const Color _muted = Color(0xFF6B7C79);
  static const Color _soft = Color(0xFFD9F0EA);
  static const Color _border = Color(0xFFD5DEDC);

  DifficultyLevel _selected = DifficultyLevel.beginner;

  Widget _stat(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _hero(List<LevelWorkout> list) {
    final total = list.fold<int>(0, (sum, w) => sum + w.minutes);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_primary, _primaryLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x26FFFFFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'YOUR LEVEL',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _selected.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _selected.description,
            style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _stat(Icons.fitness_center, '${list.length} workouts'),
              const SizedBox(width: 10),
              _stat(Icons.timer_outlined, '$total min total'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _workoutTile(LevelWorkout w) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Row(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [_primary, _primaryLight],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.fitness_center, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _soft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    w.level.label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _primary,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  w.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _text,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 14, color: _muted),
                    const SizedBox(width: 4),
                    Text(
                      '${w.minutes} min • ${w.focus}',
                      style: const TextStyle(fontSize: 12, color: _muted),
                    ),
                  ],
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Starting ${w.name}')),
            ),
            child: Container(
              height: 40,
              width: 40,
              decoration: const BoxDecoration(
                color: _primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.play_arrow_rounded, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final workouts = LevelWorkoutRepository.getByLevel(_selected);

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        iconTheme: const IconThemeData(color: _text),
        title: const Text(
          'Difficulty Levels',
          style: TextStyle(color: _text, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _hero(workouts),
            const SizedBox(height: 16),
            Row(
              children: List.generate(DifficultyLevel.values.length, (i) {
                final level = DifficultyLevel.values[i];
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: i < DifficultyLevel.values.length - 1 ? 8 : 0,
                    ),
                    child: LevelCard(
                      level: level,
                      selected: _selected == level,
                      onTap: () => setState(() => _selected = level),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Workouts for you',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: _text,
                  ),
                ),
                Text(
                  '${workouts.length} available',
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: ListView(
                  key: ValueKey(_selected),
                  children: workouts.map(_workoutTile).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}