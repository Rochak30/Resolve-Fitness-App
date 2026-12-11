// Owner: Aayusha

enum DifficultyLevel { beginner, intermediate, advanced }

extension DifficultyLevelX on DifficultyLevel {
  String get label => switch (this) {
    DifficultyLevel.beginner => 'Beginner',
    DifficultyLevel.intermediate => 'Intermediate',
    DifficultyLevel.advanced => 'Advanced',
  };

  String get description => switch (this) {
    DifficultyLevel.beginner =>
    'New to training? Simple moves with lighter effort.',
    DifficultyLevel.intermediate =>
    'Trained a few months? Steady volume and more challenge.',
    DifficultyLevel.advanced =>
    'Experienced? Heavy, intense sessions for strong lifters.',
  };
}