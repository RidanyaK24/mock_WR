import 'package:material_ui/material_ui.dart';

import '../models/transport_mode.dart';

IconData transportModeIcon(TransportMode mode) => switch (mode) {
  TransportMode.bus => Icons.directions_bus_rounded,
  TransportMode.train => Icons.train_rounded,
  TransportMode.flight => Icons.flight_rounded,
  TransportMode.car => Icons.directions_car_rounded,
  TransportMode.bike => Icons.pedal_bike_rounded,
};
