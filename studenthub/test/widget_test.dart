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
      'Tutor Sign In filters district/city dropdowns by selected country and validates all fields',
      (WidgetTester tester) async {
        await tester.pumpWidget(const StudentHubApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text('Sign In'));
        await tester.pumpAndSettle();

        // Default country is Bangladesh (+88).
        expect(find.text('+88'), findsOneWidget);

        // Select Australia (+61) -> district & city dropdowns must show Australian options.
        await tester.ensureVisible(find.text('Bangladesh (+88)'));
        await tester.tap(find.text('Bangladesh (+88)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Australia (+61)').last);
        await tester.pumpAndSettle();
        expect(find.text('+61'), findsOneWidget);

        final ausDistrict = find.byKey(const ValueKey('district_Australia'));
        await tester.ensureVisible(ausDistrict);
        await tester.pumpAndSettle();
        await tester.tap(ausDistrict);
        await tester.pumpAndSettle();
        expect(find.text('Victoria'), findsOneWidget);
        expect(find.text('Cumilla'), findsNothing);
        await tester.tap(find.text('Victoria').last);
        await tester.pumpAndSettle();

        final ausCity = find.byKey(const ValueKey('city_Australia'));
        await tester.ensureVisible(ausCity);
        await tester.pumpAndSettle();
        await tester.tap(ausCity);
        await tester.pumpAndSettle();
        expect(find.text('Melbourne'), findsOneWidget);
        expect(find.text('Dhaka'), findsNothing);
        await tester.tap(find.text('Melbourne').last);
        await tester.pumpAndSettle();

        // Switch back to Bangladesh (+88) -> district & city reset and show Bangladesh options.
        await tester.ensureVisible(find.text('Australia (+61)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Australia (+61)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Bangladesh (+88)').last);
        await tester.pumpAndSettle();
        expect(find.text('+88'), findsOneWidget);

        // Invalid email (non-gmail) and invalid Bangladesh phone prefix (015).
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'),
          'nuhin@yahoo.com',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Phone number'),
          '01512345678',
        );
        await tester.pumpAndSettle();

        expect(find.text('Email must end with @Gmail.com.'), findsOneWidget);
        expect(
          find.text(
            'For Bangladesh, phone number must start with 017, 013, 019, 016, 012.',
          ),
          findsOneWidget,
        );

        // Fill valid personal, email, Bangladesh phone, district, and city dropdowns.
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
          'nuhin@Gmail.com',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Phone number'),
          '01712345678',
        );

        // Random characters in Education must be rejected.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Education'),
          'asdfgh',
        );
        await tester.pumpAndSettle();
        expect(
          find.text(
            'Please enter a valid education (no random characters).',
          ),
          findsOneWidget,
        );

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Education'),
          'B.Sc. in CSE',
        );

        final bdDistrict = find.byKey(const ValueKey('district_Bangladesh'));
        await tester.ensureVisible(bdDistrict);
        await tester.pumpAndSettle();
        await tester.tap(bdDistrict);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Cumilla'),
          150,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.text('Cumilla').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cumilla').last);
        await tester.pumpAndSettle();

        final bdCity = find.byKey(const ValueKey('city_Bangladesh'));
        await tester.ensureVisible(bdCity);
        await tester.pumpAndSettle();
        await tester.tap(bdCity);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Dhaka'),
          150,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(find.text('Dhaka').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Dhaka').last);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Subject to teach'),
          'Mathematics',
        );

        // Experience Yes -> work duration > experience years must fail.
        await tester.ensureVisible(find.text('Yes'));
        await tester.tap(find.text('Yes'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Experience Year'),
          '2',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Previous Institute'),
          'ABC Academy',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'How long you been work there'),
          '3',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Institute Location'),
          'Mirpur, Dhaka',
        );
        await tester.pumpAndSettle();

        expect(find.text('Please enter valid information.'), findsOneWidget);

        // Fix work duration to <= experience years (1.5 <= 2).
        await tester.enterText(
          find.widgetWithText(TextFormField, 'How long you been work there'),
          '1.5',
        );
        await tester.pumpAndSettle();
        expect(find.text('Please enter valid information.'), findsNothing);

        // Skipping "Tell me something about yourself (Optional)" leaves it empty.
        expect(
          find.widgetWithText(
            TextFormField,
            'Tell me something about yourself (Optional)',
          ),
          findsOneWidget,
        );

        // Password mismatch check at the end of the form.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Enter Password'),
          'secret123',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Rewrite the password'),
          'different123',
        );
        await tester.pumpAndSettle();
        expect(find.text('Passwords do not match.'), findsOneWidget);

        // Matching password succeeds and logs in.
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Rewrite the password'),
          'secret123',
        );
        await tester.pumpAndSettle();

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
          'nuhin@Gmail.com',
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
