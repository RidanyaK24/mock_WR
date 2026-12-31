import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:travel_time_planner/app.dart';
import 'package:travel_time_planner/screens/planner_screen.dart';
import 'package:travel_time_planner/screens/splash_screen.dart';

void main() {
  testWidgets('uses Material 3 themes for light and dark modes', (tester) async {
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

    expect(find.text('Your next journey,\nright on time.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Plan a journey'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Plan a journey'));
    await tester.pumpAndSettle();

    expect(find.byType(PlannerScreen), findsOneWidget);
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
