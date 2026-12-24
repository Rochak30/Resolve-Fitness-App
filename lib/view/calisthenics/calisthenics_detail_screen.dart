import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/calisthenics_program.dart';
import 'package:resolve/model/progressive_overload.dart';
import 'package:resolve/model/workout_session.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/view/calisthenics/calisthenics_log_screen.dart';
import 'package:resolve/view/calisthenics/widgets/calisthenics_widgets.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_header_and_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_plan_sections.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/viewmodel/calisthenics_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

/// Program preview: weekly split, week-by-week prescription, adaptive
/// progressive-overload targets from logged volume, and session launch.
class CalisthenicsDetailScreen extends StatefulWidget {
  final CalisthenicsProgram program;
  final String avatarInitials;

  const CalisthenicsDetailScreen({
    super.key,
    required this.program,
    this.avatarInitials = 'AS',
  });

  @override
  State<CalisthenicsDetailScreen> createState() => _CalisthenicsDetailScreenState();
}

class _CalisthenicsDetailScreenState extends State<CalisthenicsDetailScreen> {
  CalisthenicsViewModel? _localVm;
  int _selectedDayIndex = 0;
  int _weekNumber = 1;

  CalisthenicsViewModel? _providerVm;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    try {
      _providerVm = context.read<CalisthenicsViewModel>();
    } on ProviderNotFoundException {
      _providerVm = null;
      _localVm ??= CalisthenicsViewModel()..load();
    }
    // Default to the first training day.
    final firstTraining = widget.program.week.indexWhere((d) => !d.isRest);
    if (firstTraining >= 0 && _selectedDayIndex == 0) {
      _selectedDayIndex = firstTraining;
    }
  }

  CalisthenicsViewModel get _vm => _providerVm ?? _localVm!;

  CalisthenicsDay get _selectedDay {
    if (widget.program.week.isEmpty) {
      return const CalisthenicsDay(weekday: 1, title: 'Workout', isRest: true);
    }
    final index = _selectedDayIndex.clamp(0, widget.program.week.length - 1);
    return widget.program.week[index];
  }

  CalisthenicsPrescription _prescriptionFor(CalisthenicsExercise exercise) {
    return _vm.prescriptionFor(
      exercise,
      _weekNumber,
      repsPerWeek: widget.program.repsPerWeek,
    );
  }

  void _openLogScreen() {
    final dayIndex = _selectedDayIndex.clamp(
      0,
      widget.program.week.isEmpty ? 0 : widget.program.week.length - 1,
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CalisthenicsLogScreen(
          program: widget.program,
          dayIndex: dayIndex,
          weekNumber: _weekNumber,
          avatarInitials: widget.avatarInitials,
        ),
      ),
    );
  }

  void _startWorkout() {
    final day = _selectedDay;
    if (day.isRest || day.exercises.isEmpty) return;

    WorkoutViewModel? existingVm;
    try {
      existingVm = context.read<WorkoutViewModel>();
    } on ProviderNotFoundException {
      existingVm = null;
    }

    final session = WorkoutSession(
      title: '${widget.program.title} — ${day.title}',
      exercises: day.exercises.map((exercise) {
        final p = _prescriptionFor(exercise);
        return exercise.toWorkoutExercise(
          p.levelIndex,
          targetReps: p.isHold ? p.holdSeconds : p.minReps,
        );
      }).toList(),
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => existingVm != null
            ? ChangeNotifierProvider.value(
                value: existingVm,
                child: WorkoutSessionScreen(initialSession: session),
              )
            : ChangeNotifierProvider(
                create: (_) =>
                    WorkoutViewModel(repository: WorkoutRepositoryImpl()),
                child: WorkoutSessionScreen(initialSession: session),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = _providerVm != null
        ? context.watch<CalisthenicsViewModel>()
        : _localVm!;
    final program = widget.program;
    final day = _selectedDay;
    final isFavorite = vm.isFavorite(program.id);
    final isStarted = vm.isStarted(program.id);
    final suggestions = day.isRest ? const <OverloadSuggestion>[] : vm.suggestionsForDay(program, day);
    final weekSets = day.exercises.fold<int>(
      0,
      (sum, e) => sum + _prescriptionFor(e).sets,
    );
    final snapshotSummary =
        '${day.exercises.length} MOVES • $weekSets SETS • ~${program.durationMinutes} MIN';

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
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SelectionContextBar(
                    programSubtitle: 'CALISTHENICS PROGRAMS',
                    programTitle: program.focus.badgeLabel,
                    onBack: () => Navigator.of(context).pop(),
                    trailing: SelectionCircleButton(
                      icon: isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      iconColor: isFavorite ? AppColors.green : ProfileColors.dark,
                      tooltip: isFavorite
                          ? 'Remove from favorites'
                          : 'Save to favorites',
                      onTap: () => vm.toggleFavorite(program.id),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SelectionSummaryCard(
                    dateLabel:
                        '${program.weeks} WEEKS • ${program.daysPerWeek} DAYS/WK • ${program.equipmentLabel.toUpperCase()}',
                    title: program.title,
                    description: program.subtitle.isEmpty
                        ? program.description
                        : program.subtitle,
                    exerciseCount: program.moveCount,
                    totalSets: weekSets,
                    estimatedTime: '${program.durationMinutes}m',
                    levelCode: program.levelCode,
                  ),
                  const SizedBox(height: 14),
                  if (program.description.isNotEmpty) ...[
                    Text(
                      program.description,
                      style: AppTextStyles.bodyMd.copyWith(
                        fontSize: 13.5,
                        height: 1.45,
                        color: ProfileColors.mid,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (program.week.isNotEmpty)
                    WeeklyMicrocycleStrip(
                      days: program.week
                          .map(
                            (d) => MicrocycleDayItem(
                              dayCode: d.dayLabel,
                              focusLabel: d.isRest
                                  ? 'Rest'
                                  : d.title.split(' ').first,
                              isRest: d.isRest,
                            ),
                          )
                          .toList(),
                      selectedIndex: _selectedDayIndex.clamp(
                        0,
                        program.week.length - 1,
                      ),
                      progressLabel: isStarted ? 'STARTED' : 'NOT STARTED',
                      onSelectDay: (index) =>
                          setState(() => _selectedDayIndex = index),
                    ),
                  const SizedBox(height: 16),
                  _WeekSelector(
                    weekNumber: _weekNumber,
                    totalWeeks: program.weeks,
                    onChanged: (week) => setState(() => _weekNumber = week),
                  ),
                  const SizedBox(height: 16),
                  if (day.isRest) ...[
                    RecoveryTipCard(
                      title: '${day.dayLabel.toUpperCase()} — REST DAY',
                      body:
                          'Recovery is part of the program. Walk, stretch and come back for the next session.',
                    ),
                  ] else ...[
                    CalisthenicsSectionHeader(
                      title: day.title,
                      hint: 'Week $_weekNumber',
                      subtitle:
                          '${day.exercises.length} exercises • prescribed by week and your logged volume.',
                    ),
                    const SizedBox(height: 12),
                    for (int i = 0; i < day.exercises.length; i++) ...[
                      _PrescribedExerciseTile(
                        order: i + 1,
                        exercise: day.exercises[i],
                        prescription: _prescriptionFor(day.exercises[i]),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const SizedBox(height: 6),
                    const CalisthenicsSectionHeader(
                      title: 'Progressive overload',
                      hint: 'Next targets',
                      subtitle:
                          'Adjusted from your logged sets and effort (RPE).',
                    ),
                    const SizedBox(height: 12),
                    for (final suggestion in suggestions) ...[
                      OverloadSuggestionCard(suggestion: suggestion),
                      const SizedBox(height: 10),
                    ],
                  ],
                  const SizedBox(height: 8),
                  RecoveryTipCard(
                    title: 'HOW PROGRESSION WORKS',
                    body: program.progressionNote,
                  ),
                  const SizedBox(height: 12),
                  RecoveryTipCard(
                    title: 'RECOVERY TIP',
                    body: program.recoveryTip,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => vm.toggleStarted(program.id),
                    icon: Icon(
                      isStarted
                          ? Icons.check_circle_rounded
                          : Icons.play_circle_outline_rounded,
                      size: 18,
                    ),
                    label: Text(
                      isStarted ? 'PROGRAM STARTED' : 'START PROGRAM',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.green,
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: AppColors.teal),
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: day.isRest ? null : _openLogScreen,
                      icon: const Icon(
                        Icons.fact_check_rounded,
                        size: 20,
                        color: ProfileColors.dark,
                      ),
                      label: Text(
                        "LOG TODAY'S SESSION",
                        style: AppTextStyles.labelLg.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: ProfileColors.dark,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ProfileColors.accent,
                        foregroundColor: ProfileColors.dark,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!day.isRest)
                    RoutineSnapshotBar(
                      snapshotSummary: snapshotSummary,
                      onStartWorkout: _startWorkout,
                    ),
                ],
              ),
            ),
          ),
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
}

class _WeekSelector extends StatelessWidget {
  final int weekNumber;
  final int totalWeeks;
  final ValueChanged<int> onChanged;

  const _WeekSelector({
    required this.weekNumber,
    required this.totalWeeks,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDDE3E8)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous week',
            onPressed: weekNumber <= 1
                ? null
                : () => onChanged(weekNumber - 1),
            icon: const Icon(Icons.remove, size: 18),
            color: AppColors.green,
          ),
          Expanded(
            child: Text(
              'WEEK $weekNumber OF $totalWeeks',
              textAlign: TextAlign.center,
              style: AppTextStyles.labelMd.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
                color: ProfileColors.dark,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Next week',
            onPressed: weekNumber >= totalWeeks
                ? null
                : () => onChanged(weekNumber + 1),
            icon: const Icon(Icons.add, size: 18),
            color: AppColors.green,
          ),
        ],
      ),
    );
  }
}

class _PrescribedExerciseTile extends StatelessWidget {
  final int order;
  final CalisthenicsExercise exercise;
  final CalisthenicsPrescription prescription;

  const _PrescribedExerciseTile({
    required this.order,
    required this.exercise,
    required this.prescription,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE3E8)),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withAlpha(12),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF131A1E), Color(0xFF28363E)],
              ),
            ),
            child: Center(
              child: Text(
                '$order',
                style: AppTextStyles.headlineSm.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFB9CDD4),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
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
                const SizedBox(height: 4),
                Text(
                  '${prescription.levelName} • ${prescription.targetLabel} • ${exercise.restSeconds}s rest',
                  style: AppTextStyles.bodySm.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: ProfileColors.mid,
                  ),
                ),
                if (exercise.cue.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    exercise.cue,
                    style: AppTextStyles.bodySm.copyWith(
                      fontSize: 12,
                      height: 1.4,
                      color: ProfileColors.mid,
                    ),
                  ),
                ],
                if (exercise.levels.length > 1) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Ladder: ${exercise.levels.map((l) => l.name).join(' → ')}',
                    style: AppTextStyles.bodySm.copyWith(
                      fontSize: 11.5,
                      color: const Color(0xFF2E8B7D),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
