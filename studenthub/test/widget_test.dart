// ignore: deprecated_member_use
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
  group('Authentication & Tutor Sign In', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await StudentHubStore.instance.loadAll();
    });

    testWidgets(
      'Sign In shows 4 role options and hides Admin after admin logs in',
      (WidgetTester tester) async {
        await tester.pumpWidget(const StudentHubApp());
        await tester.pumpAndSettle();

        expect(find.text('Log In'), findsOneWidget);
        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();

        expect(find.text('Admin'), findsOneWidget);
        expect(find.text('Tutor'), findsOneWidget);
        expect(find.text('Moderator'), findsOneWidget);
        expect(find.text('Student'), findsOneWidget);

        await StudentHubStore.instance.markAdminLoggedIn();
        await tester.pumpAndSettle();

        expect(find.text('Admin'), findsNothing);
        expect(find.text('Tutor'), findsOneWidget);
        expect(find.text('Moderator'), findsOneWidget);
        expect(find.text('Student'), findsOneWidget);
      },
    );

    testWidgets(
      'Tutor Sign In shows experience fields only when Yes is selected and logs in',
      (WidgetTester tester) async {
        await tester.pumpWidget(const StudentHubApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();

        // Default Experience is No -> extra fields should not be visible.
        expect(find.text('Experience Year'), findsNothing);
        expect(find.text('Previous Institute'), findsNothing);

        // Selecting Yes pops up the 4 extra fields.
        await tester.ensureVisible(find.text('Yes'));
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        expect(find.text('Experience Year'), findsOneWidget);
        expect(find.text('Previous Institute'), findsOneWidget);
        expect(find.text('How long you been work there'), findsOneWidget);
        expect(find.text('Institute Location'), findsOneWidget);

        // Selecting No hides them again.
        await tester.tap(find.text('No'));
        await tester.pumpAndSettle();

        expect(find.text('Experience Year'), findsNothing);
        expect(find.text('Previous Institute'), findsNothing);

        // Fill Tutor form with Yes experience and submit.
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'First name'),
          'Shanjidul',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Last name'),
          'Nuhin',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'),
          'nuhin@example.com',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Phone number'),
          '01700000000',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          'secret123',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Education'),
          'B.Sc. in CSE',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Home town'),
          'Cumilla',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Current city'),
          'Dhaka',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Subject to teach'),
          'Mathematics',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Experience Year'),
          '2 years',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Previous Institute'),
          'ABC Academy',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'How long you been work there'),
          '1.5 years',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Institute Location'),
          'Mirpur, Dhaka',
        );
        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'Tell me something about yourself',
          ),
          'Passionate about teaching math and programming.',
        );

        await tester.ensureVisible(find.text('Sign In as Tutor'));
        await tester.tap(find.text('Sign In as Tutor'));
        await tester.pumpAndSettle();

        expect(StudentHubStore.instance.isLoggedIn.value, isTrue);
        expect(find.text('Hello, Shanjidul! 👋'), findsOneWidget);

        // Log out and log back in via LoginScreen.
        await tester.tap(_navTab('Profile'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Log Out'));
        await tester.tap(find.text('Log Out'));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
        await tester.pumpAndSettle();

        expect(find.text('Log In'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'),
          'nuhin@example.com',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Password'),
          'secret123',
        );
        await tester.tap(find.widgetWithText(FilledButton, 'Log In'));
        await tester.pumpAndSettle();

        expect(StudentHubStore.instance.isLoggedIn.value, isTrue);
        expect(find.text('Hello, Shanjidul! 👋'), findsOneWidget);
      },
    );
  });

  group('Authenticated StudentHub Workspace', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'studenthub_is_logged_in': true,
      });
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

    testWidgets('Can add a class in Timetable tab', (
      WidgetTester tester,
    ) async {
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
  });
}
