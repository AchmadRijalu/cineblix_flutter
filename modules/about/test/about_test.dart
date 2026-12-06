import 'package:about/about.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the app name and description', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AboutPage()));

    expect(find.widgetWithText(AppBar, 'About'), findsOneWidget);
    expect(find.text('Cineblix'), findsOneWidget);
    expect(find.textContaining('movies and TV series'), findsOneWidget);
    expect(find.textContaining('TMDB'), findsNothing);
    expect(find.text('Test Crash'), findsNothing);
  });

  testWidgets('the Test Crash button calls onTestCrash', (tester) async {
    var crashes = 0;
    await tester.pumpWidget(
      MaterialApp(home: AboutPage(onTestCrash: () => crashes++)),
    );
    await tester.scrollUntilVisible(find.text('Test Crash'), 100);
    await tester.tap(find.text('Test Crash'));
    expect(crashes, 1);
  });
}
