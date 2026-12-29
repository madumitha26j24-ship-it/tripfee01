import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/screens/visit_detail_screen.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  testWidgets('VisitDetailScreen cycles claim status and duplicates visit', (
    tester,
  ) async {
    final controller = TripfeeController(
      storage: InMemoryVisitStorage(
        initialVisits: [
          OfficeVisit(
            id: 'v1',
            officeName: 'Pune Hub',
            city: 'Pune',
            visitDate: DateTime(2026, 12, 20),
            purpose: 'Review',
            estimatedBudget: 4000,
            expenses: [
              VisitExpense(
                id: 'e1',
                title: 'Cab',
                category: ExpenseCategory.transport,
                amount: 600,
                date: DateTime(2026, 12, 20),
                receiptRef: 'REC-009',
              ),
            ],
          ),
        ],
      ),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        home: VisitDetailScreen(controller: controller, visitId: 'v1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('REC-009'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    await tester.tap(find.text('Pending'));
    await tester.pumpAndSettle();
    expect(
      controller.visitById('v1')!.expenses.first.reimbursementStatus,
      ReimbursementStatus.submitted,
    );

    await tester.tap(find.byTooltip('Duplicate visit'));
    await tester.pumpAndSettle();
    expect(controller.visits.length, 2);
  });
}
