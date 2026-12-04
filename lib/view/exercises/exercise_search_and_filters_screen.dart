import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/exercise.dart';
import 'package:resolve/view/exercises/widgets/exercise_card.dart';
import 'package:resolve/view/exercises/widgets/exercise_empty_state.dart';
import 'package:resolve/view/exercises/widgets/exercise_filter_chips.dart';
import 'package:resolve/view/exercises/widgets/exercise_search_bar.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/viewmodel/exercise_viewmodel.dart';

class ExerciseSearchAndFiltersScreen extends StatefulWidget {
  const ExerciseSearchAndFiltersScreen({super.key});

  @override
  State<ExerciseSearchAndFiltersScreen> createState() =>
      _ExerciseSearchAndFiltersScreenState();
}

class _ExerciseSearchAndFiltersScreenState
    extends State<ExerciseSearchAndFiltersScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<ExerciseViewModel>().searchQuery,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ExerciseViewModel>().load();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _syncSearchController(String query) {
    if (_searchController.text == query) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final latestQuery = context.read<ExerciseViewModel>().searchQuery;
      if (_searchController.text != latestQuery) {
        _searchController.value = TextEditingValue(
          text: latestQuery,
          selection: TextSelection.collapsed(offset: latestQuery.length),
        );
      }
    });
  }

  void _handleClearSearch() {
    _searchController.clear();
    context.read<ExerciseViewModel>().setSearch('');
  }

  void _handleClearFilters() {
    _searchController.clear();
    context.read<ExerciseViewModel>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExerciseViewModel>();
    _syncSearchController(vm.searchQuery);

    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Exercise Search & Filters',
          style: AppTextStyles.headlineSm.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
            color: Colors.white,
          ),
        ),
      ),
      body: _buildBody(context, vm),
    );
  }

  Widget _buildBody(BuildContext context, ExerciseViewModel vm) {
    if (vm.isLoading && vm.filteredExercises.isEmpty) {
      return const _LoadingView();
    }

    if (vm.errorMessage != null) {
      return _ErrorView(
        message: vm.errorMessage!,
        onRetry: () => context.read<ExerciseViewModel>().load(),
      );
    }

    final exercises = vm.filteredExercises;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: ExerciseSearchBar(
            controller: _searchController,
            onChanged: (value) =>
                context.read<ExerciseViewModel>().setSearch(value),
            onClear: _handleClearSearch,
          ),
        ),
        Expanded(
          child: exercises.isEmpty
              ? SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ControlsSection(
                        vm: vm,
                        resultCount: 0,
                        onClearFilters: _handleClearFilters,
                      ),
                      ExerciseEmptyState(
                        showAllEquipment: vm.showAllEquipment,
                        hiddenByEquipmentCount: vm.hiddenByEquipmentCount,
                        onClearFilters: _handleClearFilters,
                        onShowAllEquipment: () => context
                            .read<ExerciseViewModel>()
                            .setShowAllEquipment(true),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: exercises.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _ControlsSection(
                        vm: vm,
                        resultCount: exercises.length,
                        onClearFilters: _handleClearFilters,
                      );
                    }
                    final Exercise exercise = exercises[index - 1];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: ExerciseCard(exercise: exercise),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ControlsSection extends StatelessWidget {
  final ExerciseViewModel vm;
  final int resultCount;
  final VoidCallback onClearFilters;

  const _ControlsSection({
    required this.vm,
    required this.resultCount,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final vmActions = context.read<ExerciseViewModel>();
    final hiddenCount = vm.hiddenByEquipmentCount;
    final showHiddenNote = !vm.showAllEquipment && hiddenCount > 0;
    final countLabel =
        '$resultCount ${resultCount == 1 ? 'exercise' : 'exercises'}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExerciseFilterChips(
          selectedMuscles: vm.selectedMuscles,
          selectedEquipment: vm.selectedEquipment,
          selectedCategories: vm.selectedCategories,
          onToggleMuscle: vmActions.toggleMuscle,
          onToggleEquipment: vmActions.toggleEquipment,
          onToggleCategory: vmActions.toggleCategory,
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _EquipmentSwitchCard(
            showAllEquipment: vm.showAllEquipment,
            hiddenCount: hiddenCount,
            showHiddenNote: showHiddenNote,
            onChanged: vmActions.setShowAllEquipment,
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  countLabel,
                  style: AppTextStyles.labelMd.copyWith(
                    color: ProfileColors.mid,
                  ),
                ),
              ),
              if (vm.hasActiveFilters)
                TextButton(
                  onPressed: onClearFilters,
                  style: TextButton.styleFrom(
                    foregroundColor: ProfileColors.dark,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Clear filters',
                    style: AppTextStyles.labelMd.copyWith(
                      color: ProfileColors.dark,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EquipmentSwitchCard extends StatelessWidget {
  final bool showAllEquipment;
  final int hiddenCount;
  final bool showHiddenNote;
  final ValueChanged<bool> onChanged;

  const _EquipmentSwitchCard({
    required this.showAllEquipment,
    required this.hiddenCount,
    required this.showHiddenNote,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ProfileColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Show all exercises',
                  style: AppTextStyles.labelMd.copyWith(
                    color: ProfileColors.dark,
                  ),
                ),
              ),
              Switch(
                value: showAllEquipment,
                onChanged: onChanged,
                activeThumbColor: ProfileColors.dark,
                activeTrackColor: ProfileColors.accent,
                inactiveThumbColor: ProfileColors.mid,
                inactiveTrackColor: ProfileColors.background,
                trackOutlineColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return ProfileColors.accent;
                  }
                  return ProfileColors.border;
                }),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
          if (showHiddenNote) ...[
            const SizedBox(height: 4),
            Text(
              "$hiddenCount exercises hidden: they need equipment you don't have",
              style: AppTextStyles.bodySm.copyWith(color: ProfileColors.mid),
            ),
            const SizedBox(height: 2),
          ],
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(ProfileColors.accent),
          ),
          const SizedBox(height: 16),
          Text(
            'Loading exercises…',
            style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 56,
              color: ProfileColors.mid,
            ),
            const SizedBox(height: 16),
            Text(
              'Could not load exercises',
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineSm.copyWith(
                color: ProfileColors.dark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(
                'Try again',
                style: AppTextStyles.labelMd.copyWith(
                  color: ProfileColors.dark,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ProfileColors.accent,
                foregroundColor: ProfileColors.dark,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
