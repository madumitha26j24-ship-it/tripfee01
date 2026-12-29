import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/expense.dart';
import '../models/office_visit.dart';
import '../state/tripfee_controller.dart';
import '../widgets/tripfee_widgets.dart';
import 'visit_detail_screen.dart';

class _ExpenseEntry {
  const _ExpenseEntry({required this.visit, required this.expense});

  final OfficeVisit visit;
  final VisitExpense expense;
}

class ClaimsScreen extends StatefulWidget {
  const ClaimsScreen({super.key, required this.controller});

  final TripfeeController controller;

  @override
  State<ClaimsScreen> createState() => _ClaimsScreenState();
}

class _ClaimsScreenState extends State<ClaimsScreen> {
  ReimbursementStatus? _filterStatus;

  List<_ExpenseEntry> _collectEntries() {
    final entries = <_ExpenseEntry>[];
    for (final visit in widget.controller.visits) {
      for (final expense in visit.expenses) {
        if (_filterStatus == null ||
            expense.reimbursementStatus == _filterStatus) {
          entries.add(_ExpenseEntry(visit: visit, expense: expense));
        }
      }
    }
    entries.sort((a, b) => b.expense.date.compareTo(a.expense.date));
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final currency = widget.controller.settings.currency;
        final entries = _collectEntries();
        final filteredTotal = entries.fold<double>(
          0.0,
          (sum, e) => sum + e.expense.amount,
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Reimbursement Claims')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Card(
                  color: scheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SummaryMetric(
                            label: 'Pending',
                            value: Formatters.currency(
                              widget.controller.totalPendingReimbursement,
                              currency,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _SummaryMetric(
                            label: 'Submitted',
                            value: Formatters.currency(
                              widget.controller.totalSubmittedReimbursement,
                              currency,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _SummaryMetric(
                            label: 'Reimbursed',
                            value: Formatters.currency(
                              widget.controller.totalReimbursed,
                              currency,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _filterStatus == null,
                      onSelected: (_) => setState(() => _filterStatus = null),
                    ),
                    ...ReimbursementStatus.values.map(
                      (status) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: FilterChip(
                          label: Text(status.label),
                          selected: _filterStatus == status,
                          onSelected: (_) => setState(
                            () => _filterStatus =
                                _filterStatus == status ? null : status,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${entries.length} expense item(s)',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      Formatters.currency(filteredTotal, currency),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: entries.isEmpty
                    ? const EmptyStateCard(
                        icon: Icons.receipt_long_outlined,
                        title: 'No matching claims',
                        message:
                            'Log expenses inside office visits or adjust the claim status filter.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                        itemCount: entries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          final exp = entry.expense;
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: scheme.primaryContainer,
                                child: Icon(
                                  exp.category.icon,
                                  size: 18,
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                              title: Text(
                                exp.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${entry.visit.officeName} · ${Formatters.compactDate(exp.date)}'
                                '${exp.receiptRef.isNotEmpty ? ' · Ref: ${exp.receiptRef}' : ''}',
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    Formatters.currency(exp.amount, currency),
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    exp.reimbursementStatus.label,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => VisitDetailScreen(
                                      controller: widget.controller,
                                      visitId: entry.visit.id,
                                    ),
                                  ),
                                );
                              },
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

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}
