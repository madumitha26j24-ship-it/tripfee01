import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/office_visit.dart';
import '../state/tripfee_controller.dart';
import '../widgets/tripfee_widgets.dart';
import 'claims_screen.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key, required this.controller});

  final TripfeeController controller;

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final currency = controller.settings.currency;
        final unit = controller.settings.distanceUnit;
        final visits = controller.visits;

        final totalSpend = controller.totalActualSpend;
        final totalDistance = visits.fold<double>(
          0.0,
          (sum, v) => sum + v.distanceKm,
        );
        final avgVisitCost = visits.isEmpty ? 0.0 : totalSpend / visits.length;

        // Monthly aggregation
        final monthlySpend = <String, ({DateTime date, double spend, double budget})>{};
        for (final visit in visits) {
          final key =
              '${visit.visitDate.year}-${visit.visitDate.month.toString().padLeft(2, '0')}';
          final existing = monthlySpend[key];
          monthlySpend[key] = (
            date: DateTime(visit.visitDate.year, visit.visitDate.month),
            spend: (existing?.spend ?? 0) + visit.totalActualCost,
            budget: (existing?.budget ?? 0) + visit.estimatedBudget,
          );
        }
        final months = monthlySpend.values.toList()
          ..sort((a, b) => b.date.compareTo(a.date));
        final topMonths = months.take(6).toList();
        final maxMonthly = topMonths.isEmpty
            ? 1.0
            : topMonths
                  .map((m) => m.spend > m.budget ? m.spend : m.budget)
                  .reduce((a, b) => a > b ? a : b);

        // Spend by transport mode
        final modeTotals = <TransportMode, double>{};
        for (final visit in visits) {
          modeTotals[visit.transportMode] =
              (modeTotals[visit.transportMode] ?? 0) + visit.totalActualCost;
        }
        final modeEntries = modeTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        // Top cities
        final cityTotals = <String, ({double spend, int count})>{};
        for (final visit in visits) {
          final city = visit.city.trim().isEmpty ? 'Unknown' : visit.city.trim();
          final prev = cityTotals[city];
          cityTotals[city] = (
            spend: (prev?.spend ?? 0) + visit.totalActualCost,
            count: (prev?.count ?? 0) + 1,
          );
        }
        final topCities = cityTotals.entries.toList()
          ..sort((a, b) => b.value.spend.compareTo(a.value.spend));

        return Scaffold(
          appBar: AppBar(title: const Text('Cost Analytics')),
          body: visits.isEmpty
              ? const EmptyStateCard(
                  icon: Icons.bar_chart_outlined,
                  title: 'No analytics yet',
                  message:
                      'Add office visits and expenses to unlock monthly trends, mode breakdowns, and top locations.',
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatTile(
                            label: 'Avg / Visit',
                            value: Formatters.currency(avgVisitCost, currency),
                            icon: Icons.analytics_outlined,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatTile(
                            label: 'Total Distance',
                            value: Formatters.distance(totalDistance, unit),
                            icon: Icons.route_outlined,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Monthly Spend vs Budget',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: topMonths.map((entry) {
                            final label =
                                '${_monthNames[entry.date.month - 1]} ${entry.date.year}';
                            final ratio = maxMonthly <= 0
                                ? 0.0
                                : (entry.spend / maxMonthly).clamp(0.0, 1.0);
                            final isOver =
                                entry.budget > 0 && entry.spend > entry.budget;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        label,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${Formatters.currency(entry.spend, currency)} / ${Formatters.currency(entry.budget, currency)}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  BudgetProgressBar(
                                    ratio: ratio,
                                    isOverBudget: isOver,
                                    minHeight: 8,
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Spending by Transport Mode',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: modeEntries.map((entry) {
                            final share = totalSpend <= 0
                                ? 0.0
                                : entry.value / totalSpend;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        entry.key.icon,
                                        size: 18,
                                        color: scheme.primary,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(child: Text(entry.key.label)),
                                      Text(
                                        '${Formatters.currency(entry.value, currency)} (${Formatters.percent(share)})',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: share.clamp(0.0, 1.0),
                                      minHeight: 6,
                                      backgroundColor:
                                          scheme.surfaceContainerHighest,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Top Cities by Spend',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: topCities.take(5).map((entry) {
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: scheme.primaryContainer,
                              child: Icon(
                                Icons.location_city_outlined,
                                size: 18,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                            title: Text(entry.key),
                            subtitle: Text('${entry.value.count} visit(s)'),
                            trailing: Text(
                              Formatters.currency(entry.value.spend, currency),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: ListTile(
                        leading: Icon(
                          Icons.receipt_long_outlined,
                          color: scheme.primary,
                        ),
                        title: const Text('Reimbursement Claims'),
                        subtitle: Text(
                          'Pending: ${Formatters.currency(controller.totalPendingReimbursement, currency)} · '
                          'Submitted: ${Formatters.currency(controller.totalSubmittedReimbursement, currency)}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ClaimsScreen(controller: controller),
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

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: scheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
