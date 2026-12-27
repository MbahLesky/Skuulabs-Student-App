// What the app knows about subjects and experiments. Titles and descriptions come from each
// sim's sim.config.js in the sims repo. An experiment with a [sim] file is ready to open;
// the others are listed so learners see what is coming.
import 'package:material_ui/material_ui.dart';

class Subject {
  const Subject(this.id, this.name, this.icon, this.tint, this.tintInk);
  final String id;
  final String name;
  final IconData icon;
  final Color tint;
  final Color tintInk;
}

class Experiment {
  const Experiment({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.aim,
    this.sim,
    this.equipment = const [],
    this.steps = const [],
    this.outcome,
  });

  final String id;
  final String subjectId;
  final String title;
  final String aim;

  /// The built sim inside the app (assets/sims/...), or null when not in the app yet.
  final String? sim;
  final List<String> equipment;
  final List<String> steps;
  final String? outcome;

  bool get ready => sim != null;
  Subject get subject => subjectById(subjectId);
}

const subjects = <Subject>[
  Subject('physics', 'Physics', Icons.bolt_rounded, Color(0xFFDBEAFE), Color(0xFF1E40AF)),
  Subject('chemistry', 'Chemistry', Icons.science_rounded, Color(0xFFFFEDD5), Color(0xFF9A3412)),
  Subject('biology', 'Biology', Icons.eco_rounded, Color(0xFFDCFCE7), Color(0xFF166534)),
  Subject('ict', 'ICT', Icons.computer_rounded, Color(0xFFEDE9FE), Color(0xFF5B21B6)),
  Subject('maths', 'Maths', Icons.casino_rounded, Color(0xFFFEF3C7), Color(0xFF92400E)),
];

Subject subjectById(String id) => subjects.firstWhere((s) => s.id == id);

const experiments = <Experiment>[
  Experiment(
    id: 'pendulum',
    subjectId: 'physics',
    title: 'Simple pendulum',
    aim: 'Find g, the pull of gravity, by timing a simple pendulum at several lengths, '
        'as in a GCE O Level practical.',
    sim: 'assets/sims/pendulum.html',
    equipment: ['Bob and string', 'Clamp stand', 'Metre rule', 'Stopwatch'],
    steps: [
      'Set the length l of the string, from the pivot to the centre of the bob, and type it in.',
      'Pull the bob a small way to one side, under 10°, and let it go.',
      'Time a number of full swings (for example 20) and type in how many you counted.',
      'Do this for five lengths. A second timing at each length is optional: it makes the mean more reliable.',
      'Plot T² against l and drag a line of best fit.',
      'Use the gradient to work out g = 4π² ÷ gradient.',
    ],
    outcome: 'A straight line of T² against l. Its gradient gives g, close to 9.8 m/s².',
  ),
  Experiment(
    id: 'density',
    subjectId: 'physics',
    title: 'Density',
    aim: 'Explore density by measuring the mass and volume of different objects.',
  ),
  Experiment(
    id: 'titration',
    subjectId: 'chemistry',
    title: 'Acid–base titration',
    aim: 'Find the concentration of an acid by titration, as in a GCE O Level practical.',
  ),
  Experiment(
    id: 'rates-of-reaction',
    subjectId: 'chemistry',
    title: 'Rates of reaction: temperature',
    aim: 'Time how long the cross takes to disappear as sodium thiosulfate reacts with '
        'hydrochloric acid at several temperatures.',
  ),
  Experiment(
    id: 'food-tests',
    subjectId: 'biology',
    title: 'Food tests',
    aim: 'Test two foods for starch, reducing sugar, protein and fat, as in a GCE O Level practical.',
  ),
  Experiment(
    id: 'osmosis',
    subjectId: 'biology',
    title: 'Osmosis in potato strips',
    aim: 'Weigh potato strips before and after soaking them in sucrose solutions, and find '
        'where the change in mass crosses zero.',
  ),
  Experiment(
    id: 'assemble-computer',
    subjectId: 'ict',
    title: 'Assemble a computer',
    aim: 'Fit the processor, cooler, memory, storage and power supply, switch on to test it, '
        'and learn what each part does.',
  ),
  Experiment(
    id: 'probability',
    subjectId: 'maths',
    title: 'Probability: dice and spinners',
    aim: 'Throw a die and spin a spinner, and watch the relative frequency settle towards '
        'the probability as the trials grow.',
  ),
];

Experiment experimentById(String id) => experiments.firstWhere((e) => e.id == id);

List<Experiment> experimentsIn(String subjectId) =>
    experiments.where((e) => e.subjectId == subjectId).toList();

// ---------- Levels and classes ----------

const levels = <String, List<String>>{
  'Ordinary Level': ['Form 1', 'Form 2', 'Form 3', 'Form 4', 'Form 5'],
  'Advanced Level': ['Lower Sixth', 'Upper Sixth'],
};
