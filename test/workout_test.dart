import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/repository/workout_repository_impl.dart';
import 'package:resolve/viewmodel/workout_viewmodel.dart';

void main() {
  test('Logging sets moves to the next exercise', () async {
    final viewModel = WorkoutViewModel(repository: WorkoutRepositoryImpl());
    await viewModel.load();

    expect(viewModel.exercise!.name, 'Barbell Bicep Curl');
    expect(viewModel.kg, 15);

    viewModel.changeKg(1.25);
    viewModel.logSet();
    expect(viewModel.currentSet, 2);
    expect(viewModel.totalVolume, 16.25 * 12);

    viewModel.logSet();
    viewModel.logSet();
    expect(viewModel.exercise!.name, 'Dumbbell Hammer Curl');
    expect(viewModel.currentSet, 1);
    expect(viewModel.completedSets, 3);
  });

  test('Skipping every exercise finishes the workout', () async {
    final viewModel = WorkoutViewModel(repository: WorkoutRepositoryImpl());
    await viewModel.load();

    for (int i = 0; i < 6; i++) {
      viewModel.skipExercise();
    }

    expect(viewModel.isFinished, true);
    expect(viewModel.completedSets, 0);
  });
}
