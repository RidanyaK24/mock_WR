import 'package:material_ui/material_ui.dart';

import '../models/travel_trip.dart';
import '../models/transport_mode.dart';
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
  late DateTime _departureAt = _defaultDeparture();
  late DateTime _arrivalAt = _departureAt.add(const Duration(hours: 2));
  late DateTime _returnDate = _dateOnly(
    _departureAt.add(const Duration(days: 3)),
  );
  TransportMode _transportMode = TransportMode.flight;

  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  DateTime _defaultDeparture() {
    final today = DateTime.now();
    return DateTime(today.year, today.month, today.day + 1, 9);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _originController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  DateTime get _minimumReturnDate {
    final dayAfterDeparture = _dateOnly(_departureAt)
        .add(const Duration(days: 1));
    final arrivalDate = _dateOnly(_arrivalAt);
    return arrivalDate.isAfter(dayAfterDeparture)
        ? arrivalDate
        : dayAfterDeparture;
  }

  Future<void> _chooseDepartureDateTime() async {
    final today = _dateOnly(DateTime.now());
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _dateOnly(_departureAt).isBefore(today)
          ? today
          : _dateOnly(_departureAt),
      firstDate: today,
      lastDate: today.add(const Duration(days: 3649)),
    );
    if (selectedDate == null || !mounted) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_departureAt),
    );
    if (selectedTime == null || !mounted) return;

    final departure = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
    if (!departure.isAfter(DateTime.now())) {
      _showDateError('Departure must be in the future.');
      return;
    }

    setState(() {
      _departureAt = departure;
      if (!_arrivalAt.isAfter(departure)) {
        _arrivalAt = departure.add(const Duration(hours: 2));
      }
      if (_returnDate.isBefore(_minimumReturnDate)) {
        _returnDate = _minimumReturnDate;
      }
    });
  }

  Future<void> _chooseArrivalDateTime() async {
    final firstArrivalDate = _dateOnly(_departureAt);
    final lastArrivalDate = _dateOnly(
      DateTime.now().add(const Duration(days: 3649)),
    );
    final currentArrivalDate = _dateOnly(_arrivalAt);
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: currentArrivalDate.isBefore(firstArrivalDate)
          ? firstArrivalDate
          : currentArrivalDate,
      firstDate: firstArrivalDate,
      lastDate: lastArrivalDate,
    );
    if (selectedDate == null || !mounted) return;

    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_arrivalAt),
    );
    if (selectedTime == null || !mounted) return;

    final arrival = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );
    if (!arrival.isAfter(_departureAt)) {
      _showDateError('Arrival must be after departure.');
      return;
    }

    setState(() {
      _arrivalAt = arrival;
      if (_returnDate.isBefore(_minimumReturnDate)) {
        _returnDate = _minimumReturnDate;
      }
    });
  }

  Future<void> _chooseReturnDate() async {
    final firstReturnDate = _minimumReturnDate;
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

  void _showDateError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _createTrip() {
    if (!_formKey.currentState!.validate()) return;
    if (!_departureAt.isAfter(DateTime.now())) {
      _showDateError('Departure must be in the future.');
      return;
    }
    if (!_arrivalAt.isAfter(_departureAt)) {
      _showDateError('Arrival must be after departure.');
      return;
    }
    if (_returnDate.isBefore(_dateOnly(_arrivalAt))) {
      _showDateError('Return date cannot be before arrival.');
      return;
    }

    TripStoreScope.of(context).addTrip(
      TravelTrip(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        origin: _originController.text.trim(),
        destination: _destinationController.text.trim(),
        departureAt: _departureAt,
        arrivalAt: _arrivalAt,
        returnDate: _returnDate,
        transportMode: _transportMode,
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
            'Choose your route and the times you want to travel.',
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
                  label: 'Departure',
                  formattedDate:
                      '${localizations.formatMediumDate(_departureAt)} '
                      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(_departureAt))}',
                  icon: Icons.flight_takeoff_rounded,
                  onPressed: _chooseDepartureDateTime,
                ),
                const SizedBox(height: 12),
                _DatePickerField(
                  key: const Key('trip-arrival-date'),
                  label: 'Arrival',
                  formattedDate:
                      '${localizations.formatMediumDate(_arrivalAt)} '
                      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(_arrivalAt))}',
                  icon: Icons.flight_land_rounded,
                  onPressed: _chooseArrivalDateTime,
                ),
                const SizedBox(height: 12),
                Card(
                  key: const Key('trip-duration-summary'),
                  color: colors.primaryContainer,
                  child: ListTile(
                    leading: Icon(
                      Icons.schedule_rounded,
                      color: colors.onPrimaryContainer,
                    ),
                    title: Text(
                      'Travel duration',
                      style: TextStyle(color: colors.onPrimaryContainer),
                    ),
                    subtitle: Text(
                      TravelTrip.formatDuration(
                        _arrivalAt.difference(_departureAt),
                      ),
                      style: TextStyle(color: colors.onPrimaryContainer),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Transportation', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: TransportMode.values.map((mode) {
                    return ChoiceChip(
                      key: Key('transport-mode-${mode.name}'),
                      avatar: Icon(_transportIcon(mode), size: 18),
                      label: Text(mode.label),
                      selected: _transportMode == mode,
                      onSelected: (_) => setState(() {
                        _transportMode = mode;
                      }),
                      showCheckmark: false,
                    );
                  }).toList(),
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

IconData _transportIcon(TransportMode mode) => switch (mode) {
  TransportMode.bus => Icons.directions_bus_rounded,
  TransportMode.train => Icons.train_rounded,
  TransportMode.flight => Icons.flight_rounded,
  TransportMode.car => Icons.directions_car_rounded,
  TransportMode.bike => Icons.pedal_bike_rounded,
};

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
