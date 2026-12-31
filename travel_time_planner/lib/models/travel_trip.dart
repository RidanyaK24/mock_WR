import 'transport_mode.dart';

class TravelTrip {
  const TravelTrip({
    required this.id,
    required this.name,
    required this.origin,
    required this.destination,
    required this.departureAt,
    required this.arrivalAt,
    required this.returnDate,
    this.transportMode = TransportMode.flight,
  });

  final String id;
  final String name;
  final String origin;
  final String destination;
  final DateTime departureAt;
  final DateTime arrivalAt;
  final DateTime returnDate;
  final TransportMode transportMode;

  Duration get travelDuration => arrivalAt.difference(departureAt);

  String get formattedTravelDuration => formatDuration(travelDuration);

  static String formatDuration(Duration duration) {
    final totalMinutes = duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes.remainder(60);
    final hourLabel = hours == 1 ? 'hour' : 'hours';
    final minuteLabel = minutes == 1 ? 'minute' : 'minutes';
    return '$hours $hourLabel $minutes $minuteLabel';
  }
}
