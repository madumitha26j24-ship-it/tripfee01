import 'package:flutter_test/flutter_test.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  test('TripfeeController performs full visit and expense CRUD with persistence', () async {
    final storage = InMemoryVisitStorage();
    final controller = TripfeeController(storage: storage);
    await controller.load();

    final created = await controller.addVisit(
      OfficeVisit(
        id: '',
        officeName: 'Chennai Branch',
        city: 'Chennai',
        visitDate: DateTime(2026, 12, 20),
        purpose: 'Quarterly review',
        estimatedBudget: 4000,
        distanceKm: 180,
      ),
    );
    expect(controller.visits.length, 1);
    expect(controller.plannedCount, 1);

    await controller.addExpense(
      created.id,
      VisitExpense(
        id: '',
        title: 'Train ticket',
        category: ExpenseCategory.transport,
        amount: 1450,
        date: DateTime(2026, 12, 20),
      ),
    );
    await controller.addExpense(
      created.id,
      VisitExpense(
        id: '',
        title: 'Lunch',
        category: ExpenseCategory.meals,
        amount: 550,
        date: DateTime(2026, 12, 20),
      ),
    );

    final reloaded = controller.visitById(created.id)!;
    expect(reloaded.expenses.length, 2);
    expect(reloaded.totalActualCost, 2000);
    expect(controller.totalActualSpend, 2000);
    expect(controller.totalRemainingBudget, 2000);

    final expenseToUpdate = reloaded.expenses.first;
    await controller.updateExpense(
      created.id,
      expenseToUpdate.copyWith(amount: expenseToUpdate.amount + 200),
    );
    expect(controller.totalActualSpend, 2200);

    await controller.toggleVisitStatus(created.id);
    expect(controller.completedCount, 1);
    expect(controller.plannedCount, 0);

    // Reload from same storage to confirm persistence.
    final secondController = TripfeeController(storage: storage);
    await secondController.load();
    expect(secondController.visits.length, 1);
    expect(secondController.totalActualSpend, 2200);

    await controller.deleteExpense(created.id, expenseToUpdate.id);
    expect(controller.visitById(created.id)!.expenses.length, 1);

    await controller.deleteVisit(created.id);
    expect(controller.visits, isEmpty);
  });

  test('buildSummaryReport includes visit totals and expenses', () async {
    final controller = TripfeeController(storage: InMemoryVisitStorage());
    final visit = await controller.addVisit(
      OfficeVisit(
        id: '',
        officeName: 'Pune Office',
        city: 'Pune',
        visitDate: DateTime(2026, 12, 22),
        purpose: 'Team sync',
        estimatedBudget: 3000,
      ),
    );
    await controller.addExpense(
      visit.id,
      VisitExpense(
        id: '',
        title: 'Taxi',
        category: ExpenseCategory.transport,
        amount: 600,
        date: DateTime(2026, 12, 22),
      ),
    );

    final report = controller.buildSummaryReport();
    expect(report, contains('Pune Office'));
    expect(report, contains('Taxi'));
    expect(report, contains('₹600.00'));
  });
}
