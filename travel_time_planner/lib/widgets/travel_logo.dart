import 'package:material_ui/material_ui.dart';

class TravelLogo extends StatelessWidget {
  const TravelLogo({
    super.key,
    required this.size,
    required this.foregroundColor,
    required this.backgroundColor,
  });

  final double size;
  final Color foregroundColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: backgroundColor,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.32),
              ),
            ),
          ),
          Container(
            width: size * 0.74,
            height: size * 0.74,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: Icon(
              Icons.flight_takeoff_rounded,
              color: foregroundColor,
              size: size * 0.4,
            ),
          ),
          Positioned(
            top: size * 0.08,
            right: size * 0.04,
            child: Container(
              width: size * 0.25,
              height: size * 0.25,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFFFC45B),
              ),
              child: Icon(
                Icons.location_on_rounded,
                color: const Color(0xFF173F3B),
                size: size * 0.15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
