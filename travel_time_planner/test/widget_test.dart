import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:travel_time_planner/app.dart';
import 'package:travel_time_planner/models/travel_trip.dart';
import 'package:travel_time_planner/models/transport_mode.dart';
import 'package:travel_time_planner/providers/trip_store.dart';
import 'package:travel_time_planner/screens/app_shell.dart';
import 'package:travel_time_planner/screens/dashboard_screen.dart';
import 'package:travel_time_planner/screens/explore_screen.dart';
import 'package:travel_time_planner/screens/login_screen.dart';
import 'package:travel_time_planner/screens/planner_screen.dart';
import 'package:travel_time_planner/screens/registration_screen.dart';
import 'package:travel_time_planner/screens/splash_screen.dart';
import 'package:travel_time_planner/screens/trip_creation_screen.dart';
import 'package:travel_time_planner/screens/trip_itinerary_screen.dart';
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

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.text('Good day, traveler'), findsOneWidget);
  });

  testWidgets('dashboard offers upcoming trips, actions and suggestions', (
    tester,
  ) async {
    final tripStore = TripStore();
    addTearDown(tripStore.dispose);
    await tester.pumpWidget(
      TripStoreScope(
        store: tripStore,
        child: const MaterialApp(home: AppShell()),
      ),
    );

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Good day, traveler'), findsOneWidget);
    expect(find.text('Upcoming trips'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('No upcoming trips yet'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No upcoming trips yet'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Destination inspiration'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Destination inspiration'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('navigation-explore')));
    await tester.pumpAndSettle();
    expect(find.byType(ExploreScreen), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('destination-search-field')),
      'Canada',
    );
    await tester.tap(find.text('Banff'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('trip-destination-field')),
          )
          .controller
          ?.text,
      'Banff',
    );
    await tester.tap(find.byKey(const ValueKey('navigation-home')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Kyoto'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Kyoto'));
    await tester.pumpAndSettle();
    expect(find.byType(TripCreationScreen), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const Key('trip-destination-field')),
          )
          .controller
          ?.text,
      'Kyoto',
    );
  });

  testWidgets('trip creation validates fields and updates upcoming trips', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    tester.view
      ..physicalSize = const Size(800, 1000)
      ..devicePixelRatio = 1;
    final tripStore = TripStore();
    var tripCreated = false;
    addTearDown(tripStore.dispose);
    await tester.pumpWidget(
      TripStoreScope(
        store: tripStore,
        child: MaterialApp(
          home: Scaffold(
            body: TripCreationScreen(onTripCreated: () => tripCreated = true),
          ),
        ),
      ),
    );

    expect(find.text('2 hours 0 minutes'), findsOneWidget);
    await tester.tap(find.byKey(const Key('create-trip-button')));
    await tester.pumpAndSettle();
    expect(find.text('Trip name is required.'), findsOneWidget);
    expect(find.text('Starting location is required.'), findsOneWidget);
    expect(find.text('Destination is required.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('trip-name-field')),
      'Japan Holiday',
    );
    await tester.enterText(find.byKey(const Key('trip-origin-field')), 'Home');
    await tester.enterText(
      find.byKey(const Key('trip-destination-field')),
      'Kyoto',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    for (final mode in TransportMode.values) {
      expect(find.byKey(Key('transport-mode-${mode.name}')), findsOneWidget);
    }
    await tester.ensureVisible(find.byKey(const Key('transport-mode-train')));
    await tester.tap(find.byKey(const Key('transport-mode-train')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('create-trip-button')));
    await tester.pumpAndSettle();

    expect(tripCreated, isTrue);
    expect(tripStore.trips, hasLength(1));
    expect(tripStore.trips.single.name, 'Japan Holiday');
    expect(tripStore.trips.single.origin, 'Home');
    expect(tripStore.trips.single.destination, 'Kyoto');
    expect(tripStore.trips.single.transportMode, TransportMode.train);
    expect(
      tripStore.trips.single.arrivalAt.isAfter(
        tripStore.trips.single.departureAt,
      ),
      isTrue,
    );

    await tester.pumpWidget(
      TripStoreScope(
        store: tripStore,
        child: const MaterialApp(home: AppShell()),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Japan Holiday'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Japan Holiday'), findsOneWidget);
  });

  testWidgets('departure and arrival pickers enforce date ordering', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: TripCreationScreen(onTripCreated: () {})),
      ),
    );

    expect(find.text('Departure'), findsOneWidget);
    expect(find.text('Arrival'), findsOneWidget);
    expect(find.text('Return date'), findsOneWidget);
    final today = DateTime.now();
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final localizations = MaterialLocalizations.of(
      tester.element(find.byKey(const Key('trip-departure-date'))),
    );
    final departureValue = tester
        .widgetList<Text>(
          find.descendant(
            of: find.byKey(const Key('trip-departure-date')),
            matching: find.byType(Text),
          ),
        )
        .last
        .data!;
    expect(departureValue, contains(localizations.formatMediumDate(tomorrow)));
    expect(
      departureValue,
      contains(
        localizations.formatTimeOfDay(const TimeOfDay(hour: 9, minute: 0)),
      ),
    );

    await tester.tap(find.byKey(const Key('trip-departure-date')));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('trip-arrival-date')));
    await tester.tap(find.byKey(const Key('trip-arrival-date')));
    await tester.pumpAndSettle();
    final arrivalPicker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    expect(arrivalPicker.firstDate.year, tomorrow.year);
    expect(arrivalPicker.firstDate.month, tomorrow.month);
    expect(arrivalPicker.firstDate.day, tomorrow.day);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('trip-return-date')));
    await tester.tap(find.byKey(const Key('trip-return-date')));
    await tester.pumpAndSettle();
    final returnPicker = tester.widget<DatePickerDialog>(
      find.byType(DatePickerDialog),
    );
    final minimumReturnDate = tomorrow.add(const Duration(days: 1));
    expect(returnPicker.firstDate.year, minimumReturnDate.year);
    expect(returnPicker.firstDate.month, minimumReturnDate.month);
    expect(returnPicker.firstDate.day, minimumReturnDate.day);
  });

  testWidgets('saved trips open a detailed itinerary', (tester) async {
    final tripStore = TripStore()
      ..addTrip(
        TravelTrip(
          id: 'overnight-train',
          name: 'Overnight train',
          origin: 'Paris',
          destination: 'Rome',
          departureAt: DateTime(2026, 12, 31, 23, 30),
          arrivalAt: DateTime(2027, 1, 1, 1, 15),
          returnDate: DateTime(2027, 1, 2),
          transportMode: TransportMode.train,
        ),
      );
    addTearDown(tripStore.dispose);

    await tester.pumpWidget(
      TripStoreScope(
        store: tripStore,
        child: const MaterialApp(home: AppShell()),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('navigation-trips')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overnight train'));
    await tester.pumpAndSettle();

    expect(find.byType(TripItineraryScreen), findsOneWidget);
    expect(find.text('Travel itinerary'), findsOneWidget);
    expect(find.text('Paris to Rome'), findsOneWidget);
    expect(find.text('Paris'), findsOneWidget);
    expect(find.text('Rome'), findsOneWidget);
    expect(find.textContaining('11:30 PM'), findsOneWidget);
    expect(find.textContaining('1:15 AM'), findsOneWidget);
    expect(find.text('Train'), findsOneWidget);
    expect(find.text('1 hour 45 minutes'), findsOneWidget);
    expect(find.text('Return date'), findsOneWidget);
  });

  testWidgets(
    'destination search filters city and country and shows empty state',
    (tester) async {
      String? selectedDestination;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ExploreScreen(
              onSelectDestination: (destination) {
                selectedDestination = destination;
              },
            ),
          ),
        ),
      );

      final searchField = find.byKey(const Key('destination-search-field'));
      await tester.enterText(searchField, 'can');
      expect(tester.widget<TextField>(searchField).controller?.text, 'can');
      await tester.pump();
      expect(find.text('1 place found'), findsOneWidget);
      expect(find.text('Banff'), findsOneWidget);
      expect(find.text('Kyoto'), findsNothing);

      await tester.enterText(searchField, 'iceland');
      await tester.pump();
      expect(find.text('Reykjavik'), findsOneWidget);
      expect(find.text('Lisbon'), findsNothing);

      await tester.enterText(searchField, 'Atlantis');
      await tester.pump();
      expect(find.text('No destinations found'), findsOneWidget);
      expect(
        find.text('Try a different city or country name.'),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('clear-destination-search')));
      await tester.pumpAndSettle();
      expect(find.text('Popular destinations'), findsOneWidget);
      await tester.tap(find.text('Kyoto'));
      expect(selectedDestination, 'Kyoto');
    },
  );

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
