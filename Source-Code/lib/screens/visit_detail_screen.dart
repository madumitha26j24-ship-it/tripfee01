import 'package:material_ui/material_ui.dart';

import '../core/formatters.dart';
import '../models/expense.dart';
import '../models/office_visit.dart';
import '../state/tripfee_controller.dart';
import 'visit_form_screen.dart';

class VisitDetailScreen extends StatelessWidget {
  const VisitDetailScreen({
    super.key,
    required this.controller,
    required this.visitId,
  });

  final TripfeeController controller;
  final String visitId;

  Future<void> _openExpenseSheet(
    BuildContext context,
    OfficeVisit visit, {
    VisitExpense? existing,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ExpenseFormSheet(
        controller: controller,
        visitId: visit.id,
        defaultDate: visit.visitDate,
        existing: existing,
      ),
    );
  }

  Future<void> _confirmDeleteVisit(
    BuildContext context,
    OfficeVisit visit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete office visit?'),
        content: Text(
          'Remove "${visit.officeName}" and all ${visit.expenses.length} recorded expenses?',
        ),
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
    if (confirmed == true && context.mounted) {
      await controller.deleteVisit(visit.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Office visit deleted.')),
        );
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _confirmDeleteExpense(
    BuildContext context,
    String visitId,
    VisitExpense expense,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete expense?'),
        content: Text('Remove "${expense.title}" from this visit?'),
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
    if (confirmed == true && context.mounted) {
      await controller.deleteExpense(visitId, expense.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense removed.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final visit = controller.visitById(visitId);
        if (visit == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Visit Details')),
            body: const Center(child: Text('This office visit no longer exists.')),
          );
        }

        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final currency = controller.settings.currency;
        final unit = controller.settings.distanceUnit;

        return Scaffold(
          appBar: AppBar(
            title: Text(visit.officeName),
            actions: [
              IconButton(
                tooltip: 'Duplicate visit',
                icon: const Icon(Icons.content_copy_outlined),
                onPressed: () async {
                  final copy = await controller.duplicateVisit(visit.id);
                  if (copy != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Duplicated "${copy.officeName}".'),
                      ),
                    );
                  }
                },
              ),
              IconButton(
                tooltip: 'Edit visit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => VisitFormScreen(
                        controller: controller,
                        existingVisit: visit,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Delete visit',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDeleteVisit(context, visit),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openExpenseSheet(context, visit),
            icon: const Icon(Icons.add),
            label: const Text('Add Expense'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  visit.city,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${Formatters.compactDateRange(visit.visitDate, visit.endDate)}'
                                  '${visit.isMultiDay ? ' (${visit.durationDays}d)' : ''} · ${visit.transportMode.label}'
                                  '${visit.distanceKm > 0 ? ' · ${Formatters.distance(visit.distanceKm, unit)}' : ''}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<VisitStatus>(
                            tooltip: 'Change status',
                            initialValue: visit.status,
                            onSelected: (status) =>
                                controller.setVisitStatus(visit.id, status),
                            itemBuilder: (_) => VisitStatus.values
                                .map(
                                  (status) => PopupMenuItem(
                                    value: status,
                                    child: Row(
                                      children: [
                                        Icon(status.icon, size: 18),
                                        const SizedBox(width: 8),
                                        Text(status.label),
                                      ],
                                    ),
                                  ),
                                )
                                .toList(),
                            child: Chip(
                              avatar: Icon(
                                visit.status.icon,
                                size: 18,
                                color: visit.status == VisitStatus.completed
                                    ? scheme.primary
                                    : visit.status == VisitStatus.cancelled
                                    ? scheme.error
                                    : scheme.onSurfaceVariant,
                              ),
                              label: Text(visit.status.label),
                            ),
                          ),
                        ],
                      ),
                      if (visit.tags.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: visit.tags
                              .map(
                                (tag) => Chip(
                                  label: Text('#$tag'),
                                  visualDensity: VisualDensity.compact,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                      if (visit.purpose.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(visit.purpose, style: theme.textTheme.bodyMedium),
                      ],
                      const Divider(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: _CostStat(
                              label: 'Estimated',
                              value: Formatters.currency(
                                visit.estimatedBudget,
                                currency,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _CostStat(
                              label: 'Actual Spend',
                              value: Formatters.currency(
                                visit.totalActualCost,
                                currency,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _CostStat(
                              label: visit.isOverBudget ? 'Over' : 'Remaining',
                              value: Formatters.currency(
                                visit.remainingBudget.abs(),
                                currency,
                              ),
                              valueColor: visit.isOverBudget
                                  ? scheme.error
                                  : scheme.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: visit.budgetUsageRatio,
                          minHeight: 8,
                          color: visit.isOverBudget
                              ? scheme.error
                              : scheme.primary,
                          backgroundColor: scheme.surfaceContainerHighest,
                        ),
                      ),
                      if (visit.notes.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(
                          'Notes',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(visit.notes, style: theme.textTheme.bodySmall),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Expenses (${visit.expenses.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      if (visit.reimbursableExpenses.isNotEmpty)
                        PopupMenuButton<ReimbursementStatus>(
                          tooltip: 'Bulk update claims',
                          icon: const Icon(Icons.done_all_outlined, size: 20),
                          onSelected: (status) async {
                            await controller.bulkUpdateReimbursementStatus(
                              visit.id,
                              status,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Marked reimbursable items as ${status.label}.',
                                  ),
                                ),
                              );
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: ReimbursementStatus.pending,
                              child: Text('Mark all Pending'),
                            ),
                            PopupMenuItem(
                              value: ReimbursementStatus.submitted,
                              child: Text('Mark all Submitted'),
                            ),
                            PopupMenuItem(
                              value: ReimbursementStatus.reimbursed,
                              child: Text('Mark all Reimbursed'),
                            ),
                          ],
                        ),
                      TextButton.icon(
                        onPressed: () => _openExpenseSheet(context, visit),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add'),
                      ),
                    ],
                  ),
                ],
              ),
              if (visit.expenses.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _MiniBadge(
                      label:
                          'Pending: ${Formatters.currency(visit.pendingReimbursementTotal, currency)}',
                      color: scheme.surfaceContainerHighest,
                    ),
                    _MiniBadge(
                      label:
                          'Submitted: ${Formatters.currency(visit.submittedReimbursementTotal, currency)}',
                      color: scheme.secondaryContainer,
                    ),
                    _MiniBadge(
                      label:
                          'Reimbursed: ${Formatters.currency(visit.reimbursedTotal, currency)}',
                      color: scheme.primaryContainer,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              if (visit.expenses.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 36,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No expenses recorded yet',
                          style: theme.textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap "Add Expense" to log travel, meals, lodging, or tolls.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...visit.expenses.map(
                  (expense) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: scheme.primaryContainer,
                          child: Icon(
                            expense.category.icon,
                            size: 20,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        title: Text(
                          expense.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${expense.category.label} · ${Formatters.compactDate(expense.date)}'
                              ' · ${expense.paidBy}'
                              '${expense.receiptRef.isNotEmpty ? ' · Ref: ${expense.receiptRef}' : ''}',
                            ),
                            if (expense.note.isNotEmpty)
                              Text(expense.note),
                            const SizedBox(height: 6),
                            ActionChip(
                              avatar: Icon(
                                expense.reimbursementStatus.icon,
                                size: 14,
                              ),
                              label: Text(
                                expense.reimbursementStatus.label,
                                style: theme.textTheme.labelSmall,
                              ),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                if (expense.reimbursementStatus ==
                                    ReimbursementStatus.nonReimbursable) {
                                  return;
                                }
                                controller.updateExpense(
                                  visit.id,
                                  expense.copyWith(
                                    reimbursementStatus:
                                        expense.reimbursementStatus.next,
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              Formatters.currency(expense.amount, currency),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (action) {
                                if (action == 'edit') {
                                  _openExpenseSheet(
                                    context,
                                    visit,
                                    existing: expense,
                                  );
                                } else if (action == 'delete') {
                                  _confirmDeleteExpense(
                                    context,
                                    visit.id,
                                    expense,
                                  );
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
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _CostStat extends StatelessWidget {
  const _CostStat({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _ExpenseFormSheet extends StatefulWidget {
  const _ExpenseFormSheet({
    required this.controller,
    required this.visitId,
    required this.defaultDate,
    this.existing,
  });

  final TripfeeController controller;
  final String visitId;
  final DateTime defaultDate;
  final VisitExpense? existing;

  @override
  State<_ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<_ExpenseFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late final TextEditingController _receiptController;
  late final TextEditingController _paidByController;
  late ExpenseCategory _category;
  late ReimbursementStatus _reimbursementStatus;
  late DateTime _date;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _amountController = TextEditingController(
      text: existing != null ? existing.amount.toStringAsFixed(2) : '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _receiptController = TextEditingController(
      text: existing?.receiptRef ?? '',
    );
    _paidByController = TextEditingController(text: existing?.paidBy ?? 'Self');
    _category = existing?.category ?? ExpenseCategory.transport;
    _reimbursementStatus =
        existing?.reimbursementStatus ?? ReimbursementStatus.pending;
    _date = existing?.date ?? widget.defaultDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    _receiptController.dispose();
    _paidByController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final amount = double.parse(_amountController.text.trim());
    final paidBy = _paidByController.text.trim().isEmpty
        ? 'Self'
        : _paidByController.text.trim();
    if (widget.existing != null) {
      await widget.controller.updateExpense(
        widget.visitId,
        widget.existing!.copyWith(
          title: _titleController.text.trim(),
          category: _category,
          amount: amount,
          date: _date,
          note: _noteController.text.trim(),
          reimbursementStatus: _reimbursementStatus,
          receiptRef: _receiptController.text.trim(),
          paidBy: paidBy,
        ),
      );
    } else {
      await widget.controller.addExpense(
        widget.visitId,
        VisitExpense(
          id: '',
          title: _titleController.text.trim(),
          category: _category,
          amount: amount,
          date: _date,
          note: _noteController.text.trim(),
          reimbursementStatus: _reimbursementStatus,
          receiptRef: _receiptController.text.trim(),
          paidBy: paidBy,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final symbol = widget.controller.settings.currency.symbol;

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
                widget.existing != null ? 'Edit Expense' : 'Add Expense',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'e.g. Airport cab',
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                    ? 'Enter a title'
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<ExpenseCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ExpenseCategory.values
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat,
                              child: Text(cat.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Amount ($symbol) *',
                        hintText: '0.00',
                      ),
                      validator: (value) {
                        final parsed = double.tryParse(value?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Enter > 0';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Expense Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(Formatters.compactDate(_date)),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<ReimbursementStatus>(
                      initialValue: _reimbursementStatus,
                      decoration: const InputDecoration(labelText: 'Claim Status'),
                      items: ReimbursementStatus.values
                          .map(
                            (status) => DropdownMenuItem(
                              value: status,
                              child: Text(status.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _reimbursementStatus = value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _paidByController,
                      decoration: const InputDecoration(
                        labelText: 'Paid By',
                        hintText: 'Self / Corp Card',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _receiptController,
                decoration: const InputDecoration(
                  labelText: 'Receipt Ref (optional)',
                  hintText: 'e.g. INV-2026-014',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  hintText: 'Receipt reference or details',
                ),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                ),
                child: Text(widget.existing != null ? 'Update' : 'Add Expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
