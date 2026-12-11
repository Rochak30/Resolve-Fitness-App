// Owner: Nirajan

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:resolve/core/app_routes.dart';
import 'package:resolve/repository/program_repository_impl.dart';
import 'package:resolve/repository/started_program_repository_impl.dart';
import 'package:resolve/view/programs/program_list_screen.dart';
import 'package:resolve/viewmodel/program_details_viewmodel.dart';
import 'package:resolve/viewmodel/program_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Tapping a program opens its weekly plan', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) =>
                ProgramViewModel(repository: ProgramRepositoryImpl()),
          ),
          ChangeNotifierProvider(
            create: (_) => ProgramDetailsViewModel(
              repository: StartedProgramRepositoryImpl(),
            ),
          ),
        ],
        child: MaterialApp(
          home: const ProgramListScreen(),
          onGenerateRoute: AppRoutes.onGenerateRoute,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fat Burn Starter'));
    await tester.pumpAndSettle();

    expect(find.text('Weekly plan'), findsOneWidget);
    expect(find.text('Start program'), findsOneWidget);
  });
}
