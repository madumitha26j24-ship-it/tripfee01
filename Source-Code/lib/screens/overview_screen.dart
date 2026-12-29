import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/expense.dart';
import '../state/tripfee_controller.dart';
import '../widgets/tripfee_widgets.dart';
import 'analytics_screen.dart';
import 'claims_screen.dart';
import 'offices_screen.dart';
import 'visit_detail_screen.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({
    super.key,
    required this.controller,
    required this.onCreateVisit,
    required this.onOpenVisitsTab,
    required this.onOpenCalculatorTab,
  });

  final TripfeeController controller;
  final VoidCallback onCreateVisit;
  final VoidCallback onOpenVisitsTab;
  final VoidCallback onOpenCalculatorTab;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currency = controller.settings.currency;
    final totalBudget = controller.totalEstimatedBudget;
    final totalSpend = controller.totalActualSpend;
    final remaining = controller.totalRemainingBudget;
    final isOver = totalSpend > totalBudget && totalBudget > 0;
    final usageRatio = totalBudget <= 0
        ? (totalSpend > 0 ? 1.0 : 0.0)
        : (totalSpend / totalBudget).clamp(0.0, 1.0);

    final categoryEntries = controller.categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final recentVisits = controller.visits.take(4).toList();
    final upcomingVisits = controller.upcomingVisits.take(2).toList();
    final monthlyLimit = controller.settings.monthlyBudgetLimit;
    final thisMonthSpend = controller.monthlySpendFor(DateTime.now());
    final isMonthlyOver = monthlyLimit > 0 && thisMonthSpend > monthlyLimit;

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
                  'Total Office Visit Spend',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  Formatters.currency(totalSpend, currency),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: usageRatio,
                    minHeight: 8,
                    color: isOver ? scheme.error : scheme.primary,
                    backgroundColor: scheme.onPrimaryContainer.withValues(
                      alpha: 0.14,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Budget: ${Formatters.currency(totalBudget, currency)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.9),
                      ),
                    ),
                    Text(
                      isOver
                          ? 'Over by ${Formatters.currency(remaining.abs(), currency)}'
                          : 'Left: ${Formatters.currency(remaining, currency)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isOver
                            ? scheme.error
                            : scheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                icon: Icons.schedule_outlined,
                label: 'Planned',
                value: '${controller.plannedCount}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                icon: Icons.check_circle_outline,
                label: 'Completed',
                value: '${controller.completedCount}',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                icon: Icons.business_center_outlined,
                label: 'Total Visits',
                value: '${controller.visits.length}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: onCreateVisit,
                icon: const Icon(Icons.add),
                label: const Text('New Visit'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onOpenCalculatorTab,
                icon: const Icon(Icons.calculate_outlined),
                label: const Text('Estimate Cost'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ActionChip(
                avatar: const Icon(Icons.bar_chart_outlined, size: 16),
                label: const Text('Analytics'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => AnalyticsScreen(controller: controller),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ActionChip(
                avatar: const Icon(Icons.receipt_long_outlined, size: 16),
                label: const Text('Claims'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ClaimsScreen(controller: controller),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ActionChip(
                avatar: const Icon(Icons.location_city_outlined, size: 16),
                label: const Text('Offices'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => OfficesScreen(controller: controller),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        if (monthlyLimit > 0) ...[
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Monthly Budget Cap',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${Formatters.currency(thisMonthSpend, currency)} / ${Formatters.currency(monthlyLimit, currency)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isMonthlyOver ? scheme.error : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  BudgetProgressBar(
                    ratio: thisMonthSpend / monthlyLimit,
                    isOverBudget: isMonthlyOver,
                    minHeight: 7,
                  ),
                ],
              ),
            ),
          ),
        ],
        if (upcomingVisits.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'Upcoming Visits',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ...upcomingVisits.map(
            (visit) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: Icon(Icons.event_available_outlined, color: scheme.primary),
                  title: Text(
                    visit.officeName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${visit.city} · ${Formatters.compactDateRange(visit.visitDate, visit.endDate)}',
                  ),
                  trailing: Text(
                    Formatters.currency(visit.estimatedBudget, currency),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => VisitDetailScreen(
                          controller: controller,
                          visitId: visit.id,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Text(
          'Spending by Category',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: categoryEntries.isEmpty
                ? Text(
                    'Log expenses inside an office visit to see your category breakdown.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                : Column(
                    children: categoryEntries.map((entry) {
                      final ExpenseCategory category = entry.key;
                      final double amount = entry.value;
                      final share = totalSpend <= 0 ? 0.0 : amount / totalSpend;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  category.icon,
                                  size: 18,
                                  color: scheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(category.label)),
                                Text(
                                  Formatters.currency(amount, currency),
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
                                backgroundColor: scheme.surfaceContainerHighest,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Visits',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (controller.visits.isNotEmpty)
              TextButton(
                onPressed: onOpenVisitsTab,
                child: const Text('View all'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (recentVisits.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Text(
                'No office visits planned yet. Tap "New Visit" or use "Estimate Cost" to get started.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ...recentVisits.map(
            (visit) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      visit.transportMode.icon,
                      size: 18,
                      color: scheme.onPrimaryContainer,
                    ),
                  ),
                  title: Text(
                    visit.officeName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${visit.city} · ${Formatters.compactDate(visit.visitDate)} · ${visit.status.label}',
                  ),
                  trailing: Text(
                    Formatters.currency(visit.totalActualCost, currency),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: visit.isOverBudget ? scheme.error : null,
                    ),
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => VisitDetailScreen(
                          controller: controller,
                          visitId: visit.id,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: scheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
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
