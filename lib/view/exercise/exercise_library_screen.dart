// Owner: Aayusha

import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/model/exercise_model.dart';
import 'package:resolve/repository/exercise_library_repository.dart';
import 'package:resolve/view/exercise/widgets/exercise_card.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  const ExerciseLibraryScreen({super.key});

  @override
  State<ExerciseLibraryScreen> createState() => _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  final List<String> _muscles = ['All', ...ExerciseLibraryRepository.muscleGroups];
  String _selected = 'All';

  List<Exercise> get _exercises => _selected == 'All'
      ? ExerciseLibraryRepository.getAll()
      : ExerciseLibraryRepository.getByMuscle(_selected);

  @override
  Widget build(BuildContext context) {
    final list = _exercises;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.dark),
        title: const Text(
          'Exercise Library',
          style: TextStyle(color: AppColors.dark, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Browse by muscle group',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _muscles.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final m = _muscles[i];
                  return ChoiceChip(
                    label: Text(m),
                    selected: _selected == m,
                    showCheckmark: false,
                    selectedColor: AppColors.teal,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    labelStyle: const TextStyle(color: AppColors.dark),
                    onSelected: (_) => setState(() => _selected = m),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '${list.length} exercises',
              style: const TextStyle(color: AppColors.slate),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, i) => ExerciseCard(exercise: list[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
