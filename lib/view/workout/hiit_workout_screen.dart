import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/hiit_workout.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_header_and_nav.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout/hiit_workout_builder_screen.dart';
import 'package:resolve/view/workout/widgets/hiit_workout_widgets.dart';
import 'package:resolve/viewmodel/hiit_workout_viewmodel.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';

/// HIIT & Functional hub: interval training, functional strength,
/// calisthenics and CrossFit-style WODs. Reached from the Workout page
/// (exercise selection) and from the dashboard.
class HiitWorkoutScreen extends StatefulWidget {
  const HiitWorkoutScreen({super.key});

  @override
  State<HiitWorkoutScreen> createState() => _HiitWorkoutScreenState();
}

class _HiitWorkoutScreenState extends State<HiitWorkoutScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HiitWorkoutViewModel>().load();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _resolveInitials(BuildContext context) {
    try {
      final name = context.watch<ProfileViewModel>().profile?.name.trim() ?? '';
      if (name.isEmpty) return 'AS';
      final parts = name
          .split(RegExp(r'\s+'))
          .where((p) => p.isNotEmpty)
          .toList();
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    } on ProviderNotFoundException {
      return 'AS';
    }
  }

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$feature is coming in a later sprint')),
      );
  }

  void _goHome() {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
    }
  }

  void _openDetail(HiitWorkout workout) {
    Navigator.of(context)
        .pushNamed(AppRoutes.hiitWorkoutDetail, arguments: workout);
  }

  Future<void> _confirmDelete(HiitWorkout workout) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete "${workout.title}"?'),
        content: const Text(
          'This removes your custom workout from your account. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<HiitWorkoutViewModel>().deleteCustomWorkout(
        workout.id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HiitWorkoutViewModel>();
    final initials = _resolveInitials(context);

    return Scaffold(
      backgroundColor: ProfileColors.background,
      body: Column(
        children: [
          SelectionTopBar(
            showNotifications: false,
            avatarInitials: initials,
            onNotificationsTap: () => _showComingSoon('Notifications'),
            onAvatarTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
          Expanded(child: _buildBody(context, vm)),
        ],
      ),
      floatingActionButton: ScanButton.forComingSoon(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: DashboardBottomNav.forTab(
        context,
        selectedIndex: 1,
        onCurrentTabTap: () {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
            );
          }
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, HiitWorkoutViewModel vm) {
    if (vm.isLoading && vm.allWorkouts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.green),
            const SizedBox(height: 14),
            Text(
              'Loading HIIT workouts…',
              style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
            ),
          ],
        ),
      );
    }

    if (vm.errorMessage != null && vm.allWorkouts.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: ProfileColors.mid,
              ),
              const SizedBox(height: 12),
              Text(
                vm.errorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.dark),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: vm.load,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ProfileColors.accent,
                  foregroundColor: ProfileColors.dark,
                  elevation: 0,
                ),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    final categories = vm.selectedCategory != null
        ? [vm.selectedCategory!]
        : HiitCategory.values;
    final hasAnyResults = categories.any((c) => vm.workoutsFor(c).isNotEmpty);

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectionContextBar(
            programSubtitle: 'WORKOUT • INTERVAL TRAINING',
            programTitle: 'HIIT & FUNCTIONAL',
            onBack: _goHome,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SelectionCircleButton(
                  icon: vm.mineOnly
                      ? Icons.person_rounded
                      : Icons.person_outline_rounded,
                  iconColor: vm.mineOnly
                      ? const Color(0xFF7B2AC9)
                      : ProfileColors.dark,
                  tooltip: vm.mineOnly
                      ? 'Showing my workouts'
                      : 'Show only my workouts',
                  onTap: vm.toggleMineOnly,
                ),
                const SizedBox(width: 8),
                SelectionCircleButton(
                  icon: vm.favoritesOnly
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  iconColor: vm.favoritesOnly
                      ? AppColors.green
                      : ProfileColors.dark,
                  tooltip: vm.favoritesOnly
                      ? 'Showing favorite sessions'
                      : 'Show favorite sessions',
                  onTap: vm.toggleFavoritesOnly,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          HiitWorkoutHeroCard(
            sessionCount: vm.totalSessionsCount,
            durationRange: vm.durationRangeLabel,
            completedCount: vm.completedCount,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: vm.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'Search moves, e.g. burpees, kettlebell…',
              prefixIcon: const Icon(Icons.search_rounded),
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
              isDense: true,
            ),
          ),
          const SizedBox(height: 14),
          HiitDurationBar(
            selected: vm.durationFilter,
            onSelected: vm.setDurationFilter,
          ),
          const SizedBox(height: 12),
          HiitCategoryChips(
            selectedCategory: vm.selectedCategory,
            onToggleCategory: vm.toggleCategory,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const HiitWorkoutBuilderScreen(),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('+ CREATE MY WOD'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFE85D26),
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFFE85D26)),
              minimumSize: const Size(double.infinity, 46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (!hasAnyResults)
            HiitEmptyState(
              favoritesOnly: vm.favoritesOnly || vm.mineOnly,
              onClearFilters: () {
                vm.clearFilters();
                _searchController.clear();
              },
            )
          else
            for (final category in categories)
              if (vm.workoutsFor(category).isNotEmpty) ...[
                HiitSectionHeader(
                  title: _sectionTitle(category),
                  durationHint: _sectionHint(category),
                  subtitle: _sectionSubtitle(category),
                  accentColor: hiitCategoryColor(category),
                ),
                const SizedBox(height: 12),
                for (final workout in vm.workoutsFor(category)) ...[
                  HiitWorkoutCard(
                    workout: workout,
                    isFavorite: vm.isFavorite(workout.id),
                    isCompleted: vm.isCompleted(workout.id),
                    onTap: () => _openDetail(workout),
                    onToggleFavorite: () => vm.toggleFavorite(workout.id),
                    onDeleteCustom: workout.isCustom
                        ? () => _confirmDelete(workout)
                        : null,
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 12),
              ],
        ],
      ),
    );
  }

  String _sectionTitle(HiitCategory category) {
    switch (category) {
      case HiitCategory.hiit:
        return 'HIIT INTERVALS';
      case HiitCategory.functional:
        return 'FUNCTIONAL TRAINING';
      case HiitCategory.calisthenics:
        return 'CALISTHENICS';
      case HiitCategory.crossfit:
        return 'CROSSFIT-STYLE WODS';
    }
  }

  String _sectionHint(HiitCategory category) {
    switch (category) {
      case HiitCategory.hiit:
        return '12–20 min';
      case HiitCategory.functional:
        return '20–30 min';
      case HiitCategory.calisthenics:
        return '25–30 min';
      case HiitCategory.crossfit:
        return '18–35 min';
    }
  }

  String _sectionSubtitle(HiitCategory category) {
    switch (category) {
      case HiitCategory.hiit:
        return 'Short, intense work/rest bursts for fat burn and conditioning.';
      case HiitCategory.functional:
        return 'Real-world movement patterns that build athletic strength.';
      case HiitCategory.calisthenics:
        return 'Bodyweight skill and strength — no gym required.';
      case HiitCategory.crossfit:
        return 'AMRAP, ladder and metcon WODs. Scale the load, keep moving.';
    }
  }
}
