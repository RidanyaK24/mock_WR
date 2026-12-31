import 'package:material_ui/material_ui.dart';

import '../models/travel_trip.dart';
import '../providers/trip_store.dart';

class TripsScreen extends StatelessWidget {
  const TripsScreen({
    super.key,
    required this.onPlanTrip,
    required this.onSelectTrip,
  });

  final VoidCallback onPlanTrip;
  final ValueChanged<TravelTrip> onSelectTrip;

  @override
  Widget build(BuildContext context) {
    final trips = TripStoreScope.of(context).trips;
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Text('My trips', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Your saved itineraries, all in one place.',
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 22),
          if (trips.isEmpty)
            _NoTripsState(onPlanTrip: onPlanTrip)
          else
            ...trips.map(
              (trip) => _TripCard(trip: trip, onTap: () => onSelectTrip(trip)),
            ),
        ],
      ),
    );
  }
}

class _NoTripsState extends StatelessWidget {
  const _NoTripsState({required this.onPlanTrip});

  final VoidCallback onPlanTrip;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(Icons.luggage_outlined, size: 48, color: colors.primary),
            const SizedBox(height: 12),
            Text(
              'No trips planned yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Create your first itinerary and it will be waiting here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onPlanTrip,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Plan a trip'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip, required this.onTap});

  final TravelTrip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(trip.departureAt);

    return Card(
      color: colors.surfaceContainerLow,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          foregroundColor: colors.onPrimaryContainer,
          child: const Icon(Icons.flight_rounded),
        ),
        title: Text(trip.name),
        subtitle: Text('${trip.origin} to ${trip.destination}\n$date'),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
