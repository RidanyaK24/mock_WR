import 'package:material_ui/material_ui.dart';

import '../widgets/travel_logo.dart';
import '../widgets/travel_scene_illustration.dart';
import 'planner_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _startPlanning(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const PlannerScreen()),
    );
  }

  Future<void> _showLoginNotice(BuildContext context) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.lock_outline_rounded),
        title: const Text('Login is coming soon'),
        content: const Text(
          'Account access is not available in this preview. '
          'You can start planning without an account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 820;
            final padding = EdgeInsets.symmetric(
              horizontal: isWide ? 36 : 22,
              vertical: isWide ? 28 : 20,
            );

            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: padding,
                      child: isWide
                          ? Row(
                              children: [
                                const Expanded(
                                  flex: 11,
                                  child: TravelSceneIllustration(),
                                ),
                                const SizedBox(width: 64),
                                Expanded(
                                  flex: 9,
                                  child: _WelcomeContent(
                                    centered: false,
                                    onGetStarted: () => _startPlanning(context),
                                    onLogin: () => _showLoginNotice(context),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const TravelSceneIllustration(),
                                const SizedBox(height: 26),
                                _WelcomeContent(
                                  centered: true,
                                  onGetStarted: () => _startPlanning(context),
                                  onLogin: () => _showLoginNotice(context),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WelcomeContent extends StatelessWidget {
  const _WelcomeContent({
    required this.centered,
    required this.onGetStarted,
    required this.onLogin,
  });

  final bool centered;
  final VoidCallback onGetStarted;
  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textAlignment = centered ? TextAlign.center : TextAlign.start;
    final crossAxisAlignment = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        Row(
          mainAxisAlignment: centered
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            TravelLogo(
              size: 44,
              foregroundColor: colors.primary,
              backgroundColor: colors.primaryContainer,
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                'TRAVEL TIME PLANNER',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                  letterSpacing: 1.1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Text(
          'Every trip,\nright on time.',
          textAlign: textAlignment,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontSize: centered ? 38 : 46,
            height: 1.08,
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Make the most of every journey. Choose your route and departure, '
          'then get a clear arrival-time estimate before you go.',
          textAlign: textAlignment,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('get-started-button'),
                onPressed: onGetStarted,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('Get Started'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('login-button'),
                onPressed: onLogin,
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text('Login'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          'Plan locally. Travel confidently.',
          textAlign: textAlignment,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
