import 'package:flutter/material.dart';
import 'package:resolve/model/calisthenics_program.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/model/home_workout.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/model/workout_session.dart';
import 'package:resolve/view/authentication/forgot_password_screen.dart';
import 'package:resolve/view/calisthenics/calisthenics_detail_screen.dart';
import 'package:resolve/view/calisthenics/calisthenics_log_screen.dart';
import 'package:resolve/view/calisthenics/calisthenics_screen.dart';
import 'package:resolve/view/authentication/login_screen.dart';
import 'package:resolve/view/authentication/otp_verify_screen.dart';
import 'package:resolve/view/authentication/register_screen.dart';
import 'package:resolve/view/authentication/reset_password_screen.dart';
import 'package:resolve/view/dashboard/dashboard_screen.dart';
import 'package:resolve/model/rep_tracker.dart';
import 'package:resolve/view/trackers/rep_session_detail_screen.dart';
import 'package:resolve/view/trackers/rep_tracker_detail_screen.dart';
import 'package:resolve/view/trackers/rep_tracker_session_screen.dart';
import 'package:resolve/view/trackers/rep_trackers_hub_screen.dart';
import 'package:resolve/view/daily_workout/daily_workout_screen.dart';
import 'package:resolve/view/exercise/exercise_library_screen.dart';
import 'package:resolve/view/exercises/exercise_search_and_filters_screen.dart';
import 'package:resolve/view/exercises/exercise_selection.dart';
import 'package:resolve/view/gym/gym_selection_screen.dart';
import 'package:resolve/view/onboarding/physical_details_screen.dart';
import 'package:resolve/view/onboarding/training_preferences_screen.dart';
import 'package:resolve/view/profile/edit_profile_screen.dart';
import 'package:resolve/view/profile/profile_screen.dart';
import 'package:resolve/view/programs/program_details_screen.dart';
import 'package:resolve/view/programs/program_list_screen.dart';
import 'package:resolve/view/run/run_details_screen.dart';
import 'package:resolve/view/run/run_history_screen.dart';
import 'package:resolve/view/run/run_tracker_screen.dart';
import 'package:resolve/view/settings/settings_screen.dart';
import 'package:resolve/view/skills/skill_list_screen.dart';
import 'package:resolve/view/templates/workout_templates_screen.dart';
import 'package:resolve/view/workout/exercise_guide_screen.dart';
import 'package:resolve/view/workout/home_workout_detail_screen.dart';
import 'package:resolve/view/workout/home_workout_screen.dart';
import 'package:resolve/view/workout/interval_timer_screen.dart';
import 'package:resolve/model/hiit_workout.dart';
import 'package:resolve/view/workout/hiit_workout_detail_screen.dart';
import 'package:resolve/view/workout/hiit_workout_screen.dart';
import 'package:resolve/view/workout/workout_session_screen.dart';
import 'package:resolve/view/workout_history/workout_history_screen.dart';

class AppRoutes {
  // ---------- Route names ----------
  static const String login = '/login';
  static const String register = '/register';
  static const String otpVerify = '/otp-verify';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';
  static const String physicalDetails = '/physical-details';
  static const String trainingPreferences = '/training-preferences';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String settings = '/settings';
  static const String dashboard = '/dashboard';
  static const String homeWorkouts = '/home-workouts';
  static const String homeWorkoutDetail = '/home-workout-detail';
  static const String workoutSession = '/workout-session';
  static const String intervalTimer = '/interval-timer';
  static const String exerciseGuide = '/exercise-guide';
  static const String exerciseLibrary = '/exercise-library';
  static const String exerciseSearchAndFilters = '/exercise-search-and-filters';
  static const String exerciseSelection = '/exercise-selection';
  static const String workoutPrograms = '/workout-programs';
  static const String programDetails = '/program-details';
  static const String workoutTemplates = '/workout-templates';
  static const String dailyWorkout = '/daily-workout';
  static const String gymSelection = '/gym-selection';
  static const String workoutHistory = '/workout-history';
  static const String skillProgressions = '/skill-progressions';
  static const String runTracker = '/run-tracker';
  static const String runHistory = '/run-history';
  static const String runDetails = '/run-details';
  static const String hiitWorkouts = '/hiit-workouts';
  static const String hiitWorkoutDetail = '/hiit-workout-detail';
  static const String calisthenicsPrograms = '/calisthenics-programs';
  static const String calisthenicsDetail = '/calisthenics-detail';
  static const String calisthenicsLog = '/calisthenics-log';
  static const String repTrackers = '/rep-trackers';
  static const String repTrackerDetail = '/rep-tracker-detail';
  static const String repTrackerSession = '/rep-tracker-session';
  static const String repSessionDetail = '/rep-session-detail';
  static const String meals = '/meals';
  static const String notifications = '/notifications';

  // ---------- Route table ----------
  static final Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    otpVerify: (context) => const OtpVerifyScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),
    resetPassword: (context) => const ResetPasswordScreen(),
    physicalDetails: (context) => const PhysicalDetailsScreen(),
    trainingPreferences: (context) => const TrainingPreferencesScreen(),
    profile: (context) => const ProfileScreen(),
    editProfile: (context) => const EditProfileScreen(),
    settings: (context) => const SettingsScreen(),
    dashboard: (context) => const DashboardScreen(),
    homeWorkouts: (context) => const HomeWorkoutScreen(),
    exerciseSearchAndFilters: (context) =>
        const ExerciseSearchAndFiltersScreen(),
    exerciseSelection: (context) => const ExerciseSelectionScreen(),
    exerciseLibrary: (context) => const ExerciseLibraryScreen(),
    workoutPrograms: (context) => const ProgramListScreen(),
    workoutTemplates: (context) => const WorkoutTemplatesScreen(),
    dailyWorkout: (context) => const DailyWorkoutScreen(),
    gymSelection: (context) => const GymSelectionScreen(),
    intervalTimer: (context) => const IntervalTimerScreen(),
    workoutHistory: (context) => const WorkoutHistoryScreen(),
    skillProgressions: (context) => const SkillListScreen(),
    runTracker: (context) => const RunTrackerScreen(),
    runHistory: (context) => const RunHistoryScreen(),
    hiitWorkouts: (context) => const HiitWorkoutScreen(),
    calisthenicsPrograms: (context) => const CalisthenicsScreen(),
    repTrackers: (context) => const RepTrackersHubScreen(),
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case programDetails:
        final args = settings.arguments;
        if (args is WorkoutProgram) {
          return MaterialPageRoute(
            builder: (_) => ProgramDetailsScreen(program: args),
            settings: settings,
          );
        }
        return _badArgs('Program details needs a program.');
      case homeWorkoutDetail:
        final workout = settings.arguments;
        if (workout is HomeWorkout) {
          return MaterialPageRoute(
            builder: (_) => HomeWorkoutDetailScreen(workout: workout),
            settings: settings,
          );
        }
        return _badArgs('Home workout details needs a workout.');
      case exerciseGuide:
        final exerciseId = settings.arguments;
        if (exerciseId is String && exerciseId.isNotEmpty) {
          return MaterialPageRoute(
            builder: (_) => ExerciseGuideScreen(exerciseId: exerciseId),
            settings: settings,
          );
        }
        return _badArgs('Exercise guide needs an exercise id.');
      case workoutSession:
        final args = settings.arguments;
        if (args is WorkoutSession) {
          return MaterialPageRoute(
            builder: (_) => WorkoutSessionScreen(session: args),
            settings: settings,
          );
        }
        if (args is Map) {
          return MaterialPageRoute(
            builder: (_) => WorkoutSessionScreen(
              session: args['session'] as WorkoutSession?,
              initialSession: args['initialSession'] as WorkoutSession?,
              homeWorkout: args['homeWorkout'] as HomeWorkout?,
            ),
            settings: settings,
          );
        }
        return MaterialPageRoute(
          builder: (_) => const WorkoutSessionScreen(),
          settings: settings,
        );
      case hiitWorkoutDetail:
        final workout = settings.arguments;
        if (workout is HiitWorkout) {
          return MaterialPageRoute(
            builder: (_) => HiitWorkoutDetailScreen(workout: workout),
            settings: settings,
          );
        }
        return _badArgs('HIIT workout details needs a workout.');
      case calisthenicsDetail:
        final program = settings.arguments;
        if (program is CalisthenicsProgram) {
          return MaterialPageRoute(
            builder: (_) => CalisthenicsDetailScreen(program: program),
            settings: settings,
          );
        }
        return _badArgs('Calisthenics details needs a program.');
      case calisthenicsLog:
        final args = settings.arguments;
        if (args is CalisthenicsLogArgs) {
          return MaterialPageRoute(
            builder: (_) => CalisthenicsLogScreen(
              program: args.program,
              dayIndex: args.dayIndex,
              weekNumber: args.weekNumber,
            ),
            settings: settings,
          );
        }
        if (args is CalisthenicsProgram) {
          return MaterialPageRoute(
            builder: (_) => CalisthenicsLogScreen(program: args, dayIndex: 0),
            settings: settings,
          );
        }
        return _badArgs('Calisthenics log needs log arguments.');
      case repTrackerDetail:
        final type = settings.arguments;
        if (type is RepExerciseType) {
          return MaterialPageRoute(
            builder: (_) => RepTrackerDetailScreen(type: type),
            settings: settings,
          );
        }
        return _badArgs('Rep tracker details needs an exercise type.');
      case repTrackerSession:
        final type = settings.arguments;
        if (type is RepExerciseType) {
          return MaterialPageRoute(
            builder: (_) => RepTrackerSessionScreen(type: type),
            settings: settings,
          );
        }
        return _badArgs('Rep tracker session needs an exercise type.');
      case repSessionDetail:
        final session = settings.arguments;
        if (session is RepSession) {
          return MaterialPageRoute(
            builder: (_) => RepSessionDetailScreen(session: session),
            settings: settings,
          );
        }
        return _badArgs('Rep session details needs a saved session.');
      case runDetails:
        final args = settings.arguments;
        if (args is CompletedRun) {
          return MaterialPageRoute(
            builder: (_) => RunDetailsScreen(run: args),
            settings: settings,
          );
        }
        if (args is String && args.isNotEmpty) {
          return MaterialPageRoute(
            builder: (_) => RunDetailsScreen(runId: args),
            settings: settings,
          );
        }
        return _badArgs('Run details needs a run or run id.');
      case meals:
        return MaterialPageRoute(
          builder: (_) => _SimpleInfoScreen(
            title: 'Meals',
            message: 'Meal tracking is not set up yet. Your nutrition plan will appear here.',
          ),
          settings: settings,
        );
      case notifications:
        return MaterialPageRoute(
          builder: (_) => _SimpleInfoScreen(
            title: 'Notifications',
            message: 'You have no notifications right now.',
          ),
          settings: settings,
        );
      default:
        return null;
    }
  }

  static Route<dynamic> _badArgs(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Navigation error')),
        body: Center(child: Text(message)),
      ),
    );
  }
}

class _SimpleInfoScreen extends StatelessWidget {
  final String title;
  final String message;

  const _SimpleInfoScreen({required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }
}
