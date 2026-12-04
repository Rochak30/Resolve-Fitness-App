// Owner: Nirajan

import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/repository/exercise_guide_repository_impl.dart';
import 'package:resolve/viewmodel/exercise_guide_viewmodel.dart';

void main() {
  test('Loads the guide for an exercise', () async {
    final viewModel = ExerciseGuideViewModel(
      repository: ExerciseGuideRepositoryImpl(),
    );

    await viewModel.load('ex_019');

    expect(viewModel.guide?.name, 'Barbell Bicep Curl');
    expect(viewModel.guide?.steps, isNotEmpty);
    expect(viewModel.errorMessage, isNull);
  });

  test('Says so when there is no guide', () async {
    final viewModel = ExerciseGuideViewModel(
      repository: ExerciseGuideRepositoryImpl(),
    );

    await viewModel.load('ex_999');

    expect(viewModel.guide, isNull);
    expect(viewModel.errorMessage, 'There is no guide for this exercise yet');
  });
}
