import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/office_location.dart';
import '../models/office_visit.dart';
import '../state/tripfee_controller.dart';
import 'visit_form_screen.dart';

class OfficesScreen extends StatefulWidget {
  const OfficesScreen({super.key, required this.controller});

  final TripfeeController controller;

  @override
  State<OfficesScreen> createState() => _OfficesScreenState();
}

class _OfficesScreenState extends State<OfficesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openOfficeSheet({OfficeLocation? existing}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _OfficeFormSheet(
        controller: widget.controller,
        existing: existing,
      ),
    );
  }

  Future<void> _confirmDelete(OfficeLocation office) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove saved office?'),
        content: Text('Delete "${office.name}" from your office directory?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await widget.controller.deleteOffice(office.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed "${office.name}".')),
        );
      }
    }
  }

  Future<void> _planVisitForOffice(OfficeLocation office) async {
    final created = await Navigator.of(context).push<OfficeVisit>(
      MaterialPageRoute<OfficeVisit>(
        builder: (_) => VisitFormScreen(
          controller: widget.controller,
          initialOffice: office,
        ),
      ),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Planned visit to "${created.officeName}".')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final unit = widget.controller.settings.distanceUnit;
        final q = _query.toLowerCase();
        final filtered = widget.controller.offices.where((office) {
          if (q.isEmpty) return true;
          return office.name.toLowerCase().contains(q) ||
              office.city.toLowerCase().contains(q) ||
              office.contactPerson.toLowerCase().contains(q);
        }).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Saved Offices')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openOfficeSheet(),
            icon: const Icon(Icons.add_business_outlined),
            label: const Text('Add Office'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search office, city, or contact',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.location_city_outlined,
                                size: 44,
                                color: scheme.onSurfaceVariant,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.controller.offices.isEmpty
                                    ? 'No saved offices yet'
                                    : 'No matching offices',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                widget.controller.offices.isEmpty
                                    ? 'Save frequent branches or client sites to pre-fill visits faster.'
                                    : 'Try adjusting your search query.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final office = filtered[index];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CircleAvatar(
                                        backgroundColor:
                                            scheme.primaryContainer,
                                        child: Icon(
                                          office.defaultTransportMode.icon,
                                          size: 20,
                                          color: scheme.onPrimaryContainer,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              office.name,
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                            Text(
                                              office.city +
                                                  (office.defaultDistanceKm > 0
                                                      ? ' · ${Formatters.distance(office.defaultDistanceKm, unit)}'
                                                      : ''),
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        scheme.onSurfaceVariant,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: office.isFavorite
                                            ? 'Remove favorite'
                                            : 'Mark favorite',
                                        icon: Icon(
                                          office.isFavorite
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: office.isFavorite
                                              ? scheme.primary
                                              : scheme.onSurfaceVariant,
                                        ),
                                        onPressed: () => widget.controller
                                            .toggleOfficeFavorite(office.id),
                                      ),
                                      PopupMenuButton<String>(
                                        onSelected: (action) {
                                          if (action == 'edit') {
                                            _openOfficeSheet(existing: office);
                                          } else if (action == 'delete') {
                                            _confirmDelete(office);
                                          }
                                        },
                                        itemBuilder: (_) => const [
                                          PopupMenuItem(
                                            value: 'edit',
                                            child: Text('Edit'),
                                          ),
                                          PopupMenuItem(
                                            value: 'delete',
                                            child: Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  if (office.address.isNotEmpty ||
                                      office.contactPerson.isNotEmpty) ...[
                                    const SizedBox(height: 8),
                                    if (office.address.isNotEmpty)
                                      Text(
                                        office.address,
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    if (office.contactPerson.isNotEmpty)
                                      Text(
                                        'Contact: ${office.contactPerson}',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                      ),
                                  ],
                                  const SizedBox(height: 10),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _planVisitForOffice(office),
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                        size: 18,
                                      ),
                                      label: const Text('Plan Visit'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OfficeFormSheet extends StatefulWidget {
  const _OfficeFormSheet({required this.controller, this.existing});

  final TripfeeController controller;
  final OfficeLocation? existing;

  @override
  State<_OfficeFormSheet> createState() => _OfficeFormSheetState();
}

class _OfficeFormSheetState extends State<_OfficeFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _cityController;
  late final TextEditingController _addressController;
  late final TextEditingController _distanceController;
  late final TextEditingController _contactController;
  late final TextEditingController _notesController;
  late TransportMode _mode;
  late bool _isFavorite;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final o = widget.existing;
    _nameController = TextEditingController(text: o?.name ?? '');
    _cityController = TextEditingController(text: o?.city ?? '');
    _addressController = TextEditingController(text: o?.address ?? '');
    _distanceController = TextEditingController(
      text: o != null && o.defaultDistanceKm > 0
          ? o.defaultDistanceKm.toStringAsFixed(0)
          : '',
    );
    _contactController = TextEditingController(text: o?.contactPerson ?? '');
    _notesController = TextEditingController(text: o?.notes ?? '');
    _mode = o?.defaultTransportMode ?? TransportMode.car;
    _isFavorite = o?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    _distanceController.dispose();
    _contactController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final distance = double.tryParse(_distanceController.text.trim()) ?? 0.0;

    if (widget.existing != null) {
      await widget.controller.updateOffice(
        widget.existing!.copyWith(
          name: _nameController.text.trim(),
          city: _cityController.text.trim(),
          address: _addressController.text.trim(),
          defaultDistanceKm: distance,
          defaultTransportMode: _mode,
          contactPerson: _contactController.text.trim(),
          notes: _notesController.text.trim(),
          isFavorite: _isFavorite,
        ),
      );
    } else {
      await widget.controller.addOffice(
        OfficeLocation(
          id: '',
          name: _nameController.text.trim(),
          city: _cityController.text.trim(),
          address: _addressController.text.trim(),
          defaultDistanceKm: distance,
          defaultTransportMode: _mode,
          contactPerson: _contactController.text.trim(),
          notes: _notesController.text.trim(),
          isFavorite: _isFavorite,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing != null ? 'Edit Office' : 'Add Saved Office',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Office Name *',
                  hintText: 'e.g. Pune Tech Center',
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
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _distanceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Default km',
                        hintText: '45',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<TransportMode>(
                      initialValue: _mode,
                      decoration: const InputDecoration(
                        labelText: 'Transport',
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
                        if (value != null) setState(() => _mode = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactController,
                decoration: const InputDecoration(
                  labelText: 'Contact Person (optional)',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Pin as favorite'),
                value: _isFavorite,
                onChanged: (value) => setState(() => _isFavorite = value),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
                child: Text(
                  widget.existing != null ? 'Update Office' : 'Save Office',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
