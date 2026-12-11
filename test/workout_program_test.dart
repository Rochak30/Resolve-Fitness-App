// Owner: Rochak

import 'package:flutter_test/flutter_test.dart';
import 'package:resolve/model/workout_program.dart';
import 'package:resolve/repository/program_repository_impl.dart';
import 'package:resolve/viewmodel/program_viewmodel.dart';

void main() {
  // ---------- Viewmodel ----------
  test('Only the programs for the picked goal are shown', () async {
    final viewModel = ProgramViewModel(repository: ProgramRepositoryImpl());
    await viewModel.load();

    for (final goal in ProgramGoal.values) {
      viewModel.selectGoal(goal);

      expect(viewModel.matchingPrograms.length, 2);
      expect(
        viewModel.matchingPrograms.every((program) => program.goal == goal),
        true,
      );
    }
  });

  // ---------- Sample data ----------
  test('Every program has a seven day week with some rest', () async {
    final programs = await ProgramRepositoryImpl().getPrograms();

    for (final program in programs) {
      expect(program.week.length, 7, reason: program.name);
      expect(program.daysPerWeek, inInclusiveRange(3, 6), reason: program.name);
    }
  });
}
