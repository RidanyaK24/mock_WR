import 'package:flutter_test/flutter_test.dart';
import 'package:travel_time_planner/models/travel_trip.dart';

void main() {
  test('calculates overnight travel duration from elapsed time', () {
    final trip = TravelTrip(
      id: 'overnight',
      name: 'Night train',
      origin: 'Paris',
      destination: 'Rome',
      departureAt: DateTime(2026, 12, 31, 23, 30),
      arrivalAt: DateTime(2027, 1, 1, 1, 15),
      returnDate: DateTime(2027, 1, 2),
    );

    expect(trip.travelDuration, const Duration(minutes: 105));
    expect(trip.formattedTravelDuration, '1 hour 45 minutes');
  });
}
