import 'package:material_ui/material_ui.dart';

import '../models/travel_trip.dart';

class TripStore extends ChangeNotifier {
  final List<TravelTrip> _trips = [];

  List<TravelTrip> get trips => List.unmodifiable(_trips);

  List<TravelTrip> get upcomingTrips {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcoming =
        _trips.where((trip) {
          final departureDate = DateTime(
            trip.departureAt.year,
            trip.departureAt.month,
            trip.departureAt.day,
          );
          return !departureDate.isBefore(today);
        }).toList()..sort(
          (first, second) => first.departureAt.compareTo(second.departureAt),
        );
    return List.unmodifiable(upcoming);
  }

  void addTrip(TravelTrip trip) {
    _trips.add(trip);
    notifyListeners();
  }
}

class TripStoreScope extends InheritedNotifier<TripStore> {
  const TripStoreScope({
    super.key,
    required TripStore store,
    required super.child,
  }) : super(notifier: store);

  static TripStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TripStoreScope>();
    final store = scope?.notifier;
    if (store == null) {
      throw FlutterError('TripStoreScope is missing from this context.');
    }
    return store;
  }
}
