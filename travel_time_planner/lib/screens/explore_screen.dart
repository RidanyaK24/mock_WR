import 'package:material_ui/material_ui.dart';

import '../data/popular_destinations.dart';
import '../models/destination.dart';
import '../widgets/destination_card.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.onSelectDestination});

  final ValueChanged<String> onSelectDestination;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_updateQuery);
  }

  @override
  void dispose() {
    _searchController.removeListener(_updateQuery);
    _searchController.dispose();
    super.dispose();
  }

  void _updateQuery() {
    final query = _searchController.text;
    if (query == _query) return;
    setState(() => _query = query);
  }

  List<Destination> get _results {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return popularDestinations;

    return popularDestinations
        .where(
          (destination) =>
              destination.city.toLowerCase().contains(query) ||
              destination.country.toLowerCase().contains(query),
        )
        .toList();
  }

  void _clearSearch() {
    _searchController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth = constraints.maxWidth - 40;
          final columns = ((contentWidth + 12) / 178).floor().clamp(1, 4);
          final cardWidth = (contentWidth - 12 * (columns - 1)) / columns;
          final results = _results;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            children: [
              Text(
                'Explore destinations',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Search cities and countries for your next trip.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                key: const Key('destination-search-field'),
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search by city or country',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          key: const Key('clear-destination-search'),
                          tooltip: 'Clear search',
                          onPressed: _clearSearch,
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                _query.isEmpty
                    ? 'Popular destinations'
                    : '${results.length} ${results.length == 1 ? 'place' : 'places'} found',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              if (results.isEmpty)
                const _EmptySearchState()
              else
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (final destination in results)
                      DestinationCard(
                        width: cardWidth,
                        destination: destination,
                        onTap: () =>
                            widget.onSelectDestination(destination.city),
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

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            Icon(Icons.travel_explore_rounded, size: 44, color: colors.primary),
            const SizedBox(height: 12),
            Text(
              'No destinations found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Try a different city or country name.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
