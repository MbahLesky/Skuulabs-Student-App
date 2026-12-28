// The lab card on first open, and changing it later.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

bool enterEnabled(WidgetTester tester) =>
    tester.widget<FilledButton>(find.byKey(const Key('enter'))).onPressed != null;

void main() {
  testWidgets('first open shows the lab card, and Enter waits for name, level and class', (tester) async {
    await startApp(tester);
    expect(find.text('Get your lab card'), findsOneWidget);
    expect(enterEnabled(tester), isFalse);

    await tester.enterText(find.byKey(const Key('name')), 'Amina');
    await tester.pump();
    expect(enterEnabled(tester), isFalse, reason: 'no level yet');

    await tapText(tester, 'Ordinary Level');
    expect(find.text('Form 1'), findsOneWidget);
    expect(find.text('Form 5'), findsOneWidget);
    expect(find.text('Lower Sixth'), findsNothing);
    expect(enterEnabled(tester), isFalse, reason: 'no class yet');

    await tapText(tester, 'Form 4');
    expect(enterEnabled(tester), isTrue);
  });

  testWidgets('a blank name keeps Enter off', (tester) async {
    await startApp(tester);
    await tester.enterText(find.byKey(const Key('name')), '   ');
    await tapText(tester, 'Advanced Level');
    await tapText(tester, 'Upper Sixth');
    expect(enterEnabled(tester), isFalse);
  });

  testWidgets('switching level clears the class and shows that level\'s classes', (tester) async {
    await startApp(tester);
    await tester.enterText(find.byKey(const Key('name')), 'Amina');
    await tapText(tester, 'Ordinary Level');
    await tapText(tester, 'Form 2');
    expect(enterEnabled(tester), isTrue);

    await tapText(tester, 'Advanced Level');
    expect(find.text('Form 2'), findsNothing);
    expect(find.text('Lower Sixth'), findsOneWidget);
    expect(find.text('Upper Sixth'), findsOneWidget);
    expect(enterEnabled(tester), isFalse);
  });

  testWidgets('English: entering the lab saves the card and opens Home', (tester) async {
    final (state, _) = await startApp(tester);
    await tester.enterText(find.byKey(const Key('name')), ' Amina ');
    await tapText(tester, 'Ordinary Level');
    await tapText(tester, 'Form 4');
    await tapText(tester, 'Enter the lab');

    expect(find.text('Hi, Amina'), findsOneWidget);
    expect(find.text('Form 4 · Ordinary Level'), findsOneWidget);
    expect(state.profile!.lang, 'en');
  });

  testWidgets('Français: the language is saved for the experiments', (tester) async {
    final (state, _) = await startApp(tester);
    await tester.enterText(find.byKey(const Key('name')), 'Paul');
    await tapText(tester, 'Advanced Level');
    await tapText(tester, 'Lower Sixth');
    await tapText(tester, 'Français');
    await tapText(tester, 'Enter the lab');

    expect(state.profile!.lang, 'fr');
    expect(state.profile!.className, 'Lower Sixth');
    expect(find.text('Lower Sixth · Advanced Level'), findsOneWidget);
  });

  testWidgets('a returning learner goes straight to Home', (tester) async {
    await startApp(tester, prefs: {
      'profile': '{"name":"Amina","level":"Ordinary Level","class":"Form 4","lang":"en"}',
    });
    expect(find.text('Hi, Amina'), findsOneWidget);
    expect(find.text('Get your lab card'), findsNothing);
  });

  testWidgets('the lab card can be changed later from Home', (tester) async {
    final (state, _) = await startApp(tester, profile: amina);
    await tester.tap(find.byKey(const Key('editCard')));
    await tester.pumpAndSettle();
    expect(find.text('Your lab card'), findsOneWidget);
    expect(enterEnabled(tester), isTrue, reason: 'the saved card is filled in');

    await tester.enterText(find.byKey(const Key('name')), 'Aminatou');
    await tapText(tester, 'Form 5');
    await tapText(tester, 'Save');

    expect(find.text('Hi, Aminatou'), findsOneWidget);
    expect(find.text('Form 5 · Ordinary Level'), findsOneWidget);
    expect(state.profile!.name, 'Aminatou');
  });
}
