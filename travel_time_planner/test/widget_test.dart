import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:travel_time_planner/app.dart';
import 'package:travel_time_planner/screens/login_screen.dart';
import 'package:travel_time_planner/screens/planner_screen.dart';
import 'package:travel_time_planner/screens/registration_screen.dart';
import 'package:travel_time_planner/screens/splash_screen.dart';
import 'package:travel_time_planner/screens/welcome_screen.dart';

void main() {
  testWidgets('uses Material 3 themes for light and dark modes', (
    tester,
  ) async {
    await tester.pumpWidget(const TravelTimePlannerApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.theme?.useMaterial3, isTrue);
    expect(app.darkTheme?.useMaterial3, isTrue);
    expect(app.theme?.brightness, Brightness.light);
    expect(app.darkTheme?.brightness, Brightness.dark);
    expect(app.themeMode, ThemeMode.system);
  });

  testWidgets('splash transitions to welcome and then to the planner', (
    tester,
  ) async {
    await tester.pumpWidget(const TravelTimePlannerApp());

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.text('Travel Time'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2200));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Every trip,\nright on time.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Get Started'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerScreen), findsOneWidget);
  });

  testWidgets('welcome layout responds to compact and wide screens', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final size in [const Size(390, 844), const Size(1200, 900)]) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Get Started'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      final exception = tester.takeException();
      expect(exception, isNull, reason: 'layout at $size');
    }

    await tester.tap(find.byKey(const Key('login-button')));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });

  testWidgets('login validates credentials and toggles password visibility', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login-email-field')),
      'not-an-email',
    );
    await tester.enterText(
      find.byKey(const Key('login-password-field')),
      'demo-password',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('login-email-field')),
      'traveler@example.com',
    );
    await tester.tap(find.byKey(const Key('password-visibility-button')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<EditableText>(
            find.descendant(
              of: find.byKey(const Key('login-password-field')),
              matching: find.byType(EditableText),
            ),
          )
          .obscureText,
      isFalse,
    );

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Sign-in is unavailable in this demo. No credentials were sent.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('registration validates identity and matching passwords', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: RegistrationScreen()));

    await tester.ensureVisible(find.byKey(const Key('register-submit-button')));
    await tester.tap(find.byKey(const Key('register-submit-button')));
    await tester.pumpAndSettle();
    expect(find.text('Name is required.'), findsOneWidget);
    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Phone number is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(find.text('Confirm password is required.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('registration-name-field')),
      'Taylor Traveler',
    );
    await tester.enterText(
      find.byKey(const Key('registration-email-field')),
      'not-an-email',
    );
    await tester.enterText(
      find.byKey(const Key('registration-phone-field')),
      '1234',
    );
    await tester.enterText(
      find.byKey(const Key('registration-password-field')),
      'short',
    );
    await tester.enterText(
      find.byKey(const Key('registration-confirm-password-field')),
      'does-not-match',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('register-submit-button')));
    await tester.tap(find.byKey(const Key('register-submit-button')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter a valid phone number.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('registration-email-field')),
      'taylor@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('registration-phone-field')),
      '+1 (555) 123-4567',
    );
    await tester.enterText(
      find.byKey(const Key('registration-password-field')),
      'securepass1',
    );
    await tester.enterText(
      find.byKey(const Key('registration-confirm-password-field')),
      'securepass1',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('register-submit-button')));
    await tester.tap(find.byKey(const Key('register-submit-button')));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Registration is unavailable in this demo. No details were sent.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('registration links back to login', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Create an account'));
    await tester.pumpAndSettle();
    expect(find.byType(RegistrationScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Already have an account? Log in'));
    await tester.tap(find.text('Already have an account? Log in'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('plans a trip and shows its arrival summary', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PlannerScreen()));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Starting point'),
      'Home',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Destination'),
      'Airport',
    );
    await tester.tap(find.text('Plan my trip'));
    await tester.pumpAndSettle();

    expect(find.text('Your trip is planned'), findsOneWidget);
    expect(find.text('Home to Airport'), findsOneWidget);
    expect(find.textContaining('Arrive '), findsOneWidget);
  });
}
