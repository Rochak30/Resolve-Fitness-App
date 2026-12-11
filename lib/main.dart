import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/firebase_options.dart';
import 'package:resolve/repository/auth_repository_impl.dart';
import 'package:resolve/repository/dashboard_repository_impl.dart';
import 'package:resolve/repository/program_repository_impl.dart';
import 'package:resolve/repository/exercise_guide_repository_impl.dart';
import 'package:resolve/repository/home_workout_repository_impl.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/viewmodel/auth_viewmodel.dart';
import 'package:resolve/viewmodel/dashboard_viewmodel.dart';
import 'package:resolve/viewmodel/exercise_guide_viewmodel.dart';
import 'package:resolve/viewmodel/home_workout_viewmodel.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';
import 'package:resolve/viewmodel/program_viewmodel.dart';
import 'package:resolve/viewmodel/training_preferences_viewmodel.dart';
import 'package:resolve/viewmodel/daily_workout_viewmodel.dart';
import 'package:resolve/viewmodel/exercise_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthViewModel(repository: AuthRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              DashboardViewModel(repository: DashboardRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkoutViewModel(repository: WorkoutRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              HomeWorkoutViewModel(repository: HomeWorkoutRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) => ExerciseGuideViewModel(
            repository: ExerciseGuideRepositoryImpl(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => TrainingPreferencesViewModel()),
        ChangeNotifierProvider(create: (_) => ExerciseViewModel()),
        ChangeNotifierProvider(create: (_) => DailyWorkoutViewModel()),
      ],
      child: MaterialApp(
        // ---------- App settings ----------
        debugShowCheckedModeBanner: false,
        title: 'Resolve',

        // ---------- Theme ----------
        theme: ThemeData(
          fontFamily: 'PlusJakartaSans',
          appBarTheme: const AppBarTheme(backgroundColor: Colors.white),
        ),

        // ---------- Routes ----------
        initialRoute: AppRoutes.homeWorkouts,
        routes: AppRoutes.routes,
      ),
    );
  }
}
