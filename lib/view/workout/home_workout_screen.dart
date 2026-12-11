import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/home_workout.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_header_and_nav.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/workout/home_workout_detail_screen.dart';
import 'package:resolve/view/workout/widgets/home_workout_widgets.dart';
import 'package:resolve/viewmodel/home_workout_viewmodel.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';

class HomeWorkoutScreen extends StatefulWidget {
  const HomeWorkoutScreen({super.key});

  @override
  State<HomeWorkoutScreen> createState() => _HomeWorkoutScreenState();
}

class _HomeWorkoutScreenState extends State<HomeWorkoutScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HomeWorkoutViewModel>().load();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _resolveInitials(BuildContext context) {
    try {
      final name = context.watch<ProfileViewModel>().profile?.name.trim() ?? '';
      if (name.isEmpty) return 'AS';
      final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
      if (parts.length >= 2) {
        return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
      }
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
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

  void _openDetail(HomeWorkout workout, String initials) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HomeWorkoutDetailScreen(
          workout: workout,
          avatarInitials: initials,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeWorkoutViewModel>();
    final initials = _resolveInitials(context);

    return Scaffold(
      backgroundColor: ProfileColors.background,
      body: Column(
        children: [
          SelectionTopBar(
            showNotifications: false,
            avatarInitials: initials,
            onNotificationsTap: () => _showComingSoon('Notifications'),
            onAvatarTap: () => Navigator.of(context).pushNamed(AppRoutes.profile),
          ),
          Expanded(
            child: _buildBody(context, vm, initials),
          ),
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

  Widget _buildBody(
    BuildContext context,
    HomeWorkoutViewModel vm,
    String initials,
  ) {
    if (vm.isLoading && vm.allWorkouts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.green),
            const SizedBox(height: 14),
            Text(
              'Loading home workouts…',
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

    final shortList = vm.shortWorkouts;
    final longList = vm.longWorkouts;
    final mediumList = vm.mediumWorkouts;
    final hasAnyResults =
        shortList.isNotEmpty || longList.isNotEmpty || mediumList.isNotEmpty;

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectionContextBar(
            programSubtitle: 'KATHMANDU STRENGTH',
            programTitle: 'HOME WORKOUTS',
            onBack: _goHome,
            trailing: SelectionCircleButton(
              icon: vm.favoritesOnly
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              iconColor: vm.favoritesOnly ? AppColors.green : ProfileColors.dark,
              tooltip: vm.favoritesOnly
                  ? 'Showing favorite sessions'
                  : 'Show favorite sessions',
              onTap: vm.toggleFavoritesOnly,
            ),
          ),
          const SizedBox(height: 14),
          HomeWorkoutHeroCard(
            sessionCount: vm.totalSessionsCount,
            durationRange: vm.durationRangeLabel,
          ),
          const SizedBox(height: 14),
          HomeWorkoutDurationBar(
            selected: vm.durationFilter,
            onSelected: vm.setDurationFilter,
          ),
          const SizedBox(height: 12),
          HomeWorkoutFocusChips(
            selectedFocus: vm.selectedFocus,
            onToggleFocus: vm.toggleFocus,
          ),
          const SizedBox(height: 20),
          if (!hasAnyResults)
            HomeWorkoutEmptyState(
              favoritesOnly: vm.favoritesOnly,
              onClearFilters: vm.clearFilters,
            )
          else ...[
            if (shortList.isNotEmpty) ...[
              const HomeWorkoutSectionHeader(
                title: 'SHORT & SHARP',
                durationHint: '8–15 min',
                subtitle: 'Between meetings or when the power is out.',
              ),
              const SizedBox(height: 12),
              for (final workout in shortList) ...[
                HomeWorkoutCard(
                  workout: workout,
                  isFavorite: vm.isFavorite(workout.id),
                  isCompleted: vm.isCompleted(workout.id),
                  onTap: () => _openDetail(workout, initials),
                  onToggleFavorite: () => vm.toggleFavorite(workout.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
            if (mediumList.isNotEmpty) ...[
              if (shortList.isNotEmpty) const SizedBox(height: 12),
              const HomeWorkoutSectionHeader(
                title: 'MID-LENGTH FLOWS',
                durationHint: '16–29 min',
                subtitle: 'Focused bodyweight blocks for busy days.',
              ),
              const SizedBox(height: 12),
              for (final workout in mediumList) ...[
                HomeWorkoutCard(
                  workout: workout,
                  isFavorite: vm.isFavorite(workout.id),
                  isCompleted: vm.isCompleted(workout.id),
                  onTap: () => _openDetail(workout, initials),
                  onToggleFavorite: () => vm.toggleFavorite(workout.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
            if (longList.isNotEmpty) ...[
              if (shortList.isNotEmpty || mediumList.isNotEmpty)
                const SizedBox(height: 12),
              const HomeWorkoutSectionHeader(
                title: 'FULL HOME SESSIONS',
                durationHint: '30–45 min',
                subtitle: 'Complete bodyweight strength & stamina at home.',
              ),
              const SizedBox(height: 12),
              for (final workout in longList) ...[
                HomeWorkoutCard(
                  workout: workout,
                  isFavorite: vm.isFavorite(workout.id),
                  isCompleted: vm.isCompleted(workout.id),
                  onTap: () => _openDetail(workout, initials),
                  onToggleFavorite: () => vm.toggleFavorite(workout.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ],
        ],
      ),
    );
  }
}
