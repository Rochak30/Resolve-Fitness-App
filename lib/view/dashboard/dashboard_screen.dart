// Owner: Rochak (layout, workout, meals) and Nirajan (quick access, weekly progress)

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/model/dashboard_summary.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_bottom_nav.dart';
import 'package:resolve/view/dashboard/widgets/dashboard_header.dart';
import 'package:resolve/view/dashboard/widgets/gym_attendance_row.dart';
import 'package:resolve/view/dashboard/widgets/quick_stats_row.dart';
import 'package:resolve/view/dashboard/widgets/rep_tracker_entry_row.dart';
import 'package:resolve/view/dashboard/widgets/section_header.dart';
import 'package:resolve/view/dashboard/widgets/todays_meals_card.dart';
import 'package:resolve/view/dashboard/widgets/weekly_calories_chart.dart';
import 'package:resolve/view/dashboard/widgets/workout_plan_card.dart';
import 'package:resolve/view/one_rep_max/one_rep_max_screen.dart';
import 'package:resolve/viewmodel/dashboard_viewmodel.dart';
import 'package:resolve/viewmodel/rep_tracker_viewmodel.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ---------- Load the data ----------
  @override
  void initState() {
    super.initState();
    // Waits for the first frame, so the screen is ready to be updated.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardViewModel>().load();
      try {
        context.read<RepTrackerViewModel>().load();
      } on ProviderNotFoundException {
        return;
      }
    });
  }

  // ---------- Actions ----------
  void _startWorkout() {
    Navigator.pushNamed(context, AppRoutes.workoutSession);
  }

  @override
  Widget build(BuildContext context) {
    final DashboardViewModel viewModel = context.watch<DashboardViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(child: _buildBody(viewModel)),

      // ---------- Bottom navigation ----------
      floatingActionButton: ScanButton.forComingSoon(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: DashboardBottomNav.forTab(context, selectedIndex: 0),
    );
  }

  // ---------- Page content ----------
  Widget _buildBody(DashboardViewModel viewModel) {
    final DashboardSummary? summary = viewModel.summary;

    // Nothing to show yet: either still loading, or loading failed.
    if (summary == null) {
      if (viewModel.errorMessage == null) {
        return const Center(
          child: CircularProgressIndicator(color: AppColors.green),
        );
      }
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.errorMessage!),
            TextButton(
              onPressed: viewModel.load,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---------- Header ----------
          DashboardHeader(
            name: summary.userName,
            onNotificationsTap: () =>
                Navigator.pushNamed(context, AppRoutes.notifications),
          ),
          const SizedBox(height: 20),

          // ---------- Quick access (Nirajan) ----------
          const QuickStatsRow(),
          const SizedBox(height: 24),

          // ---------- Weekly progress (Nirajan) ----------
          GymAttendanceRow(isCheckedIn: summary.isCheckedIn),
          const SizedBox(height: 24),
          WeeklyCaloriesChart(
            caloriesPerDay: summary.caloriesPerDay,
            todayIndex: summary.todayIndex,
          ),
          const SizedBox(height: 24),

          // ---------- Today's workout ----------
          SectionHeader(
            title: 'Personalized workout plan',
            actionText: 'Home workouts',
            onActionTap: () =>
                Navigator.pushNamed(context, AppRoutes.homeWorkouts),
          ),
          const SizedBox(height: 15),
          WorkoutPlanCard(
            imagePath: summary.workout.imagePath,
            title: summary.workout.title,
            details: summary.workout.details,
            level: summary.workout.level,
            onStart: _startWorkout,
          ),
          const SizedBox(height: 24),

          // ---------- Workout programs ----------
          SectionHeader(
            title: 'Workout programs',
            actionText: 'View all',
            onActionTap: () =>
                Navigator.pushNamed(context, AppRoutes.workoutPrograms),
          ),
          const SizedBox(height: 8),
          const Text(
            'Pick a goal and follow a weekly plan.',
            style: TextStyle(fontSize: 13, color: AppColors.grey),
          ),
          const SizedBox(height: 24),

          // ---------- My workout templates ----------
          SectionHeader(
            title: 'My workout templates',
            actionText: 'Open',
            onActionTap: () =>
                Navigator.pushNamed(context, AppRoutes.workoutTemplates),
          ),
          const SizedBox(height: 8),
          const Text(
            'Build your own workout and repeat it any time.',
            style: TextStyle(fontSize: 13, color: AppColors.grey),
          ),
          const SizedBox(height: 24),

          // ---------- One-rep max ----------
          SectionHeader(
            title: 'One-rep max estimator',
            actionText: 'Open',
            onActionTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const OneRepMaxScreen()),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Find your max and the weights to train with.',
            style: TextStyle(fontSize: 13, color: AppColors.grey),
          ),
          const SizedBox(height: 24),

          // ---------- Run history ----------
          SectionHeader(
            title: 'Run history',
            actionText: 'Open',
            onActionTap: () =>
                Navigator.pushNamed(context, AppRoutes.runHistory),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your routes, totals and personal records.',
            style: TextStyle(fontSize: 13, color: AppColors.grey),
          ),
          const SizedBox(height: 24),

          // ---------- HIIT & Functional ----------
          SectionHeader(
            title: 'HIIT & functional',
            actionText: 'Open',
            onActionTap: () =>
                Navigator.pushNamed(context, AppRoutes.hiitWorkouts),
          ),
          const SizedBox(height: 8),
          const Text(
            'Intervals, functional training, calisthenics and CrossFit-style WODs.',
            style: TextStyle(fontSize: 13, color: AppColors.grey),
          ),
          const SizedBox(height: 24),

          // ---------- Calisthenics programs ----------
          SectionHeader(
            title: 'Calisthenics programs',
            actionText: 'Open',
            onActionTap: () =>
                Navigator.pushNamed(context, AppRoutes.calisthenicsPrograms),
          ),
          const SizedBox(height: 8),
          const Text(
            'Bodyweight programs with volume tracking and progressive overload.',
            style: TextStyle(fontSize: 13, color: AppColors.grey),
          ),
          const SizedBox(height: 24),

          // ---------- Pull-up & push-up trackers ----------
          SectionHeader(
            title: 'Pull-up & push-up trackers',
            actionText: 'Open',
            onActionTap: () =>
                Navigator.pushNamed(context, AppRoutes.repTrackers),
          ),
          const SizedBox(height: 12),
          RepTrackerEntryRow(
            onOpen: () => Navigator.pushNamed(context, AppRoutes.repTrackers),
          ),
          const SizedBox(height: 40),



          // ---------- Skill progressions ----------
          SectionHeader(
            title: 'Skill progressions',
            actionText: 'Open',
            onActionTap: () =>
                Navigator.pushNamed(context, AppRoutes.skillProgressions),
          ),
          const SizedBox(height: 8),
          const Text(
            'Work toward harder skills safely, one step at a time.',
            style: TextStyle(fontSize: 13, color: AppColors.grey),
          ),
          const SizedBox(height: 40),



          // ---------- Today's meals ----------
          SectionHeader(
            title: "Today's Meals",
            actionText: '+ Log meal',
            onActionTap: () => Navigator.pushNamed(context, AppRoutes.meals),
          ),
          const SizedBox(height: 12),
          TodaysMealsCard(
            caloriesEaten: summary.caloriesEaten,
            calorieGoal: summary.calorieGoal,
            proteinGrams: summary.proteinGrams,
            carbsGrams: summary.carbsGrams,
            meals: summary.meals,
            onLogMeal: () => Navigator.pushNamed(context, AppRoutes.meals),
          ),
        ],
      ),
    );
  }
}
