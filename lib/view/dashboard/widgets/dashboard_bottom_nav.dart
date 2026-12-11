import 'package:flutter/material.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';

void _showComingSoonSnackBar(BuildContext context, String feature) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text('$feature is coming in a later sprint')),
    );
}

// ---------- Bottom navigation bar ----------
// Shared across Home, Workout, and Profile pages with the center scan button.
class DashboardBottomNav extends StatelessWidget {
  final int selectedIndex;
  final VoidCallback? onHomeTap;
  final VoidCallback onWorkoutTap;
  final VoidCallback onMealTap;
  final VoidCallback onProfileTap;

  const DashboardBottomNav({
    super.key,
    this.selectedIndex = 0,
    this.onHomeTap,
    required this.onWorkoutTap,
    required this.onMealTap,
    required this.onProfileTap,
  });

  /// Standard bottom navigation bar wired with uniform tab routing.
  factory DashboardBottomNav.forTab(
    BuildContext context, {
    Key? key,
    required int selectedIndex,
    VoidCallback? onCurrentTabTap,
    VoidCallback? onWorkoutTap,
  }) {
    return DashboardBottomNav(
      key: key,
      selectedIndex: selectedIndex,
      onHomeTap: () {
        if (selectedIndex == 0) {
          onCurrentTabTap?.call();
          return;
        }
        Navigator.of(context).pushNamedAndRemoveUntil(
          AppRoutes.dashboard,
          (route) => false,
        );
      },
      onWorkoutTap: () {
        if (selectedIndex == 1) {
          onCurrentTabTap?.call();
          return;
        }
        if (onWorkoutTap != null) {
          onWorkoutTap();
          return;
        }
        Navigator.of(context).pushNamed(AppRoutes.exerciseSelection);
      },
      onMealTap: () => _showComingSoonSnackBar(context, 'Meals'),
      onProfileTap: () {
        if (selectedIndex == 3) {
          onCurrentTabTap?.call();
          return;
        }
        Navigator.of(context).pushNamed(AppRoutes.profile);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        children: [
          _NavItem(
            icon: selectedIndex == 0 ? Icons.home : Icons.home_outlined,
            label: 'Home',
            isSelected: selectedIndex == 0,
            onTap: onHomeTap,
          ),
          _NavItem(
            icon: Icons.fitness_center,
            label: 'Workout',
            isSelected: selectedIndex == 1,
            onTap: onWorkoutTap,
          ),
          const SizedBox(width: 60),
          _NavItem(
            icon: Icons.restaurant,
            label: 'Meal',
            isSelected: selectedIndex == 2,
            onTap: onMealTap,
          ),
          _NavItem(
            icon: selectedIndex == 3 ? Icons.person : Icons.person_outline,
            label: 'Profile',
            isSelected: selectedIndex == 3,
            onTap: onProfileTap,
          ),
        ],
      ),
    );
  }
}

// One icon + label in the bar.
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = isSelected ? AppColors.green : AppColors.grey;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Scan button ----------
// The docked scan button in the middle of the bar (for gym QR check-in).
class ScanButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ScanButton({super.key, required this.onPressed});

  factory ScanButton.forComingSoon(BuildContext context, {Key? key}) {
    return ScanButton(
      key: key,
      onPressed: () => _showComingSoonSnackBar(context, 'QR check-in'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: 'Scan QR code',
      child: const Icon(Icons.qr_code_scanner),
    );
  }
}
