import 'package:flutter/material.dart';
import 'package:resolve/view/authentication/forgot_password_screen.dart';
import 'package:resolve/view/authentication/login_screen.dart';
import 'package:resolve/view/authentication/otp_verify_screen.dart';
import 'package:resolve/view/authentication/register_screen.dart';
import 'package:resolve/view/authentication/reset_password_screen.dart';
import 'package:resolve/view/dashboard/dashboard_screen.dart';
import 'package:resolve/view/onboarding/physical_details_screen.dart';
import 'package:resolve/view/onboarding/training_preferences_screen.dart';
import 'package:resolve/view/profile/edit_profile_screen.dart';
import 'package:resolve/view/profile/profile_screen.dart';
import 'package:resolve/view/settings/settings_screen.dart';
<<<<<<< HEAD
import 'package:resolve/view/workout/workout_session_screen.dart';
=======
import 'package:resolve/view/exercises/exercise_search_and_filters_screen.dart';
import 'package:resolve/view/exercises/exercise_selection.dart';
>>>>>>> 3990f765599116baa95fd03c98b1d599372bfc98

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
<<<<<<< HEAD
  static const String workoutSession = '/workout-session';
=======
  static const String exerciseSearchAndFilters = '/exercise-search-and-filters';
  static const String exerciseSelection = '/exercise-selection';
>>>>>>> 3990f765599116baa95fd03c98b1d599372bfc98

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
<<<<<<< HEAD
    workoutSession: (context) => const WorkoutSessionScreen(),
=======
    exerciseSearchAndFilters: (context) =>
        const ExerciseSearchAndFiltersScreen(),
    exerciseSelection: (context) => const ExerciseSelectionScreen(),
>>>>>>> 3990f765599116baa95fd03c98b1d599372bfc98
  };
}
