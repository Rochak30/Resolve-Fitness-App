// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/model/core_exercise.dart';
import 'package:resolve/repository/core_training_repository.dart';
import 'package:resolve/view/core_training/core_theme.dart';
import 'package:resolve/view/core_training/hold_timer_screen.dart';
import 'package:resolve/view/core_training/widgets/core_exercise_card.dart';

class CoreTrainingScreen extends StatefulWidget {
  const CoreTrainingScreen({super.key});

  @override
  State<CoreTrainingScreen> createState() => _CoreTrainingScreenState();
}

class _CoreTrainingScreenState extends State<CoreTrainingScreen> {
  String _level = 'All';

  void _open(CoreExercise e) {
    if (e.isTimed) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => HoldTimerScreen(exercise: e)),
      );
    } else {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                e.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: CoreTheme.text,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${e.sets} sets x ${e.reps} reps',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: CoreTheme.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(e.description,
                  style: const TextStyle(color: CoreTheme.muted)),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: CoreTheme.soft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb_outline,
                        color: CoreTheme.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(e.tip,
                          style: const TextStyle(color: CoreTheme.text)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    }
  }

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

  Widget _hero(List<CoreExercise> all) {
    final timed = all.where((e) => e.isTimed).length;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [CoreTheme.primary, CoreTheme.primaryLight],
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
              'CORE TRAINING',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Build a strong core',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Timed holds and core moves for every level.',
            style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 14),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _stat(Icons.fitness_center, '${all.length} exercises'),
              const SizedBox(width: 10),
              _stat(Icons.timer_outlined, '$timed timed holds'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _levelChip(String level) {
    final selected = _level == level;
    return GestureDetector(
      onTap: () => setState(() => _level = level),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? CoreTheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? CoreTheme.primary : CoreTheme.border,
          ),
        ),
        child: Text(
          level,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : CoreTheme.text,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = CoreTrainingRepository.getAll();
    final list = CoreTrainingRepository.getByLevel(_level);

    return Scaffold(
      backgroundColor: CoreTheme.background,
      appBar: AppBar(
        backgroundColor: CoreTheme.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: CoreTheme.text),
        title: const Text(
          'Core Training',
          style: TextStyle(
            color: CoreTheme.text,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _hero(all),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: CoreTrainingRepository.levels
                  .map((l) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _levelChip(l),
              ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Exercises',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: CoreTheme.text,
                ),
              ),
              Text(
                '${list.length} available',
                style: const TextStyle(fontSize: 12, color: CoreTheme.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...list.map((e) => CoreExerciseCard(
            exercise: e,
            onTap: () => _open(e),
          )),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}