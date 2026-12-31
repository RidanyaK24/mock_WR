import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:travel_time_planner/app.dart';

void main() {
  testWidgets('plans a trip and shows its arrival summary', (tester) async {
    await tester.pumpWidget(const TravelTimePlannerApp());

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
