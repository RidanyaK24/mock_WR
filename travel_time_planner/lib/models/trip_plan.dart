class TripPlan {
  const TripPlan({
    required this.origin,
    required this.destination,
    required this.departure,
    required this.duration,
  });

  final String origin;
  final String destination;
  final DateTime departure;
  final Duration duration;

  DateTime get arrival => departure.add(duration);
}
