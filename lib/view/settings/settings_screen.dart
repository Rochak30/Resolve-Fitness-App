// Owner: Aayusha
// Settings screen – lists shortcuts to edit Training Preferences (US-1.6)
// and Profile so users can change them after onboarding.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../core/app_text_styles.dart';
import '../../viewmodel/auth_viewmodel.dart';
import '../one_rep_max/one_rep_max_screen.dart';
import '../onboarding/training_preferences_screen.dart';
import '../profile/profile_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.background,
      appBar: AppBar(
        backgroundColor: ProfileColors.dark,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.5),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        children: [
          const _SectionLabel(label: 'Training'),
          _SettingsTile(
            icon: Icons.tune,
            title: 'Training Preferences',
            subtitle: 'Types, fitness level and goal',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const TrainingPreferencesScreen(isEditing: true),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.fitness_center,
            title: 'Workout Programs',
            subtitle: 'Browse and follow training plans',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.workoutPrograms),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.playlist_add_check,
            title: 'My Workout Templates',
            subtitle: 'Build your own workouts and repeat them',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.workoutTemplates),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.calculate_outlined,
            title: 'One-Rep Max',
            subtitle: 'Estimate your max and working weights',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OneRepMaxScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.stairs_outlined,
            title: 'Skill Progressions',
            subtitle: 'Follow calisthenics and running skills step by step',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.skillProgressions),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.history,
            title: 'Workout History',
            subtitle: 'Review your past sessions and repeat them',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.workoutHistory),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.sports_gymnastics,
            title: 'Rep Trackers',
            subtitle: 'Pull-up and push-up daily goals',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.repTrackers),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.place_outlined,
            title: 'Training Place',
            subtitle: 'Choose gym, home, or outdoor',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.gymSelection),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.directions_run,
            title: 'Start a Run',
            subtitle: 'Record your run with GPS',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.runTracker),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.route,
            title: 'Run History',
            subtitle: 'Review past runs, routes and splits',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.runHistory),
          ),
          const SizedBox(height: 24),
          const _SectionLabel(label: 'Profile'),
          _SettingsTile(
            icon: Icons.person_outline,
            title: 'Edit Profile',
            subtitle: 'Name, age, height and body metrics',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.editProfile),
          ),
          const SizedBox(height: 12),
          _SettingsTile(
            icon: Icons.lock_reset,
            title: 'Reset Password',
            subtitle: 'Send a password reset email',
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.forgotPassword),
          ),
          const SizedBox(height: 24),
          const _SectionLabel(label: 'Account'),
          _SettingsTile(
            icon: Icons.logout,
            title: 'Log out',
            subtitle: 'Sign out of this account',
            titleColor: Colors.red,
            onTap: () => _confirmLogout(context),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !context.mounted) return;
    final ok = await context.read<AuthViewModel>().logout();
    if (!context.mounted) return;
    if (ok) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
    } else {
      final msg = context.read<AuthViewModel>().errorMessage ?? 'Could not log out.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.labelSm.copyWith(
          color: ProfileColors.mid,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? titleColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: ProfileColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: titleColor ?? ProfileColors.accent),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.labelMd
                        .copyWith(color: titleColor ?? ProfileColors.dark),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySm
                        .copyWith(color: ProfileColors.mid),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 20, color: ProfileColors.border),
          ],
        ),
      ),
    );
  }
}
