import 'package:material_ui/material_ui.dart';

import '../models/travel_trip.dart';
import '../models/transport_mode.dart';
import '../widgets/transport_mode_icon.dart';

class TripItineraryScreen extends StatelessWidget {
  const TripItineraryScreen({super.key, required this.trip});

  final TravelTrip trip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Travel itinerary')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(trip.name, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 6),
            Text(
              '${trip.origin} to ${trip.destination}',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 22),
            Card(
              color: colors.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _ItineraryStop(
                      label: 'Departure',
                      location: trip.origin,
                      icon: Icons.flight_takeoff_rounded,
                      formattedDateTime:
                          '${localizations.formatMediumDate(trip.departureAt)}'
                          ' at ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(trip.departureAt))}',
                    ),
                    const Divider(height: 28),
                    _ItineraryStop(
                      label: 'Arrival',
                      location: trip.destination,
                      icon: Icons.flight_land_rounded,
                      formattedDateTime:
                          '${localizations.formatMediumDate(trip.arrivalAt)}'
                          ' at ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(trip.arrivalAt))}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              color: colors.surfaceContainerLow,
              child: ListTile(
                key: const Key('itinerary-transport'),
                leading: Icon(
                  transportModeIcon(trip.transportMode),
                  color: colors.primary,
                ),
                title: const Text('Transportation'),
                subtitle: Text(trip.transportMode.label),
              ),
            ),
            Card(
              color: colors.primaryContainer,
              child: ListTile(
                key: const Key('itinerary-duration'),
                leading: Icon(
                  Icons.schedule_rounded,
                  color: colors.onPrimaryContainer,
                ),
                title: Text(
                  'Travel duration',
                  style: TextStyle(color: colors.onPrimaryContainer),
                ),
                subtitle: Text(
                  trip.formattedTravelDuration,
                  style: TextStyle(color: colors.onPrimaryContainer),
                ),
              ),
            ),
            Card(
              color: colors.surfaceContainerLow,
              child: ListTile(
                leading: Icon(
                  Icons.event_repeat_rounded,
                  color: colors.primary,
                ),
                title: const Text('Return date'),
                subtitle: Text(localizations.formatMediumDate(trip.returnDate)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItineraryStop extends StatelessWidget {
  const _ItineraryStop({
    required this.label,
    required this.location,
    required this.icon,
    required this.formattedDateTime,
  });

  final String label;
  final String location;
  final IconData icon;
  final String formattedDateTime;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: Icon(icon),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 3),
              Text(location, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 3),
              Text(formattedDateTime),
            ],
          ),
        ),
      ],
    );
  }
}
