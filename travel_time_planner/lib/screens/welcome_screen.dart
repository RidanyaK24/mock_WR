import 'package:material_ui/material_ui.dart';

import '../widgets/travel_logo.dart';
import 'planner_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _startPlanning(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const PlannerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
              children: [
                Center(
                  child: TravelLogo(
                    size: 112,
                    foregroundColor: colors.primary,
                    backgroundColor: colors.primaryContainer,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  'Your next journey,\nright on time.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(fontSize: 30),
                ),
                const SizedBox(height: 12),
                Text(
                  'Plan when to leave, add your travel time, '
                  'and know when you will arrive.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                Card(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: const [
                        _WelcomeFeature(
                          icon: Icons.route_rounded,
                          title: 'Set your route',
                          subtitle: 'Add a starting point and destination.',
                        ),
                        _WelcomeFeature(
                          icon: Icons.schedule_rounded,
                          title: 'Choose your departure',
                          subtitle: 'Pick the date and time that works for you.',
                        ),
                        _WelcomeFeature(
                          icon: Icons.event_available_rounded,
                          title: 'See your arrival',
                          subtitle: 'Get an instant arrival-time estimate.',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => _startPlanning(context),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text('Plan a journey'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Simple planning. Smoother travels.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeFeature extends StatelessWidget {
  const _WelcomeFeature({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colors.primaryContainer,
        foregroundColor: colors.onPrimaryContainer,
        child: Icon(icon),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
