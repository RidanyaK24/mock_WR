import 'package:material_ui/material_ui.dart';

import 'providers/trip_store.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class TravelTimePlannerApp extends StatefulWidget {
  const TravelTimePlannerApp({super.key});

  @override
  State<TravelTimePlannerApp> createState() => _TravelTimePlannerAppState();
}

class _TravelTimePlannerAppState extends State<TravelTimePlannerApp> {
  final _tripStore = TripStore();

  @override
  void dispose() {
    _tripStore.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TripStoreScope(
      store: _tripStore,
      child: MaterialApp(
        title: 'Travel Time Planner',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const SplashScreen(),
      ),
    );
  }
}
