// Tabs, subjects, the experiment list and its filter, and experiments not in the app yet.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Finder tab(String label) => find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('the four tabs open their screens', (tester) async {
    await startApp(tester, profile: amina);
    expect(find.text('Hi, Amina'), findsOneWidget);

    await tester.tap(tab('Subjects'));
    await tester.pumpAndSettle();
    expect(find.text('2 experiments · 1 ready'), findsOneWidget, reason: 'physics: pendulum ready, density soon');
    expect(find.text('1 experiment, coming soon'), findsNWidgets(2), reason: 'ICT and Maths');

    await tester.tap(tab('Experiments'));
    await tester.pumpAndSettle();
    expect(find.text('Simple pendulum'), findsWidgets);
    expect(find.text('Probability: dice and spinners'), findsOneWidget);

    await tester.tap(tab('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('of 8 experiments done'), findsOneWidget);
    expect(find.textContaining('Nothing yet'), findsOneWidget);

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Amina'), findsOneWidget);
  });

  testWidgets('See all and All experiments on Home switch tabs', (tester) async {
    await startApp(tester, profile: amina);
    await tapText(tester, 'See all');
    expect(find.text('Subjects'), findsWidgets);
    expect(find.text('2 experiments · 1 ready'), findsOneWidget);

    await tester.tap(tab('Home'));
    await tester.pumpAndSettle();
    await tapText(tester, 'All experiments');
    expect(find.text('Experiments'), findsWidgets);
    expect(find.text('All'), findsOneWidget);
  });

  testWidgets('a subject on Home opens that subject\'s experiments', (tester) async {
    await startApp(tester, profile: amina);
    await tapText(tester, 'Biology');
    expect(find.text('Food tests'), findsOneWidget);
    expect(find.text('Osmosis in potato strips'), findsOneWidget);
    expect(find.text('Simple pendulum'), findsNothing);
  });

  testWidgets('a subject card on the Subjects tab opens its list', (tester) async {
    await startApp(tester, profile: amina);
    await tester.tap(tab('Subjects'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Chemistry');
    expect(find.text('Acid–base titration'), findsOneWidget);
    expect(find.text('Rates of reaction: temperature'), findsOneWidget);
  });

  testWidgets('the subject filter narrows the experiment list, and All brings it back', (tester) async {
    await startApp(tester, profile: amina);
    await tester.tap(tab('Experiments'));
    await tester.pumpAndSettle();
    final list = find.byType(ListView).last;
    Finder row(String t) => find.descendant(of: list, matching: find.text(t));

    expect(row('Food tests'), findsOneWidget);
    await tester.tap(find.descendant(of: list, matching: find.widgetWithText(ChoiceChip, 'Physics')));
    await tester.pumpAndSettle();
    expect(row('Simple pendulum'), findsOneWidget);
    expect(row('Density'), findsOneWidget);
    expect(row('Food tests'), findsNothing);

    await tester.tap(find.descendant(of: list, matching: find.widgetWithText(ChoiceChip, 'All')));
    await tester.pumpAndSettle();
    expect(row('Food tests'), findsOneWidget);
  });

  testWidgets('an experiment not in the app yet says so and cannot open a bench', (tester) async {
    final (_, bench) = await startApp(tester, profile: amina);
    await tester.tap(tab('Experiments'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Food tests');

    expect(find.byKey(const Key('openBench')), findsNothing);
    final soon = tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Coming to the app soon'));
    expect(soon.onPressed, isNull);
    expect(find.textContaining('starch'), findsOneWidget, reason: 'the aim still shows');

    await tapText(tester, 'Steps');
    expect(find.text('The steps come with the bench.'), findsOneWidget);
    await tapText(tester, 'Values');
    expect(find.text('Values will show here once this bench is in the app.'), findsOneWidget);
    await tapText(tester, 'Tutorial');
    expect(find.text('Video tutorial coming soon'), findsOneWidget);
    expect(bench.opened, isEmpty);
  });
}
