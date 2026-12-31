import 'package:material_ui/material_ui.dart';

class TravelSceneIllustration extends StatelessWidget {
  const TravelSceneIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 1.24,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _TravelScenePainter(colors)),
                ),
                Positioned(
                  left: constraints.maxWidth * 0.13,
                  top: constraints.maxHeight * 0.55,
                  child: _IllustrationBadge(
                    icon: Icons.luggage_rounded,
                    color: colors.primary,
                  ),
                ),
                Positioned(
                  right: constraints.maxWidth * 0.16,
                  top: constraints.maxHeight * 0.18,
                  child: _IllustrationBadge(
                    icon: Icons.flight_rounded,
                    color: colors.secondary,
                  ),
                ),
                Positioned(
                  right: constraints.maxWidth * 0.16,
                  top: constraints.maxHeight * 0.36,
                  child: _IllustrationBadge(
                    icon: Icons.location_on_rounded,
                    color: colors.tertiary,
                  ),
                ),
                Positioned(
                  right: 16,
                  bottom: 14,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: colors.shadow.withValues(alpha: 0.1),
                          blurRadius: 18,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.explore_rounded,
                            color: colors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'Your next stop',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _IllustrationBadge extends StatelessWidget {
  const _IllustrationBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _TravelScenePainter extends CustomPainter {
  const _TravelScenePainter(this.colors);

  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = colors.surfaceContainerLow,
    );
    canvas.drawCircle(
      Offset(width * 0.78, height * 0.22),
      height * 0.095,
      Paint()..color = const Color(0xFFFFC45B),
    );

    final cloudPaint = Paint()..color = colors.surface.withValues(alpha: 0.9);
    _drawCloud(
      canvas,
      Offset(width * 0.25, height * 0.25),
      height * 0.055,
      cloudPaint,
    );
    _drawCloud(
      canvas,
      Offset(width * 0.55, height * 0.16),
      height * 0.04,
      cloudPaint,
    );

    final distantHills = Path()
      ..moveTo(0, height * 0.67)
      ..lineTo(width * 0.25, height * 0.36)
      ..lineTo(width * 0.43, height * 0.61)
      ..lineTo(width * 0.64, height * 0.31)
      ..lineTo(width * 0.88, height * 0.64)
      ..lineTo(width, height * 0.51)
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
    canvas.drawPath(
      distantHills,
      Paint()..color = colors.primaryContainer.withValues(alpha: 0.8),
    );

    final middleHill = Path()
      ..moveTo(0, height * 0.68)
      ..quadraticBezierTo(
        width * 0.25,
        height * 0.51,
        width * 0.49,
        height * 0.7,
      )
      ..quadraticBezierTo(width * 0.76, height * 0.86, width, height * 0.6)
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
    canvas.drawPath(
      middleHill,
      Paint()..color = colors.secondaryContainer.withValues(alpha: 0.92),
    );

    final foregroundHill = Path()
      ..moveTo(0, height * 0.84)
      ..quadraticBezierTo(
        width * 0.24,
        height * 0.68,
        width * 0.47,
        height * 0.82,
      )
      ..quadraticBezierTo(width * 0.75, height * 0.98, width, height * 0.75)
      ..lineTo(width, height)
      ..lineTo(0, height)
      ..close();
    canvas.drawPath(
      foregroundHill,
      Paint()..color = colors.primary.withValues(alpha: 0.72),
    );

    final route = Path()
      ..moveTo(width * 0.36, height * 1.04)
      ..cubicTo(
        width * 0.32,
        height * 0.86,
        width * 0.72,
        height * 0.85,
        width * 0.56,
        height * 0.68,
      )
      ..cubicTo(
        width * 0.45,
        height * 0.55,
        width * 0.61,
        height * 0.48,
        width * 0.74,
        height * 0.42,
      );
    canvas.drawPath(
      route,
      Paint()
        ..color = colors.surface.withValues(alpha: 0.92)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round,
    );
    final routeDots = Paint()..color = const Color(0xFFFFC45B);
    for (final metric in route.computeMetrics()) {
      for (var distance = 0.0; distance < metric.length; distance += 18) {
        canvas.drawCircle(
          metric.getTangentForOffset(distance)!.position,
          2.5,
          routeDots,
        );
      }
    }
  }

  void _drawCloud(Canvas canvas, Offset center, double radius, Paint paint) {
    canvas
      ..drawCircle(
        center.translate(-radius * 0.8, radius * 0.25),
        radius * 0.7,
        paint,
      )
      ..drawCircle(center.translate(0, -radius * 0.15), radius, paint)
      ..drawCircle(
        center.translate(radius * 0.85, radius * 0.25),
        radius * 0.7,
        paint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center.translate(0, radius * 0.42),
            width: radius * 2.2,
            height: radius * 0.9,
          ),
          Radius.circular(radius),
        ),
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant _TravelScenePainter oldDelegate) {
    return oldDelegate.colors != colors;
  }
}
