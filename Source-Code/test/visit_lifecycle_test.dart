import 'package:flutter_test/flutter_test.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  test('OfficeVisit computes duration, multi-day flag, and tags', () {
    final visit = OfficeVisit(
      id: 'v_multi',
      officeName: 'Pune Campus',
      city: 'Pune',
      visitDate: DateTime(2026, 12, 20),
      endDate: DateTime(2026, 12, 22),
      purpose: 'Annual Summit',
      estimatedBudget: 9000,
      status: VisitStatus.inProgress,
      tags: const ['Client', 'Summit'],
      expenses: [
        VisitExpense(
          id: 'e1',
          title: 'Hotel',
          category: ExpenseCategory.lodging,
          amount: 4500,
          date: DateTime(2026, 12, 20),
        ),
      ],
    );

    expect(visit.isMultiDay, isTrue);
    expect(visit.durationDays, 3);
    expect(visit.costPerDay, 1500);
    expect(visit.status.isActive, isTrue);

    final restored = OfficeVisit.fromJson(visit.toJson());
    expect(restored.endDate, DateTime(2026, 12, 22));
    expect(restored.status, VisitStatus.inProgress);
    expect(restored.tags, ['Client', 'Summit']);

    final singleDay = visit.copyWith(clearEndDate: true);
    expect(singleDay.endDate, isNull);
    expect(singleDay.durationDays, 1);
    expect(singleDay.isMultiDay, isFalse);
  });

  test('OfficeVisit deserializes legacy JSON without endDate or tags', () {
    final legacy = OfficeVisit.fromJson({
      'id': 'old_1',
      'officeName': 'Legacy Branch',
      'city': 'Jaipur',
      'visitDate': '2026-11-01T00:00:00.000',
      'purpose': 'Audit',
      'estimatedBudget': 2000,
    });

    expect(legacy.endDate, isNull);
    expect(legacy.durationDays, 1);
    expect(legacy.tags, isEmpty);
    expect(legacy.status, VisitStatus.planned);
  });

  test('TripfeeController manages status lifecycle, tags, and duplication', () async {
    final controller = TripfeeController(storage: InMemoryVisitStorage());
    final future = DateTime.now().add(const Duration(days: 5));
    final created = await controller.addVisit(
      OfficeVisit(
        id: '',
        officeName: 'Noida Office',
        city: 'Noida',
        visitDate: future,
        purpose: 'Security audit',
        estimatedBudget: 5000,
        tags: const ['Audit', 'Site Visit'],
      ),
    );

    expect(controller.upcomingVisits.length, 1);
    expect(controller.allTags, ['Audit', 'Site Visit']);

    await controller.setVisitStatus(created.id, VisitStatus.inProgress);
    expect(controller.inProgressCount, 1);

    await controller.setVisitStatus(created.id, VisitStatus.cancelled);
    expect(controller.cancelledCount, 1);
    expect(controller.upcomingVisits, isEmpty);

    final copy = await controller.duplicateVisit(created.id);
    expect(copy, isNotNull);
    expect(copy!.id, isNot(created.id));
    expect(copy.status, VisitStatus.planned);
    expect(copy.expenses, isEmpty);
    expect(copy.tags, ['Audit', 'Site Visit']);
  });
}
