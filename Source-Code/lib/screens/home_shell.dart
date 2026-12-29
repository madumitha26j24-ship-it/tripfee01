import 'package:material_ui/material_ui.dart';

import '../models/office_visit.dart';
import '../state/tripfee_controller.dart';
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
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        Widget body;
        if (widget.controller.isLoading) {
          body = const Center(child: CircularProgressIndicator());
        } else {
          switch (_selectedIndex) {
            case 1:
              body = VisitsScreen(controller: widget.controller);
            case 0:
            case 2:
            case 3:
            default:
              final isOverview = _selectedIndex == 0;
              final isCalculator = _selectedIndex == 2;
              body = Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 32,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Icon(
                              isOverview
                                  ? Icons.dashboard_outlined
                                  : isCalculator
                                  ? Icons.calculate_outlined
                                  : Icons.settings_outlined,
                              size: 28,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _titles[_selectedIndex],
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            isOverview
                                ? 'Dashboard summary arrives in Phase 3.'
                                : isCalculator
                                ? 'Quick trip cost estimator arrives in Phase 3.'
                                : 'Settings and export arrive in Phase 4.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
          }
        }

        return Scaffold(
          appBar: AppBar(title: Text('Tripfee · ${_titles[_selectedIndex]}')),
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
            onDestinationSelected: (index) {
              setState(() => _selectedIndex = index);
            },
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
