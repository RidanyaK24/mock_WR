import 'package:material_ui/material_ui.dart';

import '../data/popular_destinations.dart';
import '../widgets/destination_card.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key, required this.onSelectDestination});

  final ValueChanged<String> onSelectDestination;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = (constraints.maxWidth / 190).floor().clamp(1, 4);
          final width = (constraints.maxWidth - 32 * (columns - 1)) / columns;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              Text(
                'Explore destinations',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Find inspiration for the next place you visit.',
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final destination in popularDestinations)
                    DestinationCard(
                      width: width,
                      destination: destination,
                      onTap: () => onSelectDestination(destination.city),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
