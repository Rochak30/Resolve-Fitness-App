import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/calisthenics_program.dart';
import 'package:resolve/model/user_profile.dart';
import 'package:resolve/view/calisthenics/calisthenics_detail_screen.dart';
import 'package:resolve/view/calisthenics/widgets/calisthenics_widgets.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/exercises/widgets/selection_header_and_nav.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/viewmodel/calisthenics_viewmodel.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';

/// Calisthenics program catalog with volume dashboard. Mirrors the
/// HomeWorkoutScreen layout (top bar, context bar, hero, chips, sections).
class CalisthenicsScreen extends StatefulWidget {
  const CalisthenicsScreen({super.key});

  @override
  State<CalisthenicsScreen> createState() => _CalisthenicsScreenState();
}

class _CalisthenicsScreenState extends State<CalisthenicsScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CalisthenicsViewModel>().load();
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

  void _openDetail(CalisthenicsProgram program, String initials) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CalisthenicsDetailScreen(
          program: program,
          avatarInitials: initials,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CalisthenicsViewModel>();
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
    CalisthenicsViewModel vm,
    String initials,
  ) {
    if (vm.isLoading && vm.allPrograms.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.green),
            const SizedBox(height: 14),
            Text(
              'Loading calisthenics programs…',
              style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
            ),
          ],
        ),
      );
    }

    if (vm.errorMessage != null && vm.allPrograms.isEmpty) {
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

    final beginners = vm.programsForLevel(FitnessLevel.beginner);
    final intermediates = vm.programsForLevel(FitnessLevel.intermediate);
    final advanced = vm.programsForLevel(FitnessLevel.advanced);
    final hasAnyResults =
        beginners.isNotEmpty || intermediates.isNotEmpty || advanced.isNotEmpty;

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SelectionContextBar(
            programSubtitle: 'KATHMANDU STRENGTH',
            programTitle: 'CALISTHENICS',
            onBack: _goHome,
            onMenuTap: vm.toggleStartedOnly,
            trailing: SelectionCircleButton(
              icon: vm.favoritesOnly
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              iconColor: vm.favoritesOnly ? AppColors.green : ProfileColors.dark,
              tooltip: vm.favoritesOnly
                  ? 'Showing favorite programs'
                  : 'Show favorite programs',
              onTap: vm.toggleFavoritesOnly,
            ),
          ),
          const SizedBox(height: 14),
          CalisthenicsHeroCard(
            programCount: vm.totalProgramsCount,
            startedCount: vm.startedCount,
          ),
          const SizedBox(height: 14),
          VolumeSummaryCard(
            summary: vm.weeklyVolume,
            lastFourWeeksReps: vm.lastFourWeeksReps,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _searchController,
            onChanged: vm.setSearchQuery,
            style: AppTextStyles.bodyMd.copyWith(color: ProfileColors.dark),
            decoration: InputDecoration(
              hintText: 'Search programs or exercises…',
              hintStyle: AppTextStyles.bodyMd.copyWith(color: ProfileColors.mid),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: ProfileColors.mid,
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFDDE3E8)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFDDE3E8)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: ProfileColors.accent),
              ),
            ),
          ),
          const SizedBox(height: 12),
          CalisthenicsFocusChips(
            selectedFocus: vm.selectedFocus,
            onToggleFocus: vm.toggleFocus,
          ),
          const SizedBox(height: 10),
          CalisthenicsLevelChips(
            selectedLevel: vm.selectedLevel,
            onSelected: vm.setLevel,
          ),
          const SizedBox(height: 20),
          if (vm.startedOnly)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Showing programs you have started. Tap the menu icon again to clear.',
                style: AppTextStyles.bodySm.copyWith(color: ProfileColors.mid),
              ),
            ),
          if (!hasAnyResults)
            CalisthenicsEmptyState(
              message: vm.favoritesOnly
                  ? 'Tap the heart on any program to save it for quick access.'
                  : 'Try adjusting the focus or level filter.',
              onClearFilters: () {
                _searchController.clear();
                vm.clearFilters();
              },
            )
          else ...[
            if (beginners.isNotEmpty) ...[
              const CalisthenicsSectionHeader(
                title: 'Beginner',
                hint: 'Start here',
                subtitle: 'Foundations with easy variations first.',
              ),
              const SizedBox(height: 12),
              for (final program in beginners) ...[
                CalisthenicsProgramCard(
                  program: program,
                  isFavorite: vm.isFavorite(program.id),
                  isStarted: vm.isStarted(program.id),
                  onTap: () => _openDetail(program, initials),
                  onToggleFavorite: () => vm.toggleFavorite(program.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
            if (intermediates.isNotEmpty) ...[
              if (beginners.isNotEmpty) const SizedBox(height: 12),
              const CalisthenicsSectionHeader(
                title: 'Intermediate',
                hint: 'Build strength',
                subtitle: 'Harder variations and first skill steps.',
              ),
              const SizedBox(height: 12),
              for (final program in intermediates) ...[
                CalisthenicsProgramCard(
                  program: program,
                  isFavorite: vm.isFavorite(program.id),
                  isStarted: vm.isStarted(program.id),
                  onTap: () => _openDetail(program, initials),
                  onToggleFavorite: () => vm.toggleFavorite(program.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
            if (advanced.isNotEmpty) ...[
              if (beginners.isNotEmpty || intermediates.isNotEmpty)
                const SizedBox(height: 12),
              const CalisthenicsSectionHeader(
                title: 'Advanced',
                hint: 'Skill work',
                subtitle: 'Explosive and skill-focused progressions.',
              ),
              const SizedBox(height: 12),
              for (final program in advanced) ...[
                CalisthenicsProgramCard(
                  program: program,
                  isFavorite: vm.isFavorite(program.id),
                  isStarted: vm.isStarted(program.id),
                  onTap: () => _openDetail(program, initials),
                  onToggleFavorite: () => vm.toggleFavorite(program.id),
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
