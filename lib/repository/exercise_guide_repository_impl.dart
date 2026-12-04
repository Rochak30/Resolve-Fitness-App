// Owner: Nirajan

import 'package:resolve/model/exercise_guide.dart';
import 'package:resolve/repository/exercise_guide_repository.dart';

// Sample guides kept in the app until there is a backend.
// The ids are the same as the ones in the workout.
class ExerciseGuideRepositoryImpl implements ExerciseGuideRepository {
  final List<ExerciseGuide> _guides = [
    ExerciseGuide(
      id: 'ex_019',
      name: 'Barbell Bicep Curl',
      muscle: 'Biceps',
      equipment: 'Barbell',
      startImage: 'assets/images/exercise_ex019_1.jpg',
      endImage: 'assets/images/exercise_ex019_2.jpg',
      steps: [
        'Stand tall, feet about hip width apart.',
        'Hold the bar at shoulder width with your palms facing forward.',
        'Keep your elbows by your sides and curl the bar up to your chest.',
        'Squeeze your biceps for one second at the top.',
        'Lower the bar slowly until your arms are straight again.',
      ],
      mistakes: [
        'Swinging your back to lift the bar.',
        'Letting your elbows move forward.',
        'Dropping the bar quickly on the way down.',
      ],
      breathing: 'Breathe out as you curl up. Breathe in as you lower.',
      safety:
          'If you have to lean back to finish a rep, the weight is too heavy.',
    ),
    ExerciseGuide(
      id: 'ex_020',
      name: 'Dumbbell Hammer Curl',
      muscle: 'Biceps and forearms',
      equipment: 'Dumbbells',
      startImage: 'assets/images/exercise_ex020_1.jpg',
      endImage: 'assets/images/exercise_ex020_2.jpg',
      steps: [
        'Stand tall with a dumbbell in each hand, arms straight.',
        'Turn your palms to face your body.',
        'Keep your elbows still and curl the dumbbells towards your shoulders.',
        'Pause for a moment at the top.',
        'Lower slowly, keeping your palms facing each other.',
      ],
      mistakes: [
        'Twisting your wrists while lifting.',
        'Swinging the dumbbells with your hips.',
        'Stopping halfway on the way down.',
      ],
      breathing: 'Breathe out as you lift. Breathe in as you lower.',
      safety: 'Keep your wrists straight. Start light and build up.',
    ),
    ExerciseGuide(
      id: 'ex_021',
      name: 'Cable Tricep Pushdown',
      muscle: 'Triceps',
      equipment: 'Cable machine',
      startImage: 'assets/images/exercise_ex021_1.jpg',
      endImage: 'assets/images/exercise_ex021_2.jpg',
      steps: [
        'Set the pulley high and attach a short bar.',
        'Stand close, lean forward very slightly and hold the bar with palms down.',
        'Tuck your elbows against your sides.',
        'Press the bar down until your arms are straight.',
        'Let the bar rise slowly while your elbows stay put.',
      ],
      mistakes: [
        'Letting your elbows move away from your body.',
        'Leaning your body weight onto the bar.',
        'Letting the weight snap back up.',
      ],
      breathing: 'Breathe out as you press down. Breathe in as the bar rises.',
      safety:
          'Check the pin is fully inside the weight stack before you start.',
    ),
    ExerciseGuide(
      id: 'ex_022',
      name: 'Preacher Curl Machine',
      muscle: 'Biceps',
      equipment: 'Machine',
      startImage: 'assets/images/exercise_ex022_1.jpg',
      endImage: 'assets/images/exercise_ex022_2.jpg',
      steps: [
        'Adjust the seat so your upper arms rest flat on the pad.',
        'Sit down and hold the handles with your palms facing up.',
        'Curl the handles towards your shoulders.',
        'Squeeze for one second at the top.',
        'Lower slowly until your arms are almost straight.',
      ],
      mistakes: [
        'Lifting your arms off the pad.',
        'Rising from the seat to help the weight up.',
        'Locking your elbows hard at the bottom.',
      ],
      breathing: 'Breathe out as you curl up. Breathe in as you lower.',
      safety: 'Do not drop into the bottom position. It strains your elbows.',
    ),
    ExerciseGuide(
      id: 'ex_037',
      name: 'Overhead Tricep Extension',
      muscle: 'Triceps',
      equipment: 'Dumbbell',
      startImage: 'assets/images/exercise_ex037_1.jpg',
      endImage: 'assets/images/exercise_ex037_2.jpg',
      steps: [
        'Hold one dumbbell with both hands under the top plate.',
        'Lift it above your head until your arms are straight.',
        'Keep your upper arms next to your ears.',
        'Bend your elbows to lower the dumbbell behind your head.',
        'Straighten your arms to bring it back up.',
      ],
      mistakes: [
        'Letting your elbows flare out to the sides.',
        'Arching your lower back.',
        'Moving your upper arms instead of your forearms.',
      ],
      breathing: 'Breathe in as you lower. Breathe out as you push up.',
      safety: 'Hold the dumbbell firmly. Sit on a bench with back support if you feel unsteady.',
    ),
    ExerciseGuide(
      id: 'ex_023',
      name: 'Tricep Bench Dips',
      muscle: 'Triceps',
      equipment: 'Bench',
      startImage: 'assets/images/exercise_ex023_1.jpg',
      endImage: 'assets/images/exercise_ex023_2.jpg',
      steps: [
        'Sit on the edge of a sturdy bench, hands beside your hips.',
        'Walk your feet forward and slide off the bench, arms straight.',
        'Bend your elbows and lower until they make about a right angle.',
        'Keep your back close to the bench.',
        'Push through your hands until your arms are straight.',
      ],
      mistakes: [
        'Going so low that your shoulders hurt.',
        'Shrugging your shoulders up to your ears.',
        'Moving your hips far away from the bench.',
      ],
      breathing: 'Breathe in as you go down. Breathe out as you push up.',
      safety: 'Bend your knees to make it easier. Stop if your shoulders hurt.',
    ),
  ];

  @override
  Future<ExerciseGuide?> getGuide(String exerciseId) async {
    for (final ExerciseGuide guide in _guides) {
      if (guide.id == exerciseId) {
        return guide;
      }
    }
    return null;
  }
}
