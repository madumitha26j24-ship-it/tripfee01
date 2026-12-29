import 'package:material_ui/material_ui.dart';

import '../core/cost_estimator.dart';
import '../core/formatters.dart';
import '../models/office_visit.dart';
import '../models/trip_template.dart';
import '../state/tripfee_controller.dart';
import 'mode_comparison_screen.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    super.key,
    required this.controller,
    required this.onVisitSaved,
  });

  final TripfeeController controller;
  final VoidCallback onVisitSaved;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final TextEditingController _distanceController;
  late final TextEditingController _rateController;
  late final TextEditingController _daysController;
  late final TextEditingController _mealController;
  late final TextEditingController _nightsController;
  late final TextEditingController _hotelController;
  late final TextEditingController _parkingController;
  late final TextEditingController _miscController;
  late final TextEditingController _taxController;
  late final TextEditingController _travelersController;
  bool _isRoundTrip = true;
  TransportMode _selectedMode = TransportMode.car;

  @override
  void initState() {
    super.initState();
    final settings = widget.controller.settings;
    _distanceController = TextEditingController(text: '120');
    _rateController = TextEditingController(
      text: settings.ratePerKm.toStringAsFixed(0),
    );
    _daysController = TextEditingController(text: '1');
    _mealController = TextEditingController(
      text: settings.dailyMealAllowance.toStringAsFixed(0),
    );
    _nightsController = TextEditingController(text: '0');
    _hotelController = TextEditingController(text: '0');
    _parkingController = TextEditingController(
      text: settings.defaultParkingRate.toStringAsFixed(0),
    );
    _miscController = TextEditingController(text: '0');
    _taxController = TextEditingController(
      text: settings.defaultTaxRatePercent.toStringAsFixed(0),
    );
    _travelersController = TextEditingController(text: '1');
    _isRoundTrip = settings.autoRoundTrip;
  }

  @override
  void dispose() {
    _distanceController.dispose();
    _rateController.dispose();
    _daysController.dispose();
    _mealController.dispose();
    _nightsController.dispose();
    _hotelController.dispose();
    _parkingController.dispose();
    _miscController.dispose();
    _taxController.dispose();
    _travelersController.dispose();
    super.dispose();
  }

  double _parseDouble(TextEditingController c) =>
      double.tryParse(c.text.trim()) ?? 0.0;

  int _parseInt(TextEditingController c, {int fallback = 0}) =>
      int.tryParse(c.text.trim()) ?? fallback;

  TripCostEstimate _computeEstimate() {
    return CostEstimator.calculate(
      oneWayDistanceKm: _parseDouble(_distanceController),
      isRoundTrip: _isRoundTrip,
      ratePerKm: _parseDouble(_rateController),
      days: _parseInt(_daysController, fallback: 1),
      dailyMealAllowance: _parseDouble(_mealController),
      nights: _parseInt(_nightsController),
      hotelRatePerNight: _parseDouble(_hotelController),
      parkingAndTolls: _parseDouble(_parkingController),
      miscBuffer: _parseDouble(_miscController),
      taxRatePercent: _parseDouble(_taxController),
      travelers: _parseInt(_travelersController, fallback: 1),
    );
  }

  void _applyTemplate(TripTemplate template) {
    setState(() {
      _distanceController.text = template.oneWayDistanceKm.toStringAsFixed(0);
      _isRoundTrip = template.isRoundTrip;
      _daysController.text = '${template.days}';
      _nightsController.text = '${template.nights}';
      _hotelController.text = template.hotelRatePerNight.toStringAsFixed(0);
      _parkingController.text = template.parkingAndTolls.toStringAsFixed(0);
      _miscController.text = template.miscBuffer.toStringAsFixed(0);
      _selectedMode = template.transportMode;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Applied template "${template.name}".')),
    );
  }

  Future<void> _saveAsTemplate() async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _SaveTemplateDialog(),
    );

    if (name != null && mounted) {
      await widget.controller.addTemplate(
        TripTemplate(
          id: '',
          name: name,
          oneWayDistanceKm: _parseDouble(_distanceController),
          isRoundTrip: _isRoundTrip,
          days: _parseInt(_daysController, fallback: 1),
          nights: _parseInt(_nightsController),
          hotelRatePerNight: _parseDouble(_hotelController),
          parkingAndTolls: _parseDouble(_parkingController),
          miscBuffer: _parseDouble(_miscController),
          transportMode: _selectedMode,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved template "$name".')),
        );
      }
    }
  }

  void _applyDefaults() {
    final settings = widget.controller.settings;
    setState(() {
      _rateController.text = settings.ratePerKm.toStringAsFixed(0);
      _mealController.text = settings.dailyMealAllowance.toStringAsFixed(0);
      _parkingController.text = settings.defaultParkingRate.toStringAsFixed(0);
      _taxController.text = settings.defaultTaxRatePercent.toStringAsFixed(0);
      _isRoundTrip = settings.autoRoundTrip;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Loaded default rates from Settings.')),
    );
  }

  void _resetAll() {
    final settings = widget.controller.settings;
    setState(() {
      _distanceController.text = '0';
      _rateController.text = settings.ratePerKm.toStringAsFixed(0);
      _daysController.text = '1';
      _mealController.text = settings.dailyMealAllowance.toStringAsFixed(0);
      _nightsController.text = '0';
      _hotelController.text = '0';
      _parkingController.text = '0';
      _miscController.text = '0';
      _taxController.text = '0';
      _travelersController.text = '1';
      _isRoundTrip = true;
      _selectedMode = TransportMode.car;
    });
  }

  Future<void> _openModeComparison(TripCostEstimate currentEstimate) async {
    final options = CostEstimator.compareModes(
      oneWayDistanceKm: _parseDouble(_distanceController),
      isRoundTrip: _isRoundTrip,
      baseRatePerKm: _parseDouble(_rateController),
      days: _parseInt(_daysController, fallback: 1),
      dailyMealAllowance: _parseDouble(_mealController),
      nights: _parseInt(_nightsController),
      hotelRatePerNight: _parseDouble(_hotelController),
      parkingAndTolls: _parseDouble(_parkingController),
      miscBuffer: _parseDouble(_miscController),
      taxRatePercent: _parseDouble(_taxController),
      travelers: _parseInt(_travelersController, fallback: 1),
    );
    final selected = await Navigator.of(context).push<TransportMode>(
      MaterialPageRoute<TransportMode>(
        builder: (_) => ModeComparisonScreen(
          options: options,
          currency: widget.controller.settings.currency,
          distanceKm: currentEstimate.effectiveDistanceKm,
          distanceUnit: widget.controller.settings.distanceUnit,
        ),
      ),
    );
    if (selected != null && mounted) {
      final multiplier =
          CostEstimator.defaultModeRateMultipliers[selected] ?? 1.0;
      final base = widget.controller.settings.ratePerKm;
      setState(() {
        _selectedMode = selected;
        _rateController.text = (base * multiplier).toStringAsFixed(1);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Applied ${selected.label} estimate rate.')),
      );
    }
  }

  Future<void> _saveAsVisit(TripCostEstimate estimate) async {
    final result = await showDialog<_SaveVisitResult>(
      context: context,
      builder: (_) => const _SaveEstimateDialog(),
    );

    if (result != null && mounted) {
      final symbol = widget.controller.settings.currency.symbol;
      await widget.controller.addVisit(
        OfficeVisit(
          id: '',
          officeName: result.officeName,
          city: result.city,
          visitDate: DateTime.now(),
          purpose: result.purpose,
          estimatedBudget: estimate.totalEstimatedCost,
          distanceKm: estimate.effectiveDistanceKm,
          transportMode: _selectedMode,
          status: VisitStatus.planned,
          notes: estimate.toNotesSummary(symbol),
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Saved estimated trip to Office Visits.'),
          ),
        );
        widget.onVisitSaved();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currency = widget.controller.settings.currency;
    final estimate = _computeEstimate();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          color: scheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Estimated Visit Cost',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.currency(estimate.totalEstimatedCost, currency),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${Formatters.distance(estimate.effectiveDistanceKm)} total · '
                  '${Formatters.currency(estimate.costPerDay, currency)} / day'
                  '${estimate.travelers > 1 ? ' · ${Formatters.currency(estimate.costPerTraveler, currency)} / person' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _saveAsVisit(estimate),
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: const Text('Save as Office Visit'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () => _openModeComparison(estimate),
                      icon: const Icon(Icons.compare_arrows_outlined),
                      label: const Text('Compare'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Trip Templates',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton.icon(
              onPressed: _saveAsTemplate,
              icon: const Icon(Icons.bookmark_add_outlined, size: 16),
              label: const Text('Save Preset'),
            ),
          ],
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: widget.controller.templates.map((template) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InputChip(
                  avatar: Icon(template.transportMode.icon, size: 16),
                  label: Text(template.name),
                  onPressed: () => _applyTemplate(template),
                  onDeleted: template.isBuiltIn
                      ? null
                      : () => widget.controller.deleteTemplate(template.id),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Trip Inputs',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: _applyDefaults,
                          child: const Text('Defaults'),
                        ),
                        TextButton(
                          onPressed: _resetAll,
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        controller: _distanceController,
                        label: 'One-way km',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        controller: _rateController,
                        label: 'Rate / km (${currency.symbol})',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Round trip'),
                  subtitle: const Text('Double distance for return travel'),
                  value: _isRoundTrip,
                  onChanged: (value) => setState(() => _isRoundTrip = value),
                ),
                const Divider(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        controller: _daysController,
                        label: 'Trip Days',
                        decimal: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        controller: _mealController,
                        label: 'Meals / day (${currency.symbol})',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        controller: _nightsController,
                        label: 'Hotel Nights',
                        decimal: false,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        controller: _hotelController,
                        label: 'Rate / night (${currency.symbol})',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        controller: _parkingController,
                        label: 'Parking & Tolls (${currency.symbol})',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        controller: _miscController,
                        label: 'Misc Buffer (${currency.symbol})',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        controller: _taxController,
                        label: 'Tax / GST (%)',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        controller: _travelersController,
                        label: 'Travelers',
                        decimal: false,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Cost Breakdown',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                _BreakdownRow(
                  icon: Icons.directions_car_outlined,
                  label:
                      'Travel (${Formatters.distance(estimate.effectiveDistanceKm)})',
                  value: Formatters.currency(estimate.travelCost, currency),
                ),
                _BreakdownRow(
                  icon: Icons.restaurant_outlined,
                  label: 'Meals (${estimate.days} day${estimate.days == 1 ? '' : 's'})',
                  value: Formatters.currency(estimate.mealCost, currency),
                ),
                _BreakdownRow(
                  icon: Icons.hotel_outlined,
                  label: 'Lodging',
                  value: Formatters.currency(estimate.lodgingCost, currency),
                ),
                _BreakdownRow(
                  icon: Icons.local_parking_outlined,
                  label: 'Parking & Tolls',
                  value: Formatters.currency(estimate.parkingAndTolls, currency),
                ),
                _BreakdownRow(
                  icon: Icons.receipt_long_outlined,
                  label: 'Miscellaneous',
                  value: Formatters.currency(estimate.miscBuffer, currency),
                ),
                if (estimate.taxAmount > 0)
                  _BreakdownRow(
                    icon: Icons.percent_outlined,
                    label:
                        'Tax / GST (${estimate.taxRatePercent.toStringAsFixed(1)}%)',
                    value: Formatters.currency(estimate.taxAmount, currency),
                  ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Estimate',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      Formatters.currency(estimate.totalEstimatedCost, currency),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    bool decimal = true,
  }) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(labelText: label),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SaveTemplateDialog extends StatefulWidget {
  const _SaveTemplateDialog();

  @override
  State<_SaveTemplateDialog> createState() => _SaveTemplateDialogState();
}

class _SaveTemplateDialogState extends State<_SaveTemplateDialog> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save Trip Template'),
      content: TextField(
        controller: _nameController,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Template Name',
          hintText: 'e.g. Monthly Audit Trip',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final trimmed = _nameController.text.trim();
            if (trimmed.isNotEmpty) {
              Navigator.of(context).pop(trimmed);
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _SaveVisitResult {
  const _SaveVisitResult({
    required this.officeName,
    required this.city,
    required this.purpose,
  });

  final String officeName;
  final String city;
  final String purpose;
}

class _SaveEstimateDialog extends StatefulWidget {
  const _SaveEstimateDialog();

  @override
  State<_SaveEstimateDialog> createState() => _SaveEstimateDialogState();
}

class _SaveEstimateDialogState extends State<_SaveEstimateDialog> {
  final _formKey = GlobalKey<FormState>();
  final _officeController = TextEditingController();
  final _cityController = TextEditingController();
  final _purposeController = TextEditingController();

  @override
  void dispose() {
    _officeController.dispose();
    _cityController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Save Estimate as Visit'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _officeController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Office Name *',
                  hintText: 'e.g. Pune Client Site',
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                    ? 'Enter an office name'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cityController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'City *',
                  hintText: 'e.g. Pune',
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                    ? 'Enter a city'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _purposeController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Purpose (optional)',
                  hintText: 'e.g. Monthly office sync',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop(
                _SaveVisitResult(
                  officeName: _officeController.text.trim(),
                  city: _cityController.text.trim(),
                  purpose: _purposeController.text.trim(),
                ),
              );
            }
          },
          child: const Text('Save Visit'),
        ),
      ],
    );
  }
}
