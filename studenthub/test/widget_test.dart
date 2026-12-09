import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:studenthub/main.dart';
import 'package:studenthub/services/student_hub_store.dart';

Finder _navTab(String label) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    );

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await StudentHubStore.instance.loadAll();
  });

  testWidgets('Dashboard renders tasks summary and bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudentHubApp());
    await tester.pumpAndSettle();

    expect(find.text('StudentHub'), findsOneWidget);
    expect(find.text('Total Tasks'), findsOneWidget);
    expect(find.text('Remaining'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Complete Flutter UI'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Complete Flutter UI'), findsOneWidget);
  });

  testWidgets('Can add a new task in Tasks tab', (WidgetTester tester) async {
    await tester.pumpWidget(const StudentHubApp());
    await tester.pumpAndSettle();

    await tester.tap(_navTab('Tasks'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Task name'),
      'Algorithm Lab',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Subject or category'),
      'Algorithms',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(find.text('Algorithm Lab'), findsOneWidget);
  });

  testWidgets('Can add a class in Timetable tab', (WidgetTester tester) async {
    await tester.pumpWidget(const StudentHubApp());
    await tester.pumpAndSettle();

    await tester.tap(_navTab('Timetable'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add class'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Course name'),
      'Operating Systems',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Room / location'),
      'Room 402',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Add class'));
    await tester.pumpAndSettle();

    expect(find.text('Operating Systems'), findsOneWidget);
  });

  testWidgets('Can edit education details and toggle dark mode', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudentHubApp());
    await tester.pumpAndSettle();

    await tester.tap(_navTab('Profile'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Education'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Update Education Info'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'University'),
      'Dhaka University',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('Dhaka University'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(StudentHubStore.instance.isDarkMode.value, isFalse);

    await tester.tap(find.text('Dark Mode'));
    await tester.pumpAndSettle();

    expect(StudentHubStore.instance.isDarkMode.value, isTrue);
  });
}
