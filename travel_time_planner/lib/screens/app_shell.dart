import 'package:material_ui/material_ui.dart';

import '../models/travel_trip.dart';
import 'dashboard_screen.dart';
import 'explore_screen.dart';
import 'trip_creation_screen.dart';
import 'trip_itinerary_screen.dart';
import 'trips_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  String? _suggestedDestination;

  void _openPlan({String? destination}) {
    setState(() {
      _suggestedDestination = destination;
      _selectedIndex = 3;
    });
  }

  void _openItinerary(TravelTrip trip) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => TripItineraryScreen(trip: trip)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        onPlanTrip: () => _openPlan(),
        onViewTrips: () => setState(() => _selectedIndex = 2),
        onExploreDestination: () => setState(() => _selectedIndex = 1),
        onSelectSuggestion: (destination) =>
            _openPlan(destination: destination),
      ),
      ExploreScreen(
        onSelectDestination: (destination) =>
            _openPlan(destination: destination),
      ),
      TripsScreen(onPlanTrip: () => _openPlan(), onSelectTrip: _openItinerary),
      TripCreationScreen(
        key: ValueKey(_suggestedDestination),
        initialDestination: _suggestedDestination,
        onTripCreated: () {
          setState(() {
            _selectedIndex = 0;
            _suggestedDestination = null;
          });
        },
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            key: ValueKey('navigation-home'),
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            key: ValueKey('navigation-explore'),
            icon: Icon(Icons.travel_explore_outlined),
            selectedIcon: Icon(Icons.travel_explore_rounded),
            label: 'Explore',
          ),
          NavigationDestination(
            key: ValueKey('navigation-trips'),
            icon: Icon(Icons.luggage_outlined),
            selectedIcon: Icon(Icons.luggage_rounded),
            label: 'My trips',
          ),
          NavigationDestination(
            key: ValueKey('navigation-plan'),
            icon: Icon(Icons.add_location_alt_outlined),
            selectedIcon: Icon(Icons.add_location_alt_rounded),
            label: 'Plan a trip',
          ),
        ],
      ),
    );
  }
}
