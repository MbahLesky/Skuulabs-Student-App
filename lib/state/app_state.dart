// Everything the app remembers, saved on this phone only: the lab card (no sign-in),
// the last experiment opened, and the values each bench run sent back.
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../screens/bench_screen.dart';

class Profile {
  const Profile({required this.name, required this.level, required this.className, required this.lang});
  final String name;
  final String level;
  final String className;
  final String lang; // 'en' or 'fr': passed to the sims

  Map<String, dynamic> toJson() => {'name': name, 'level': level, 'class': className, 'lang': lang};
  static Profile fromJson(Map<String, dynamic> j) => Profile(
      name: j['name'] as String,
      level: j['level'] as String,
      className: j['class'] as String,
      lang: (j['lang'] as String?) ?? 'en');
}

/// One reading the learner recorded at the bench.
class Reading {
  const Reading({required this.l, required this.n, required this.t});
  final double l; // length typed, in cm
  final int n; // swings counted
  final double t; // mean time for n swings, in s
  double get period => t / n;
  double get period2 => period * period;

  Map<String, dynamic> toJson() => {'l': l, 'n': n, 't': t};
  static Reading fromJson(Map<String, dynamic> j) =>
      Reading(l: (j['l'] as num).toDouble(), n: (j['n'] as num).toInt(), t: (j['t'] as num).toDouble());
}

/// What one visit to the bench sent back.
class Run {
  const Run({required this.at, required this.readings, this.g});
  final DateTime at;
  final List<Reading> readings;
  final double? g; // m/s², once the learner has drawn the line

  bool get isEmpty => readings.isEmpty && g == null;

  Map<String, dynamic> toJson() =>
      {'at': at.toIso8601String(), 'readings': readings.map((r) => r.toJson()).toList(), 'g': g};
  static Run fromJson(Map<String, dynamic> j) => Run(
      at: DateTime.parse(j['at'] as String),
      readings: [for (final r in (j['readings'] as List)) Reading.fromJson(Map<String, dynamic>.from(r as Map))],
      g: (j['g'] as num?)?.toDouble());
}

class AppState extends ChangeNotifier {
  AppState(this._prefs) {
    final p = _prefs.getString(_kProfile);
    if (p != null) profile = Profile.fromJson(jsonDecode(p) as Map<String, dynamic>);
    lastOpened = _prefs.getString(_kLast);
    final r = _prefs.getString(_kRuns);
    if (r != null) {
      final map = jsonDecode(r) as Map<String, dynamic>;
      map.forEach((id, list) {
        runs[id] = [for (final x in list as List) Run.fromJson(Map<String, dynamic>.from(x as Map))];
      });
    }
  }

  static const _kProfile = 'profile';
  static const _kLast = 'lastOpened';
  static const _kRuns = 'runs';

  final SharedPreferences _prefs;
  Profile? profile;
  String? lastOpened;
  final Map<String, List<Run>> runs = {};

  /// How the bench opens. Tests swap in a fake that returns readings without a web view.
  BenchOpener openBench = openRealBench;

  Future<void> saveProfile(Profile p) async {
    profile = p;
    await _prefs.setString(_kProfile, jsonEncode(p.toJson()));
    notifyListeners();
  }

  Future<void> markOpened(String id) async {
    lastOpened = id;
    await _prefs.setString(_kLast, id);
    notifyListeners();
  }

  /// Keeps a run. Empty runs (opened and left without a reading) are not kept.
  Future<void> addRun(String id, Run run) async {
    if (run.isEmpty) return;
    (runs[id] ??= []).insert(0, run);
    await _prefs.setString(_kRuns, jsonEncode(runs.map((k, v) => MapEntry(k, v.map((r) => r.toJson()).toList()))));
    notifyListeners();
  }

  Run? latestRun(String id) => (runs[id]?.isNotEmpty ?? false) ? runs[id]!.first : null;
  bool tried(String id) => runs[id]?.isNotEmpty ?? false;
}

/// Gives every screen the app state, and rebuilds them when it changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
