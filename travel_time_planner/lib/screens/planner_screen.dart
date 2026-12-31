import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/trip_plan.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _originController = TextEditingController();
  final _destinationController = TextEditingController();
  final _hoursController = TextEditingController(text: '1');
  final _minutesController = TextEditingController(text: '30');

  DateTime _departure = DateTime.now();
  TripPlan? _plan;

  @override
  void dispose() {
    _originController.dispose();
    _destinationController.dispose();
    _hoursController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  Future<void> _chooseDeparture() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _departure,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_departure),
    );
    if (time == null || !mounted) return;

    setState(() {
      _departure = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
      _plan = null;
    });
  }

  void _planTrip() {
    if (!_formKey.currentState!.validate()) return;

    final duration = Duration(
      hours: int.parse(_hoursController.text),
      minutes: int.parse(_minutesController.text),
    );
    if (duration == Duration.zero) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a travel time greater than zero.')),
      );
      return;
    }

    setState(() {
      _plan = TripPlan(
        origin: _originController.text.trim(),
        destination: _destinationController.text.trim(),
        departure: _departure,
        duration: duration,
      );
    });
  }

  String? _requiredText(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required.';
    return null;
  }

  String? _validHours(String? value) {
    final hours = int.tryParse(value ?? '');
    if (hours == null || hours < 0) return 'Enter 0 or more hours.';
    return null;
  }

  String? _validMinutes(String? value) {
    final minutes = int.tryParse(value ?? '');
    if (minutes == null || minutes < 0 || minutes > 59) {
      return 'Enter 0 to 59 minutes.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Travel time planner'),
        centerTitle: false,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              'Make every minute count.',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Plan your departure and see when you will arrive.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _originController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Starting point',
                      prefixIcon: Icon(Icons.trip_origin),
                    ),
                    validator: _requiredText,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _destinationController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Destination',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: _requiredText,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Travel time',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _hoursController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Hours',
                            suffixText: 'hr',
                          ),
                          validator: _validHours,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _minutesController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Minutes',
                            suffixText: 'min',
                          ),
                          validator: _validMinutes,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: _chooseDeparture,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(
                      'Depart ${localizations.formatMediumDate(_departure)}'
                      ' at ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(_departure))}',
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      alignment: Alignment.centerLeft,
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _planTrip,
                    icon: const Icon(Icons.near_me_outlined),
                    label: const Text('Plan my trip'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(54),
                    ),
                  ),
                ],
              ),
            ),
            if (_plan case final plan?) ...[
              const SizedBox(height: 24),
              _TripSummary(plan: plan),
            ],
          ],
        ),
      ),
    );
  }
}

class _TripSummary extends StatelessWidget {
  const _TripSummary({required this.plan});

  final TripPlan plan;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);

    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your trip is planned',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            Text('${plan.origin} to ${plan.destination}'),
            const SizedBox(height: 16),
            Text(
              'Arrive ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(plan.arrival))}',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            Text(localizations.formatMediumDate(plan.arrival)),
          ],
        ),
      ),
    );
  }
}
