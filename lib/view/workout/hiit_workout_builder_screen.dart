import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/hiit_workout.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/model/workout_exercise.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/viewmodel/hiit_workout_viewmodel.dart';

/// Build-your-own HIIT workout. Saved to Firestore
/// `users/{uid}/hiit_workouts` (locally cached when signed out/offline)
/// via [HiitWorkoutViewModel.createCustomWorkout].
class HiitWorkoutBuilderScreen extends StatefulWidget {
  const HiitWorkoutBuilderScreen({super.key});

  @override
  State<HiitWorkoutBuilderScreen> createState() =>
      _HiitWorkoutBuilderScreenState();
}

class _ExerciseDraft {
  final TextEditingController name = TextEditingController();
  final TextEditingController sets = TextEditingController(text: '3');
  final TextEditingController reps = TextEditingController(text: '12');

  void dispose() {
    name.dispose();
    sets.dispose();
    reps.dispose();
  }
}

class _HiitWorkoutBuilderScreenState extends State<HiitWorkoutBuilderScreen> {
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _equipmentController = TextEditingController(text: 'Bodyweight');
  final _durationController = TextEditingController(text: '20');

  HiitCategory _category = HiitCategory.hiit;
  FitnessLevel _level = FitnessLevel.intermediate;
  int _rounds = 4;
  int _workSeconds = 40;
  int _restSeconds = 20;
  bool _isSaving = false;

  final List<_ExerciseDraft> _drafts = [_ExerciseDraft()];

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _equipmentController.dispose();
    _durationController.dispose();
    for (final d in _drafts) {
      d.dispose();
    }
    super.dispose();
  }

  void _addExercise() {
    setState(() => _drafts.add(_ExerciseDraft()));
  }

  void _removeExercise(int index) {
    setState(() {
      _drafts[index].dispose();
      _drafts.removeAt(index);
      if (_drafts.isEmpty) _drafts.add(_ExerciseDraft());
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      _showMessage('Give your workout a title first.');
      return;
    }

    final exercises = <WorkoutExercise>[];
    for (final draft in _drafts) {
      final name = draft.name.text.trim();
      if (name.isEmpty) continue;
      final sets = int.tryParse(draft.sets.text.trim()) ?? 3;
      final reps = int.tryParse(draft.reps.text.trim()) ?? 12;
      exercises.add(
        WorkoutExercise(
          id: 'hiit_custom_ex_${exercises.length + 1}',
          name: name,
          category: _category.label,
          muscle: '',
          equipment: _equipmentController.text.trim().isEmpty
              ? 'Bodyweight'
              : _equipmentController.text.trim(),
          cue: 'Form first — move with control.',
          tempo: 'Fast',
          imagePath: '',
          sets: sets.clamp(1, 20),
          targetKg: 0,
          targetReps: reps.clamp(1, 100),
          benchmarkKg: 0,
          benchmarkReps: reps.clamp(1, 100),
          restSeconds: _restSeconds,
        ),
      );
    }

    if (exercises.isEmpty) {
      _showMessage('Add at least one exercise with a name.');
      return;
    }

    final duration = int.tryParse(_durationController.text.trim()) ?? 20;
    final equipment = _equipmentController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final workout = HiitWorkout(
      id: '',
      title: title,
      subtitle: _subtitleController.text.trim().isEmpty
          ? 'My custom ${_category.label} workout.'
          : _subtitleController.text.trim(),
      durationMinutes: duration.clamp(5, 90),
      category: _category,
      level: _level,
      rounds: _rounds,
      workSeconds: _workSeconds,
      restSeconds: _restSeconds,
      equipment: equipment.isEmpty ? const ['Bodyweight'] : equipment,
      recoveryTip: 'Replace this tip: hydrate between rounds and stretch after finishing.',
      exercises: exercises,
      isCustom: true,
    );

    setState(() => _isSaving = true);
    try {
      final saved = await context
          .read<HiitWorkoutViewModel>()
          .createCustomWorkout(workout);
      if (!mounted) return;
      if (saved != null) {
        _showMessage('Saved "${saved.title}" to your workouts.');
        Navigator.of(context).pop();
      } else {
        _showMessage('Could not save your workout. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: ProfileColors.dark,
        title: const Text('Create my WOD'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _field(
              label: 'Workout title',
              controller: _titleController,
              hint: 'e.g. Garage EMOM Crusher',
            ),
            const SizedBox(height: 14),
            _field(
              label: 'Subtitle (optional)',
              controller: _subtitleController,
              hint: 'Short description of the vibe…',
            ),
            const SizedBox(height: 18),
            _sectionLabel('Style'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in HiitCategory.values)
                  ChoiceChip(
                    label: Text(category.label),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            _sectionLabel('Level'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final level in FitnessLevel.values)
                  ChoiceChip(
                    label: Text(level.label),
                    selected: _level == level,
                    onSelected: (_) => setState(() => _level = level),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            _stepperRow(
              label: 'Rounds',
              value: _rounds,
              onChanged: (v) => setState(() => _rounds = v.clamp(1, 12)),
            ),
            _stepperRow(
              label: 'Work seconds per interval',
              value: _workSeconds,
              step: 5,
              min: 10,
              max: 90,
              onChanged: (v) => setState(() => _workSeconds = v.clamp(10, 90)),
            ),
            _stepperRow(
              label: 'Rest seconds per interval',
              value: _restSeconds,
              step: 5,
              min: 0,
              max: 90,
              onChanged: (v) => setState(() => _restSeconds = v.clamp(0, 90)),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _field(
                    label: 'Duration (min)',
                    controller: _durationController,
                    hint: '20',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _field(
                    label: 'Equipment (comma separated)',
                    controller: _equipmentController,
                    hint: 'Bodyweight, Dumbbells',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(child: _sectionLabel('Exercises')),
                TextButton.icon(
                  onPressed: _addExercise,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add exercise'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < _drafts.length; i++) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFDDE3E8)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Exercise ${i + 1}',
                            style: AppTextStyles.labelLg.copyWith(
                              color: ProfileColors.dark,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                          ),
                          onPressed: () => _removeExercise(i),
                        ),
                      ],
                    ),
                    TextField(
                      controller: _drafts[i].name,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        hintText: 'e.g. Kettlebell Swings',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _drafts[i].sets,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Sets',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _drafts[i].reps,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Reps',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE85D26),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'SAVE WORKOUT',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              'Saved to your account in Firestore (users/{uid}/hiit_workouts) '
              'and available offline on this device.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySm.copyWith(color: ProfileColors.mid),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.labelSm.copyWith(
        letterSpacing: 0.8,
        color: ProfileColors.mid,
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFDDE3E8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFDDE3E8)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stepperRow({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
    int step = 1,
    int min = 1,
    int max = 12,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFDDE3E8)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.dark),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle_outline_rounded),
              onPressed: value > min ? () => onChanged(value - step) : null,
            ),
            SizedBox(
              width: 44,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                style: AppTextStyles.headlineSm.copyWith(
                  color: ProfileColors.dark,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: value < max ? () => onChanged(value + step) : null,
            ),
          ],
        ),
      ),
    );
  }
}
