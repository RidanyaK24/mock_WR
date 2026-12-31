import 'package:material_ui/material_ui.dart';

import '../models/travel_trip.dart';
import '../providers/trip_store.dart';
import '../utils/form_validators.dart';

class TripCreationScreen extends StatefulWidget {
  const TripCreationScreen({
    super.key,
    this.initialDestination,
    required this.onTripCreated,
  });

  final String? initialDestination;
  final VoidCallback onTripCreated;

  @override
  State<TripCreationScreen> createState() => _TripCreationScreenState();
}

class _TripCreationScreenState extends State<TripCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _originController = TextEditingController();
  late final _destinationController = TextEditingController(
    text: widget.initialDestination,
  );
  late DateTime _departureDate = _dateOnly(
    DateTime.now().add(const Duration(days: 1)),
  );
  late DateTime _returnDate = _departureDate.add(const Duration(days: 3));

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  @override
  void dispose() {
    _nameController.dispose();
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _chooseDepartureDate() async {
    final today = _dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _departureDate.isBefore(today) ? today : _departureDate,
      firstDate: today,
      lastDate: today.add(const Duration(days: 3649)),
    );
    if (selected == null || !mounted) return;

    final departure = _dateOnly(selected);
    setState(() {
      _departureDate = departure;
      if (!_returnDate.isAfter(departure)) {
        _returnDate = departure.add(const Duration(days: 1));
      }
    });
  }

  Future<void> _chooseReturnDate() async {
    final firstReturnDate = _departureDate.add(const Duration(days: 1));
    final selected = await showDatePicker(
      context: context,
      initialDate: _returnDate.isBefore(firstReturnDate)
          ? firstReturnDate
          : _returnDate,
      firstDate: firstReturnDate,
      lastDate: _dateOnly(DateTime.now()).add(const Duration(days: 3650)),
    );
    if (selected == null || !mounted) return;

    setState(() => _returnDate = _dateOnly(selected));
  }

  void _createTrip() {
    if (!_formKey.currentState!.validate()) return;
    if (!_returnDate.isAfter(_departureDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Return date must be after departure.')),
      );
      return;
    }

    final departureAt = DateTime(
      _departureDate.year,
      _departureDate.month,
      _departureDate.day,
      9,
    );
    TripStoreScope.of(context).addTrip(
      TravelTrip(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        origin: _originController.text.trim(),
        destination: _destinationController.text.trim(),
        departureAt: departureAt,
        arrivalAt: departureAt.add(const Duration(hours: 2)),
        returnDate: _returnDate,
      ),
    );
    widget.onTripCreated();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Text('Plan a trip', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'Add the essentials now. You can refine the timing next.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('trip-name-field'),
                  controller: _nameController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Trip name',
                    hintText: 'e.g. Summer in Kyoto',
                    prefixIcon: Icon(Icons.edit_location_alt_outlined),
                  ),
                  validator: (value) =>
                      FormValidators.requiredField(value, 'Trip name'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('trip-origin-field'),
                  controller: _originController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Starting location',
                    prefixIcon: Icon(Icons.trip_origin_rounded),
                  ),
                  validator: (value) =>
                      FormValidators.requiredField(value, 'Starting location'),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('trip-destination-field'),
                  controller: _destinationController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Destination',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) =>
                      FormValidators.requiredField(value, 'Destination'),
                ),
                const SizedBox(height: 22),
                _DatePickerField(
                  key: const Key('trip-departure-date'),
                  label: 'Departure date',
                  formattedDate: localizations.formatMediumDate(_departureDate),
                  icon: Icons.flight_takeoff_rounded,
                  onPressed: _chooseDepartureDate,
                ),
                const SizedBox(height: 12),
                _DatePickerField(
                  key: const Key('trip-return-date'),
                  label: 'Return date',
                  formattedDate: localizations.formatMediumDate(_returnDate),
                  icon: Icons.event_repeat_rounded,
                  onPressed: _chooseReturnDate,
                ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  key: const Key('create-trip-button'),
                  onPressed: _createTrip,
                  icon: const Icon(Icons.add_road_rounded),
                  label: const Text('Create trip'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    super.key,
    required this.label,
    required this.formattedDate,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final String formattedDate;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(62),
        padding: const EdgeInsets.symmetric(horizontal: 16),
      ),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formattedDate,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const Icon(Icons.calendar_month_outlined),
        ],
      ),
    );
  }
}
