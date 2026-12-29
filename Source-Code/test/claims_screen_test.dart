import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/models/expense.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/screens/claims_screen.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  testWidgets('ClaimsScreen summarizes and filters expenses across visits', (
    tester,
  ) async {
    final controller = TripfeeController(
      storage: InMemoryVisitStorage(
        initialVisits: [
          OfficeVisit(
            id: 'v1',
            officeName: 'Chennai HQ',
            city: 'Chennai',
            visitDate: DateTime(2026, 12, 20),
            purpose: 'Audit',
            estimatedBudget: 5000,
            expenses: [
              VisitExpense(
                id: 'e1',
                title: 'Train Ticket',
                category: ExpenseCategory.transport,
                amount: 1200,
                date: DateTime(2026, 12, 20),
                reimbursementStatus: ReimbursementStatus.pending,
              ),
              VisitExpense(
                id: 'e2',
                title: 'Hotel Stay',
                category: ExpenseCategory.lodging,
                amount: 2400,
                date: DateTime(2026, 12, 20),
                reimbursementStatus: ReimbursementStatus.reimbursed,
              ),
            ],
          ),
        ],
      ),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(home: ClaimsScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Train Ticket'), findsOneWidget);
    expect(find.text('Hotel Stay'), findsOneWidget);
    expect(find.text('2 expense item(s)'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Reimbursed'));
    await tester.pumpAndSettle();

    expect(find.text('Hotel Stay'), findsOneWidget);
    expect(find.text('Train Ticket'), findsNothing);
    expect(find.text('1 expense item(s)'), findsOneWidget);
  });
}
