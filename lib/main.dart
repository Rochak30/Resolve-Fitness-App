import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/firebase_options.dart';
import 'package:resolve/repository/auth_repository_impl.dart';
import 'package:resolve/repository/dashboard_repository_impl.dart';
import 'package:resolve/repository/exercise_guide_repository_impl.dart';
import 'package:resolve/repository/home_workout_repository_impl.dart';
import 'package:resolve/repository/program_repository_impl.dart';
import 'package:resolve/repository/exercise_repository.dart';
import 'package:resolve/repository/active_run_storage.dart';
import 'package:resolve/repository/location_repository.dart';
import 'package:resolve/repository/one_rep_max_repository.dart';
import 'package:resolve/repository/one_rep_max_repository_impl.dart';
import 'package:resolve/repository/run_repository.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/repository/workout_template_repository_impl.dart';
import 'package:resolve/view/authentication/login_screen.dart';
import 'package:resolve/view/dashboard/dashboard_screen.dart';
import 'package:resolve/viewmodel/auth_viewmodel.dart';
import 'package:resolve/viewmodel/daily_workout_viewmodel.dart';
import 'package:resolve/viewmodel/dashboard_viewmodel.dart';
import 'package:resolve/viewmodel/exercise_guide_viewmodel.dart';
import 'package:resolve/viewmodel/exercise_viewmodel.dart';
import 'package:resolve/viewmodel/home_workout_viewmodel.dart';
import 'package:resolve/viewmodel/one_rep_max_viewmodel.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';
import 'package:resolve/viewmodel/program_viewmodel.dart';
import 'package:resolve/viewmodel/run_history_viewmodel.dart';
import 'package:resolve/viewmodel/run_tracker_viewmodel.dart';
import 'package:resolve/viewmodel/skill_progression_viewmodel.dart';
import 'package:resolve/viewmodel/training_preferences_viewmodel.dart';
import 'package:resolve/viewmodel/workout_builder_viewmodel.dart';
import 'package:resolve/viewmodel/workout_template_viewmodel.dart';
import 'package:resolve/viewmodel/workout_history_viewmodel.dart';
import 'package:resolve/repository/hiit_workout_repository_impl.dart';
import 'package:resolve/repository/calisthenics_repository_impl.dart';
import 'package:resolve/viewmodel/calisthenics_viewmodel.dart';
import 'package:resolve/repository/rep_tracker_repository_impl.dart';
import 'package:resolve/viewmodel/hiit_workout_viewmodel.dart';
import 'package:resolve/viewmodel/rep_tracker_viewmodel.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';
import 'package:resolve/repository/started_program_repository_impl.dart';
import 'package:resolve/viewmodel/program_details_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
          create: (_) =>
              ExerciseGuideViewModel(repository: ExerciseGuideRepositoryImpl()),
        ),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => TrainingPreferencesViewModel()),
        ChangeNotifierProvider(create: (_) => ExerciseViewModel()),
        ChangeNotifierProvider(create: (_) => DailyWorkoutViewModel()),
        ChangeNotifierProvider(
          create: (_) => ProgramViewModel(repository: ProgramRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) => ProgramDetailsViewModel(
            repository: StartedProgramRepositoryImpl(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkoutTemplateViewModel(
            repository: WorkoutTemplateRepositoryImpl(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => WorkoutBuilderViewModel(
            templateRepository: WorkoutTemplateRepositoryImpl(),
            exerciseRepository: ExerciseRepository(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => WorkoutHistoryViewModel()),
        Provider<OneRepMaxRepository>(
          create: (_) => OneRepMaxRepositoryImpl(),
        ),
        ChangeNotifierProvider<OneRepMaxViewModel>(
          create: (context) => OneRepMaxViewModel(
            repository: context.read<OneRepMaxRepository>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              HiitWorkoutViewModel(repository: HiitWorkoutRepositoryImpl()),
        ),
        ChangeNotifierProvider(
          create: (_) => CalisthenicsViewModel(
            repository: CalisthenicsRepositoryImpl(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              RepTrackerViewModel(repository: RepTrackerRepositoryImpl()),
        ),
        ChangeNotifierProvider(create: (_) => SkillProgressionViewModel()),
        ChangeNotifierProvider(
          create: (_) => RunTrackerViewModel(
            locationRepository: GeolocatorLocationRepository(),
            runRepository: RunRepository(),
            activeRunStorage: ActiveRunStorage(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => RunHistoryViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Resolve',
        theme: ThemeData(
          fontFamily: 'PlusJakartaSans',
          appBarTheme: const AppBarTheme(backgroundColor: Colors.white),
        ),
        home: const AuthGate(),
        routes: AppRoutes.routes,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return const DashboardScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
