enum TransportMode { bus, train, flight, car, bike }

extension TransportModeLabel on TransportMode {
  String get label => switch (this) {
    TransportMode.bus => 'Bus',
    TransportMode.train => 'Train',
    TransportMode.flight => 'Flight',
    TransportMode.car => 'Car',
    TransportMode.bike => 'Bike',
  };
}
