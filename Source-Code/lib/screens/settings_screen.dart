import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../state/tripfee_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final TripfeeController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _ratesFormKey = GlobalKey<FormState>();
  late final TextEditingController _rateController;
  late final TextEditingController _mealController;

  @override
  void initState() {
    super.initState();
    final settings = widget.controller.settings;
    _rateController = TextEditingController(
      text: settings.ratePerKm.toStringAsFixed(0),
    );
    _mealController = TextEditingController(
      text: settings.dailyMealAllowance.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _rateController.dispose();
    _mealController.dispose();
    super.dispose();
  }

  Future<void> _saveRates() async {
    if (!(_ratesFormKey.currentState?.validate() ?? false)) return;
    final rate = double.parse(_rateController.text.trim());
    final meal = double.parse(_mealController.text.trim());
    await widget.controller.updateSettings(
      widget.controller.settings.copyWith(
        ratePerKm: rate,
        dailyMealAllowance: meal,
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Default calculator rates saved.')),
      );
    }
  }

  Future<void> _copyReport() async {
    final report = widget.controller.buildSummaryReport();
    await Clipboard.setData(ClipboardData(text: report));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cost summary copied to clipboard.')),
      );
    }
  }

  Future<void> _previewReport() async {
    final report = widget.controller.buildSummaryReport();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cost Summary Report'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: SelectableText(
              report,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: report));
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cost summary copied to clipboard.'),
                  ),
                );
              }
            },
            child: const Text('Copy'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all Tripfee data?'),
        content: const Text(
          'This will permanently remove all saved office visits, expenses, and custom settings from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await widget.controller.clearAll();
      final defaults = widget.controller.settings;
      _rateController.text = defaults.ratePerKm.toStringAsFixed(0);
      _mealController.text = defaults.dailyMealAllowance.toStringAsFixed(0);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local data cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = widget.controller.settings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Preferences',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: settings.currencyCode,
                  decoration: const InputDecoration(
                    labelText: 'Currency',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  items: CurrencyOption.supported
                      .map(
                        (option) => DropdownMenuItem(
                          value: option.code,
                          child: Text(
                            '${option.symbol}  ${option.code} — ${option.name}',
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      widget.controller.updateSettings(
                        settings.copyWith(currencyCode: value),
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Theme',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_outlined),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_outlined),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (selection) {
                      widget.controller.updateSettings(
                        settings.copyWith(themeMode: selection.first),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _ratesFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Default Calculator Rates',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Used to pre-fill the trip cost calculator.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _rateController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Rate / km (${settings.currency.symbol})',
                          ),
                          validator: (value) {
                            final parsed = double.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed < 0) {
                              return 'Invalid rate';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _mealController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: InputDecoration(
                            labelText:
                                'Meal / day (${settings.currency.symbol})',
                          ),
                          validator: (value) {
                            final parsed = double.tryParse(value?.trim() ?? '');
                            if (parsed == null || parsed < 0) {
                              return 'Invalid amount';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _saveRates,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save Default Rates'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(44),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: const Text('Preview Summary Report'),
                subtitle: Text(
                  '${widget.controller.visits.length} visit(s) included',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _previewReport,
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.copy_outlined),
                title: const Text('Copy Summary Report'),
                subtitle: const Text('Plain-text format for expense claims'),
                onTap: _copyReport,
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.delete_sweep_outlined, color: scheme.error),
                title: Text(
                  'Clear All Data',
                  style: TextStyle(color: scheme.error),
                ),
                subtitle: const Text('Remove all saved visits and preferences'),
                onTap: _confirmClearAll,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              child: Icon(
                Icons.business_center_outlined,
                color: scheme.onPrimaryContainer,
              ),
            ),
            title: const Text('Tripfee – Office Visit Cost Planner'),
            subtitle: const Text(
              'Version 1.0.0 · Offline-first local storage',
            ),
          ),
        ),
      ],
    );
  }
}
