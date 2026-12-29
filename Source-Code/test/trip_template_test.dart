import 'package:flutter_test/flutter_test.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/models/trip_template.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  test('TripTemplate serializes and includes built-in defaults', () {
    expect(TripTemplate.builtInDefaults.length, 4);

    const custom = TripTemplate(
      id: 'tpl_custom_1',
      name: 'Airport Shuttle',
      oneWayDistanceKm: 35,
      isRoundTrip: true,
      days: 1,
      nights: 0,
      parkingAndTolls: 250,
      miscBuffer: 150,
      transportMode: TransportMode.cab,
    );

    final restored = TripTemplate.fromJson(custom.toJson());
    expect(restored.name, 'Airport Shuttle');
    expect(restored.oneWayDistanceKm, 35);
    expect(restored.transportMode, TransportMode.cab);
    expect(restored.isBuiltIn, isFalse);
  });

  test('TripfeeController manages custom templates, monthly totals, and bulk reimbursement', () async {
    final storage = InMemoryVisitStorage();
    final controller = TripfeeController(storage: storage);
    await controller.load();

    final createdTpl = await controller.addTemplate(
      const TripTemplate(
        id: '',
        name: 'Quick Client Drop-in',
        oneWayDistanceKm: 18,
      ),
    );
    expect(controller.customTemplates.length, 1);
    expect(controller.templates.length, TripTemplate.builtInDefaults.length + 1);

    final now = DateTime.now();
    final visit = await controller.addVisit(
      OfficeVisit(
        id: '',
        officeName: 'City Center',
        city: 'Chennai',
        visitDate: now,
        purpose: 'Demo',
        estimatedBudget: 3000,
        expenses: [
          VisitExpense(
            id: 'e1',
            title: 'Cab',
            category: ExpenseCategory.transport,
            amount: 500,
            date: now,
          ),
          VisitExpense(
            id: 'e2',
            title: 'Personal coffee',
            category: ExpenseCategory.meals,
            amount: 150,
            date: now,
            reimbursementStatus: ReimbursementStatus.nonReimbursable,
          ),
        ],
      ),
    );

    expect(controller.monthlySpendFor(now), 650);
    expect(controller.totalPendingReimbursement, 500);

    await controller.bulkUpdateReimbursementStatus(
      visit.id,
      ReimbursementStatus.submitted,
    );
    expect(controller.totalPendingReimbursement, 0);
    expect(controller.totalSubmittedReimbursement, 500);
    // Non-reimbursable expense should stay untouched.
    expect(
      controller.visitById(visit.id)!.expenses[1].reimbursementStatus,
      ReimbursementStatus.nonReimbursable,
    );

    await controller.deleteTemplate(createdTpl.id);
    expect(controller.customTemplates, isEmpty);
  });
}
