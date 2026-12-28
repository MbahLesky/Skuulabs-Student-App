// The pendulum page, opening the bench, and the values that come back.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skuulabs_student/state/app_state.dart';

import 'helpers.dart';

Future<void> openPendulumPage(WidgetTester tester) async {
  await tapText(tester, 'Open the experiment');
  expect(find.text('Open the bench'), findsOneWidget);
}

Future<void> openBenchButton(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('openBench')));
  await tester.tap(find.byKey(const Key('openBench')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Home starts with the pendulum when nothing has been opened', (tester) async {
    await startApp(tester, profile: amina);
    expect(find.text('START HERE'), findsOneWidget);
    expect(find.text('CONTINUE'), findsNothing);
    expect(find.descendant(of: find.byKey(const Key('heroCard')), matching: find.text('Simple pendulum')),
        findsOneWidget);
  });

  testWidgets('each tab of the experiment page: About, Steps, Values, Tutorial', (tester) async {
    await startApp(tester, profile: amina);
    await openPendulumPage(tester);

    expect(find.text('AIM'), findsOneWidget);
    expect(find.text('Stopwatch'), findsOneWidget);
    expect(find.textContaining('close to 9.8 m/s²'), findsOneWidget);
    expect(find.text('Full screen · works offline · 6 steps'), findsOneWidget);

    await tapText(tester, 'Steps');
    for (var i = 1; i <= 6; i++) {
      expect(find.text('$i'), findsOneWidget);
    }
    expect(find.textContaining('A second timing at each length is optional'), findsOneWidget);

    await tapText(tester, 'Values');
    expect(find.textContaining('No values yet'), findsOneWidget);

    await tapText(tester, 'Tutorial');
    expect(find.text('Video tutorial coming soon'), findsOneWidget);

    await tapText(tester, 'About');
    expect(find.text('AIM'), findsOneWidget);
  });

  testWidgets('a full run with g: values, Done, Progress and Continue all update', (tester) async {
    final (state, bench) = await startApp(tester, profile: amina);
    bench.next = sampleRun();
    await openPendulumPage(tester);
    await openBenchButton(tester);

    expect(bench.opened, [('pendulum', 'en')]);
    await tapText(tester, 'Values');
    expect(find.byKey(const Key('valuesCard')), findsOneWidget);
    expect(find.text('40.0'), findsOneWidget);
    expect(find.text('1.27'), findsOneWidget, reason: 'T = 25.4 / 20');
    expect(find.text('1.61'), findsOneWidget, reason: 'T² = 1.27²');
    expect(find.text('9.71 m/s²'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^Last run: .*10:42')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('CONTINUE'), findsOneWidget);
    expect(find.text('Back to the bench'), findsOneWidget);

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Progress')));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsWidgets);
    expect(find.text('of 8 experiments done'), findsOneWidget);
    expect(find.text('2 readings · g = 9.71 m/s²'), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget, reason: 'physics bar');

    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Experiments')));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsOneWidget);
    expect(state.runs['pendulum']!.length, 1);
  });

  testWidgets('Continue on Home goes straight back to the bench', (tester) async {
    final (_, bench) = await startApp(tester, profile: amina, prefs: {'lastOpened': 'pendulum'});
    expect(find.text('CONTINUE'), findsOneWidget);
    await tapText(tester, 'Back to the bench');
    expect(bench.opened.single.$1, 'pendulum');
  });

  testWidgets('readings without a line yet: the table shows and g asks for the line', (tester) async {
    final (_, bench) = await startApp(tester, profile: amina);
    bench.next = sampleRun(withG: false);
    await openPendulumPage(tester);
    await openBenchButton(tester);
    await tapText(tester, 'Values');
    expect(find.text('60.0'), findsOneWidget);
    expect(find.text('Draw the line on the bench to find it'), findsOneWidget);
  });

  testWidgets('leaving the bench with nothing recorded keeps no run, but still sets Continue', (tester) async {
    final (state, bench) = await startApp(tester, profile: amina);
    bench.next = Run(at: DateTime(2026, 12, 27), readings: const []);
    await openPendulumPage(tester);
    await openBenchButton(tester);
    expect(state.runs['pendulum'], isNull);
    await tapText(tester, 'Values');
    expect(find.textContaining('No values yet'), findsOneWidget);

    bench.next = null; // the page could not be read
    await openBenchButton(tester);
    expect(state.runs['pendulum'], isNull);
    expect(state.lastOpened, 'pendulum');
  });

  testWidgets('a French lab card opens the bench in French', (tester) async {
    final (_, bench) = await startApp(tester,
        profile: const Profile(name: 'Paul', level: 'Advanced Level', className: 'Upper Sixth', lang: 'fr'));
    await openPendulumPage(tester);
    await openBenchButton(tester);
    expect(bench.opened.single, ('pendulum', 'fr'));
  });

  testWidgets('the newest run shows first, and runs survive a restart', (tester) async {
    final (state, bench) = await startApp(tester, profile: amina);
    bench.next = sampleRun();
    await openPendulumPage(tester);
    await openBenchButton(tester);
    bench.next = Run(at: DateTime(2026, 12, 28, 9, 5), readings: const [Reading(l: 80, n: 10, t: 18.0)], g: 9.8);
    await openBenchButton(tester);
    await tapText(tester, 'Values');
    expect(find.text('80.0'), findsOneWidget);
    expect(find.text('40.0'), findsNothing);

    final again = AppState(await SharedPreferences.getInstance());
    expect(again.runs['pendulum']!.length, 2);
    expect(again.latestRun('pendulum')!.g, 9.8);
    expect(again.profile!.name, 'Amina');
    expect(state.tried('pendulum'), isTrue);
  });
}
