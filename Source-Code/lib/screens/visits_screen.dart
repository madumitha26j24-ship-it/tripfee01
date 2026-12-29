import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/office_visit.dart';
import '../state/tripfee_controller.dart';
import 'offices_screen.dart';
import 'visit_detail_screen.dart';
import 'visit_form_screen.dart';

enum _VisitFilter { all, planned, completed }

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({super.key, required this.controller});

  final TripfeeController controller;

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  final TextEditingController _searchController = TextEditingController();
  _VisitFilter _filter = _VisitFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<OfficeVisit> _applyFilters(List<OfficeVisit> visits) {
    return visits.where((visit) {
      if (_filter == _VisitFilter.planned &&
          visit.status != VisitStatus.planned) {
        return false;
      }
      if (_filter == _VisitFilter.completed &&
          visit.status != VisitStatus.completed) {
        return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        return visit.officeName.toLowerCase().contains(q) ||
            visit.city.toLowerCase().contains(q) ||
            visit.purpose.toLowerCase().contains(q);
      }
      return true;
    }).toList();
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currency = widget.controller.settings.currency;
    final filtered = _applyFilters(widget.controller.visits);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search office, city, or purpose',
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
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Saved Offices',
                icon: const Icon(Icons.location_city_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          OfficesScreen(controller: widget.controller),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              FilterChip(
                label: Text('All (${widget.controller.visits.length})'),
                selected: _filter == _VisitFilter.all,
                onSelected: (_) => setState(() => _filter = _VisitFilter.all),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text('Planned (${widget.controller.plannedCount})'),
                selected: _filter == _VisitFilter.planned,
                onSelected: (_) =>
                    setState(() => _filter = _VisitFilter.planned),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text('Completed (${widget.controller.completedCount})'),
                selected: _filter == _VisitFilter.completed,
                onSelected: (_) =>
                    setState(() => _filter = _VisitFilter.completed),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.business_center_outlined,
                          size: 44,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.controller.visits.isEmpty
                              ? 'No office visits yet'
                              : 'No matching visits',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          widget.controller.visits.isEmpty
                              ? 'Plan your first visit to track budgets and travel expenses.'
                              : 'Try changing your search text or status filter.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        if (widget.controller.visits.isEmpty) ...[
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _openCreateVisit,
                            icon: const Icon(Icons.add),
                            label: const Text('Add First Visit'),
                          ),
                        ],
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final visit = filtered[index];
                    return _VisitCard(
                      visit: visit,
                      currencyLabel: Formatters.currency(
                        visit.totalActualCost,
                        currency,
                      ),
                      budgetLabel: Formatters.currency(
                        visit.estimatedBudget,
                        currency,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => VisitDetailScreen(
                              controller: widget.controller,
                              visitId: visit.id,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    required this.visit,
    required this.currencyLabel,
    required this.budgetLabel,
    required this.onTap,
  });

  final OfficeVisit visit;
  final String currencyLabel;
  final String budgetLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isCompleted = visit.status == VisitStatus.completed;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      visit.transportMode.icon,
                      size: 20,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          visit.officeName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${visit.city} · ${Formatters.compactDate(visit.visitDate)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? scheme.primaryContainer
                          : scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      visit.status.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isCompleted
                            ? scheme.onPrimaryContainer
                            : scheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Spent: $currencyLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: visit.isOverBudget
                          ? scheme.error
                          : scheme.onSurface,
                    ),
                  ),
                  Text(
                    'Budget: $budgetLabel',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: visit.budgetUsageRatio,
                  minHeight: 6,
                  color: visit.isOverBudget ? scheme.error : scheme.primary,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
