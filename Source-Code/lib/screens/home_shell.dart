import 'package:material_ui/material_ui.dart';

import '../models/office_visit.dart';
import '../state/tripfee_controller.dart';
import 'analytics_screen.dart';
import 'calculator_screen.dart';
import 'claims_screen.dart';
import 'offices_screen.dart';
import 'overview_screen.dart';
import 'settings_screen.dart';
import 'visit_form_screen.dart';
import 'visits_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final TripfeeController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  static const List<String> _titles = [
    'Overview',
    'Visits',
    'Calculator',
    'Settings',
  ];

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _openCreateVisit() async {
    final created = await Navigator.of(context).push<OfficeVisit>(
      MaterialPageRoute<OfficeVisit>(
        builder: (_) => VisitFormScreen(controller: widget.controller),
      ),
    );
    if (created != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added "${created.officeName}".')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        Widget body;
        if (widget.controller.isLoading) {
          body = const Center(child: CircularProgressIndicator());
        } else {
          switch (_selectedIndex) {
            case 0:
              body = OverviewScreen(
                controller: widget.controller,
                onCreateVisit: _openCreateVisit,
                onOpenVisitsTab: () => _selectTab(1),
                onOpenCalculatorTab: () => _selectTab(2),
              );
            case 1:
              body = VisitsScreen(controller: widget.controller);
            case 2:
              body = CalculatorScreen(
                controller: widget.controller,
                onVisitSaved: () => _selectTab(1),
              );
            case 3:
            default:
              body = SettingsScreen(controller: widget.controller);
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Tripfee · ${_titles[_selectedIndex]}'),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'More tools',
                onSelected: (action) async {
                  switch (action) {
                    case 'analytics':
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              AnalyticsScreen(controller: widget.controller),
                        ),
                      );
                    case 'claims':
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ClaimsScreen(controller: widget.controller),
                        ),
                      );
                    case 'offices':
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              OfficesScreen(controller: widget.controller),
                        ),
                      );
                    case 'sample':
                      await widget.controller.loadSampleData();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Sample offices and visits loaded.'),
                          ),
                        );
                      }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'analytics',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.bar_chart_outlined),
                      title: Text('Cost Analytics'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'claims',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.receipt_long_outlined),
                      title: Text('Reimbursement Claims'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'offices',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.location_city_outlined),
                      title: Text('Saved Offices'),
                    ),
                  ),
                  PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'sample',
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.auto_fix_high_outlined),
                      title: Text('Load Sample Data'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: body,
          floatingActionButton: _selectedIndex == 1
              ? FloatingActionButton.extended(
                  onPressed: _openCreateVisit,
                  icon: const Icon(Icons.add),
                  label: const Text('New Visit'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.dashboard_outlined),
                selectedIcon: Icon(Icons.dashboard),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.business_center_outlined),
                selectedIcon: Icon(Icons.business_center),
                label: 'Visits',
              ),
              NavigationDestination(
                icon: Icon(Icons.calculate_outlined),
                selectedIcon: Icon(Icons.calculate),
                label: 'Calculator',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
