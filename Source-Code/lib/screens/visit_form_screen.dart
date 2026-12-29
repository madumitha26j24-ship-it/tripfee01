import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/office_location.dart';
import '../models/office_visit.dart';
import '../state/tripfee_controller.dart';

class VisitFormScreen extends StatefulWidget {
  const VisitFormScreen({
    super.key,
    required this.controller,
    this.existingVisit,
    this.initialOffice,
  });

  final TripfeeController controller;
  final OfficeVisit? existingVisit;
  final OfficeLocation? initialOffice;

  bool get isEditing => existingVisit != null;

  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _officeController;
  late final TextEditingController _cityController;
  late final TextEditingController _purposeController;
  late final TextEditingController _budgetController;
  late final TextEditingController _distanceController;
  late final TextEditingController _notesController;

  late DateTime _visitDate;
  late TransportMode _transportMode;
  late VisitStatus _status;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final visit = widget.existingVisit;
    final office = widget.initialOffice;
    _officeController = TextEditingController(
      text: visit?.officeName ?? office?.name ?? '',
    );
    _cityController = TextEditingController(
      text: visit?.city ?? office?.city ?? '',
    );
    _purposeController = TextEditingController(text: visit?.purpose ?? '');
    _budgetController = TextEditingController(
      text: visit != null ? visit.estimatedBudget.toStringAsFixed(0) : '',
    );
    final initialDistance = visit?.distanceKm ?? office?.defaultDistanceKm ?? 0;
    _distanceController = TextEditingController(
      text: initialDistance > 0 ? initialDistance.toStringAsFixed(0) : '',
    );
    _notesController = TextEditingController(
      text: visit?.notes ?? office?.notes ?? '',
    );
    _visitDate = visit?.visitDate ?? DateTime.now();
    _transportMode =
        visit?.transportMode ??
        office?.defaultTransportMode ??
        TransportMode.car;
    _status = visit?.status ?? VisitStatus.planned;
  }

  @override
  void dispose() {
    _officeController.dispose();
    _cityController.dispose();
    _purposeController.dispose();
    _budgetController.dispose();
    _distanceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _visitDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _visitDate = picked);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final budget = double.tryParse(_budgetController.text.trim()) ?? 0.0;
    final distance = double.tryParse(_distanceController.text.trim()) ?? 0.0;

    if (widget.isEditing) {
      final updated = widget.existingVisit!.copyWith(
        officeName: _officeController.text.trim(),
        city: _cityController.text.trim(),
        visitDate: _visitDate,
        purpose: _purposeController.text.trim(),
        estimatedBudget: budget,
        distanceKm: distance,
        transportMode: _transportMode,
        status: _status,
        notes: _notesController.text.trim(),
      );
      await widget.controller.updateVisit(updated);
      if (mounted) Navigator.of(context).pop(updated);
    } else {
      final created = await widget.controller.addVisit(
        OfficeVisit(
          id: '',
          officeName: _officeController.text.trim(),
          city: _cityController.text.trim(),
          visitDate: _visitDate,
          purpose: _purposeController.text.trim(),
          estimatedBudget: budget,
          distanceKm: distance,
          transportMode: _transportMode,
          status: _status,
          notes: _notesController.text.trim(),
        ),
      );
      if (mounted) Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencySymbol = widget.controller.settings.currency.symbol;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Office Visit' : 'New Office Visit'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _officeController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Office Name *',
                hintText: 'e.g. Mumbai Regional Office',
                prefixIcon: Icon(Icons.business_outlined),
              ),
              validator: (value) =>
                  (value == null || value.trim().isEmpty)
                  ? 'Enter an office name'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _cityController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'City / Location *',
                hintText: 'e.g. Mumbai',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (value) =>
                  (value == null || value.trim().isEmpty)
                  ? 'Enter a city or location'
                  : null,
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Visit Date',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                child: Text(Formatters.compactDate(_visitDate)),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _purposeController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Purpose',
                hintText: 'e.g. Client review & site audit',
                prefixIcon: Icon(Icons.assignment_outlined),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _budgetController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Budget ($currencySymbol) *',
                      hintText: '5000',
                    ),
                    validator: (value) {
                      final parsed = double.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed < 0) {
                        return 'Enter valid budget';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _distanceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Distance (km)',
                      hintText: '120',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) return null;
                      final parsed = double.tryParse(value.trim());
                      if (parsed == null || parsed < 0) {
                        return 'Invalid distance';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<TransportMode>(
              initialValue: _transportMode,
              decoration: const InputDecoration(
                labelText: 'Transport Mode',
                prefixIcon: Icon(Icons.commute_outlined),
              ),
              items: TransportMode.values
                  .map(
                    (mode) => DropdownMenuItem(
                      value: mode,
                      child: Text(mode.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _transportMode = value);
                }
              },
            ),
            const SizedBox(height: 14),
            SegmentedButton<VisitStatus>(
              segments: const [
                ButtonSegment(
                  value: VisitStatus.planned,
                  label: Text('Planned'),
                  icon: Icon(Icons.schedule_outlined),
                ),
                ButtonSegment(
                  value: VisitStatus.completed,
                  label: Text('Completed'),
                  icon: Icon(Icons.check_circle_outline),
                ),
              ],
              selected: {_status},
              onSelectionChanged: (selection) {
                setState(() => _status = selection.first);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText: 'Hotel details, meeting timings, or claim notes',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: const Icon(Icons.save_outlined),
              label: Text(widget.isEditing ? 'Save Changes' : 'Create Visit'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
