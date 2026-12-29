import 'package:flutter_test/flutter_test.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';

void main() {
  test('VisitExpense supports reimbursement status and receipt metadata', () {
    final expense = VisitExpense(
      id: 'exp_1',
      title: 'Airport taxi',
      category: ExpenseCategory.transport,
      amount: 850,
      date: DateTime(2026, 12, 20),
      reimbursementStatus: ReimbursementStatus.submitted,
      receiptRef: 'INV-2026-041',
      paidBy: 'Corporate Card',
    );

    final restored = VisitExpense.fromJson(expense.toJson());
    expect(restored.reimbursementStatus, ReimbursementStatus.submitted);
    expect(restored.receiptRef, 'INV-2026-041');
    expect(restored.paidBy, 'Corporate Card');
    expect(restored.reimbursementStatus.next, ReimbursementStatus.reimbursed);
    expect(
      ReimbursementStatus.nonReimbursable.next,
      ReimbursementStatus.nonReimbursable,
    );
  });

  test('VisitExpense deserializes legacy JSON with safe defaults', () {
    final legacy = VisitExpense.fromJson({
      'id': 'legacy_1',
      'title': 'Lunch',
      'category': 'meals',
      'amount': 420,
      'date': '2026-12-10T12:00:00.000',
    });

    expect(legacy.reimbursementStatus, ReimbursementStatus.pending);
    expect(legacy.receiptRef, '');
    expect(legacy.paidBy, 'Self');
  });

  test('OfficeVisit aggregates reimbursement totals accurately', () {
    final visit = OfficeVisit(
      id: 'v1',
      officeName: 'Chennai HQ',
      city: 'Chennai',
      visitDate: DateTime(2026, 12, 21),
      purpose: 'Client workshop',
      estimatedBudget: 6000,
      expenses: [
        VisitExpense(
          id: 'e1',
          title: 'Train',
          category: ExpenseCategory.transport,
          amount: 1500,
          date: DateTime(2026, 12, 21),
          reimbursementStatus: ReimbursementStatus.reimbursed,
        ),
        VisitExpense(
          id: 'e2',
          title: 'Hotel',
          category: ExpenseCategory.lodging,
          amount: 2500,
          date: DateTime(2026, 12, 21),
          reimbursementStatus: ReimbursementStatus.submitted,
        ),
        VisitExpense(
          id: 'e3',
          title: 'Snacks',
          category: ExpenseCategory.meals,
          amount: 400,
          date: DateTime(2026, 12, 21),
          reimbursementStatus: ReimbursementStatus.pending,
        ),
        VisitExpense(
          id: 'e4',
          title: 'Souvenir',
          category: ExpenseCategory.other,
          amount: 300,
          date: DateTime(2026, 12, 21),
          reimbursementStatus: ReimbursementStatus.nonReimbursable,
        ),
      ],
    );

    expect(visit.reimbursableExpenses.length, 3);
    expect(visit.reimbursedTotal, 1500);
    expect(visit.submittedReimbursementTotal, 2500);
    expect(visit.pendingReimbursementTotal, 400);
    expect(visit.nonReimbursableTotal, 300);
  });
}
