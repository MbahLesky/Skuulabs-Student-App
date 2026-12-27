import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skuulabs_student/data/catalog.dart';
import 'package:skuulabs_student/main.dart';
import 'package:skuulabs_student/state/app_state.dart';

/// A bench that opens nothing and hands back whatever the test sets.
class FakeBench {
  Run? next;
  final opened = <(String, String)>[]; // (experiment id, language)
  Future<Run?> call(BuildContext context, Experiment e, String lang) async {
    opened.add((e.id, lang));
    return next;
  }
}

const amina = Profile(name: 'Amina', level: 'Ordinary Level', className: 'Form 4', lang: 'en');

Future<(AppState, FakeBench)> startApp(WidgetTester tester, {Profile? profile, Map<String, Object>? prefs}) async {
  // A tall phone, so lists show without scrolling in most tests
  tester.view.physicalSize = const Size(390 * 3, 1100 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(prefs ?? {});
  final state = AppState(await SharedPreferences.getInstance());
  if (profile != null) await state.saveProfile(profile);
  final bench = FakeBench();
  state.openBench = bench.call;
  await tester.pumpWidget(SkuulabsApp(state: state));
  await tester.pumpAndSettle();
  return (state, bench);
}

Run sampleRun({bool withG = true}) => Run(
      at: DateTime(2026, 12, 27, 10, 42),
      readings: const [
        Reading(l: 40, n: 20, t: 25.4),
        Reading(l: 60, n: 20, t: 31.1),
      ],
      g: withG ? 9.71 : null,
    );

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}
