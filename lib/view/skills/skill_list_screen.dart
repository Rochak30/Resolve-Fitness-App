import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/model/skill_progression.dart';
import 'package:resolve/view/profile/profile_colors.dart';
import 'package:resolve/view/skills/skill_detail_screen.dart';
import 'package:resolve/view/skills/widgets/skill_card.dart';
import 'package:resolve/view/skills/widgets/skill_state_view.dart';
import 'package:resolve/viewmodel/skill_progression_viewmodel.dart';

class SkillListScreen extends StatefulWidget {
  const SkillListScreen({super.key});

  @override
  State<SkillListScreen> createState() => _SkillListScreenState();
}

class _SkillListScreenState extends State<SkillListScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _staggerController;
  bool _hasPlayedIntro = false;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<SkillProgressionViewModel>().load();
    });
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  void _ensureCardsAnimated(bool reduceMotion) {
    if (_hasPlayedIntro) return;
    _hasPlayedIntro = true;
    if (reduceMotion) {
      _staggerController.value = 1.0;
    } else {
      _staggerController.forward(from: 0);
    }
  }

  void _openSkillDetail(SkillProgression skill) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 300),
        reverseTransitionDuration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 240),
        pageBuilder: (_, _, _) => SkillDetailScreen(skillId: skill.id),
        transitionsBuilder: (_, animation, _, child) {
          if (reduceMotion) return child;
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Skills',
          style: AppTextStyles.headlineSm.copyWith(color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Consumer<SkillProgressionViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: ProfileColors.dark),
                    const SizedBox(height: 12),
                    Text(
                      'Loading skill progressions...',
                      style: AppTextStyles.bodyMd.copyWith(
                        color: ProfileColors.mid,
                      ),
                    ),
                  ],
                ),
              );
            }

            if (vm.notSignedIn) {
              return SkillStateView.notSignedIn(
                onLogin: () => Navigator.of(context).pushNamed(AppRoutes.login),
              );
            }

            if (vm.errorMessage != null) {
              return SkillStateView.error(
                message: vm.errorMessage!,
                onRetry: vm.load,
              );
            }

            if (vm.skills.isEmpty) {
              return SkillStateView.empty();
            }

            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _ensureCardsAnimated(reduceMotion);
            });

            return RefreshIndicator(
              color: ProfileColors.dark,
              onRefresh: vm.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  _SkillListHeader(
                    overallProgress: vm.overallProgress,
                    reduceMotion: reduceMotion,
                  ),
                  const SizedBox(height: 16),
                  for (int i = 0; i < vm.skills.length; i++) ...[
                    if (i > 0) const SizedBox(height: 12),
                    _buildAnimatedCard(
                      skill: vm.skills[i],
                      index: i,
                      total: vm.skills.length,
                      vm: vm,
                      reduceMotion: reduceMotion,
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAnimatedCard({
    required SkillProgression skill,
    required int index,
    required int total,
    required SkillProgressionViewModel vm,
    required bool reduceMotion,
  }) {
    final card = SkillCard(
      skill: skill,
      completedSteps: vm.completedCount(skill.id),
      currentStepOrder: vm.currentStepOrder(skill.id),
      isMastered: vm.isMastered(skill.id),
      onTap: () => _openSkillDetail(skill),
    );

    if (reduceMotion) return card;

    final start = (index * 0.12).clamp(0.0, 0.6);
    final end = (start + 0.4).clamp(0.0, 1.0);
    final animation = CurvedAnimation(
      parent: _staggerController,
      curve: Interval(start, end, curve: Curves.easeOutCubic),
    );

    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(animation),
        child: card,
      ),
    );
  }
}

class _SkillListHeader extends StatelessWidget {
  final double overallProgress;
  final bool reduceMotion;

  const _SkillListHeader({
    required this.overallProgress,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    final percent = (overallProgress * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ProfileColors.dark,
            ProfileColors.mid,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: ProfileColors.dark.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skill Progressions',
            style: AppTextStyles.headlineLg.copyWith(color: Colors.white),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 6),
          Text(
            'Master one step at a time.',
            style: AppTextStyles.bodyMd.copyWith(
              color: Colors.white.withValues(alpha: 0.84),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'OVERALL PROGRESS',
                  style: AppTextStyles.labelSm.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 10,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: AppTextStyles.labelMd.copyWith(
                  color: ProfileColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: overallProgress.clamp(0.0, 1.0)),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              final progress = reduceMotion ? overallProgress : value;
              return ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    ProfileColors.accent,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
