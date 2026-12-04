import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/viewmodel/profile_viewmodel.dart';
import 'package:resolve/viewmodel/training_preferences_viewmodel.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:resolve/firebase_options.dart';
import 'package:resolve/viewmodel/exercise_viewmodel.dart';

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
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
        ChangeNotifierProvider(create: (_) => TrainingPreferencesViewModel()),
        ChangeNotifierProvider(create: (_) => ExerciseViewModel()),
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
        initialRoute: AppRoutes.exerciseSelection,
        routes: AppRoutes.routes,
      ),
    );
  }
}
