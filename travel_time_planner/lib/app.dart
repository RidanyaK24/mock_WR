import 'package:material_ui/material_ui.dart';

import 'screens/planner_screen.dart';
import 'theme/app_theme.dart';

class TravelTimePlannerApp extends StatelessWidget {
  const TravelTimePlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Travel Time Planner',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const PlannerScreen(),
    );
  }
}
