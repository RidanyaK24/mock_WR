class TravelTrip {
  const TravelTrip({
    required this.id,
    required this.name,
    required this.origin,
    required this.destination,
    required this.departureAt,
    required this.arrivalAt,
    required this.returnDate,
  });

  final String id;
  final String name;
  final String origin;
  final String destination;
  final DateTime departureAt;
  final DateTime arrivalAt;
  final DateTime returnDate;
}
