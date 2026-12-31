import 'package:material_ui/material_ui.dart';

class Destination {
  const Destination({
    required this.city,
    required this.country,
    required this.icon,
  });

  final String city;
  final String country;
  final IconData icon;
}
