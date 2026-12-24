import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/calisthenics_program.dart';
import 'package:resolve/view/calisthenics/widgets/calisthenics_widgets.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_header_and_nav.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/viewmodel/calisthenics_viewmodel.dart';

class _SetDraft {
  int reps;
  int holdSeconds;
  double addedKg;
  int rpe;

  _SetDraft({
    required this.reps,
    required this.holdSeconds,
    required this.addedKg,
    required this.rpe,
  });
}

class _ExerciseDraft {
  final CalisthenicsExercise exercise;
  int levelIndex;
  final List<_SetDraft> sets;

  _ExerciseDraft({
    required this.exercise,
    required this.levelIndex,
    required this.sets,
  });
}

/// Logs the sets actually performed for one program day. Saved sessions
/// feed volume tracking (reps/sets by muscle, weekly totals) and the
/// progressive-overload engine, which then shows the next targets.
class CalisthenicsLogScreen extends StatefulWidget {
  final CalisthenicsProgram program;
  final int dayIndex;
  final int weekNumber;
  final String avatarInitials;

  const CalisthenicsLogScreen({
    super.key,
    required this.program,
    required this.dayIndex,
    this.weekNumber = 1,
    this.avatarInitials = 'AS',
  });

  @override
  State<CalisthenicsLogScreen> createState() => _CalisthenicsLogScreenState();
}

class _CalisthenicsLogScreenState extends State<CalisthenicsLogScreen> {
  CalisthenicsViewModel? _providerVm;
  CalisthenicsViewModel? _localVm;
  List<_ExerciseDraft> _drafts = [];
  bool _initialized = false;
  bool _saving = false;
  final TextEditingController _bodyweightController = TextEditingController();
  final DateTime _startedAt = DateTime.now();

  CalisthenicsViewModel get _vm => _providerVm ?? _localVm!;

  CalisthenicsDay get _day {
    if (widget.program.week.isEmpty) {
      return const CalisthenicsDay(weekday: 1, title: 'Workout', isRest: true);
    }
    final index = widget.dayIndex.clamp(0, widget.program.week.length - 1);
    return widget.program.week[index];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    try {
      _providerVm = context.read<CalisthenicsViewModel>();
    } on ProviderNotFoundException {
      _providerVm = null;
      _localVm = CalisthenicsViewModel();
    }
    _seedDrafts();
    _initialized = true;
  }

  void _seedDrafts() {
    final vm = _vm;
    _drafts = _day.exercises.map((exercise) {
      final suggestion = vm.suggestionForExercise(exercise);
      final prescription = vm.prescriptionFor(
        exercise,
        widget.weekNumber,
        repsPerWeek: widget.program.repsPerWeek,
      );
      // Prefer the history-based target when the user has logged before.
      final useSuggestion = suggestion.action.name != 'start';
      final levelIndex = useSuggestion
          ? suggestion.targetLevelIndex
          : prescription.levelIndex;
      final level = exercise.levelAt(levelIndex);
      final setCount = useSuggestion
          ? suggestion.targetSets
          : prescription.sets;
      final reps = useSuggestion
          ? suggestion.targetMinReps
          : prescription.minReps;
      final hold = useSuggestion
          ? suggestion.targetHoldSeconds
          : prescription.holdSeconds;
      return _ExerciseDraft(
        exercise: exercise,
        levelIndex: levelIndex,
        sets: List.generate(
          setCount < 1 ? 1 : setCount,
          (_) => _SetDraft(
            reps: level.isHold ? 0 : (reps < 1 ? level.minReps : reps),
            holdSeconds: level.isHold
                ? (hold < 1 ? level.holdSeconds : hold)
                : 0,
            addedKg: 0,
            rpe: 8,
          ),
        ),
      );
    }).toList();
  }

  @override
  void dispose() {
    _bodyweightController.dispose();
    super.dispose();
  }

  int get _previewReps {
    var total = 0;
    for (final draft in _drafts) {
      for (final set in draft.sets) {
        total += set.reps;
      }
    }
    return total;
  }

  Future<void> _save() async {
    if (_saving) return;
    final sets = <CalisthenicsSetLog>[];
    for (final draft in _drafts) {
      final level = draft.exercise.levelAt(draft.levelIndex);
      for (final set in draft.sets) {
        if (set.reps <= 0 && set.holdSeconds <= 0) continue;
        sets.add(
          CalisthenicsSetLog(
            exerciseId: draft.exercise.id,
            exerciseName: draft.exercise.name,
            muscle: draft.exercise.muscle,
            levelIndex: draft.levelIndex,
            levelName: level.name,
            reps: set.reps,
            holdSeconds: set.holdSeconds,
            addedKg: set.addedKg,
            rpe: set.rpe,
          ),
        );
      }
    }

    if (sets.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Log at least one set with reps or hold seconds.'),
          ),
        );
      return;
    }

    setState(() => _saving = true);
    try {
      final log = CalisthenicsSessionLog(
        programId: widget.program.id,
        programTitle: widget.program.title,
        dayTitle: _day.title,
        weekNumber: widget.weekNumber,
        completedAt: DateTime.now(),
        durationSeconds: DateTime.now().difference(_startedAt).inSeconds,
        bodyweightKg:
            double.tryParse(_bodyweightController.text.trim()) ?? 0,
        sets: sets,
      );
      await _vm.logSession(log);
      if (!mounted) return;
      final suggestions = _vm.suggestionsForDay(widget.program, _day);
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Session saved'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Volume logged: ${sets.fold<int>(0, (s, x) => s + x.reps)} reps in ${sets.length} sets.',
                ),
                const SizedBox(height: 12),
                const Text(
                  'YOUR NEXT TARGETS',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                for (final suggestion in suggestions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '${suggestion.exerciseName}: ${suggestion.action.label} — ${suggestion.targetLabel} (${suggestion.targetLevelName})',
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Done'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not save session: $e')),
        );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final day = _day;
    return Scaffold(
      backgroundColor: ProfileColors.background,
      body: Column(
        children: [
          SelectionTopBar(
            showNotifications: false,
            avatarInitials: widget.avatarInitials,
            onNotificationsTap: () {},
            onAvatarTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SelectionContextBar(
                    programSubtitle: 'LOG SESSION',
                    programTitle: day.title,
                    onBack: () => Navigator.of(context).pop(),
                    trailing: SelectionCircleButton(
                      icon: Icons.fact_check_rounded,
                      tooltip: 'Logging',
                      onTap: () {},
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    '${widget.program.title} • Week ${widget.weekNumber}',
                    style: AppTextStyles.bodyMd.copyWith(
                      color: ProfileColors.mid,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _bodyweightController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Bodyweight kg (optional)',
                      hintText: 'e.g. 70 — used for load volume',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFFDDE3E8),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: Color(0xFFDDE3E8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (day.isRest || _drafts.isEmpty)
                    const CalisthenicsEmptyState(
                      message: 'This is a rest day — nothing to log.',
                      onClearFilters: _noop,
                    )
                  else
                    for (int i = 0; i < _drafts.length; i++) ...[
                      _buildExerciseCard(_drafts[i]),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            ),
          ),
          _buildSaveBar(),
        ],
      ),
      floatingActionButton: ScanButton.forComingSoon(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: DashboardBottomNav.forTab(
        context,
        selectedIndex: 1,
        onCurrentTabTap: () => Navigator.of(context).pop(),
      ),
    );
  }

  static void _noop() {}

  Widget _buildSaveBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFDDE3E8))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$_previewReps reps logged',
              style: AppTextStyles.labelMd.copyWith(
                fontWeight: FontWeight.w800,
                color: ProfileColors.dark,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: ProfileColors.accent,
              foregroundColor: ProfileColors.dark,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(_saving ? 'SAVING…' : 'SAVE SESSION'),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseCard(_ExerciseDraft draft) {
    final exercise = draft.exercise;
    final level = exercise.levelAt(draft.levelIndex);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE3E8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelLg.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ProfileColors.dark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${exercise.muscle} • ${exercise.restSeconds}s rest${exercise.cue.isEmpty ? '' : ' • ${exercise.cue}'}',
            style: AppTextStyles.bodySm.copyWith(
              fontSize: 12,
              color: ProfileColors.mid,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'LEVEL',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
              color: ProfileColors.mid,
            ),
          ),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < exercise.levels.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  _LevelChip(
                    label: exercise.levels[i].name,
                    isSelected: draft.levelIndex == i,
                    onTap: () => setState(() {
                      draft.levelIndex = i;
                      final newLevel = exercise.levelAt(i);
                      for (final set in draft.sets) {
                        if (newLevel.isHold) {
                          set.holdSeconds = newLevel.holdSeconds;
                          set.reps = 0;
                        } else {
                          set.reps = newLevel.minReps;
                          set.holdSeconds = 0;
                        }
                      }
                    }),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          for (int s = 0; s < draft.sets.length; s++) ...[
            _buildSetRow(draft, s, level.isHold),
            const SizedBox(height: 10),
          ],
          TextButton.icon(
            onPressed: () => setState(() {
              final last = draft.sets.isEmpty
                  ? _SetDraft(
                      reps: level.isHold ? 0 : level.minReps,
                      holdSeconds: level.isHold ? level.holdSeconds : 0,
                      addedKg: 0,
                      rpe: 8,
                    )
                  : draft.sets.last;
              draft.sets.add(
                _SetDraft(
                  reps: last.reps,
                  holdSeconds: last.holdSeconds,
                  addedKg: last.addedKg,
                  rpe: last.rpe,
                ),
              );
            }),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add set'),
          ),
        ],
      ),
    );
  }

  Widget _buildSetRow(_ExerciseDraft draft, int index, bool isHold) {
    final set = draft.sets[index];
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE7ECF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'SET ${index + 1}',
                style: AppTextStyles.labelSm.copyWith(
                  fontWeight: FontWeight.w800,
                  color: ProfileColors.dark,
                ),
              ),
              const Spacer(),
              if (draft.sets.length > 1)
                IconButton(
                  tooltip: 'Remove set',
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() => draft.sets.removeAt(index)),
                ),
            ],
          ),
          _MiniStepper(
            label: isHold ? 'Hold (s)' : 'Reps',
            value: isHold ? '${set.holdSeconds}' : '${set.reps}',
            step: isHold ? 5 : 1,
            onMinus: () => setState(() {
              if (isHold) {
                set.holdSeconds = (set.holdSeconds - 5).clamp(0, 600);
              } else {
                set.reps = (set.reps - 1).clamp(0, 200);
              }
            }),
            onPlus: () => setState(() {
              if (isHold) {
                set.holdSeconds = (set.holdSeconds + 5).clamp(0, 600);
              } else {
                set.reps = (set.reps + 1).clamp(0, 200);
              }
            }),
          ),
          const SizedBox(height: 8),
          _MiniStepper(
            label: 'Added kg',
            value: set.addedKg == 0
                ? 'BW'
                : '${set.addedKg.toStringAsFixed(1)} kg',
            step: 1,
            onMinus: () => setState(
              () => set.addedKg = (set.addedKg - 2.5).clamp(0, 100).toDouble(),
            ),
            onPlus: () => setState(
              () => set.addedKg = (set.addedKg + 2.5).clamp(0, 100).toDouble(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Text(
                'RPE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: ProfileColors.mid,
                ),
              ),
              const SizedBox(width: 8),
              for (final rpe in const [7, 8, 9, 10]) ...[
                if (rpe != 7) const SizedBox(width: 6),
                _RpeChip(
                  value: rpe,
                  isSelected: set.rpe == rpe,
                  onTap: () => setState(() => set.rpe = rpe),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LevelChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? const Color(0xFF83C9C0) : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF72B9B0) : const Color(0xFFDDE3E8),
            ),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelMd.copyWith(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              color: ProfileColors.dark,
            ),
          ),
        ),
      ),
    );
  }
}

class _RpeChip extends StatelessWidget {
  final int value;
  final bool isSelected;
  final VoidCallback onTap;

  const _RpeChip({
    required this.value,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? ProfileColors.accent : Colors.white,
      shape: const CircleBorder(side: BorderSide(color: Color(0xFFDDE3E8))),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 34,
          height: 34,
          child: Center(
            child: Text(
              '$value',
              style: AppTextStyles.labelMd.copyWith(
                fontWeight: FontWeight.w800,
                color: ProfileColors.dark,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniStepper extends StatelessWidget {
  final String label;
  final String value;
  final int step;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const _MiniStepper({
    required this.label,
    required this.value,
    required this.step,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 74,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.grey,
            ),
          ),
        ),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: onMinus,
                  tooltip: 'Less $label',
                  icon: const Icon(Icons.remove, size: 16),
                  color: AppColors.green,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                ),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onPlus,
                  tooltip: 'More $label',
                  icon: const Icon(Icons.add, size: 16),
                  color: AppColors.green,
                  constraints: const BoxConstraints(
                    minWidth: 36,
                    minHeight: 36,
                  ),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
