import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/main.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  testWidgets('HomeShell loads sample data and navigates to Analytics and Claims', (
    tester,
  ) async {
    final controller = TripfeeController(storage: InMemoryVisitStorage());
    await tester.pumpWidget(TripfeeApp(controller: controller));
    await tester.pumpAndSettle();

    expect(controller.visits, isEmpty);

    // Open AppBar tools menu and load sample data.
    await tester.tap(find.byTooltip('More tools'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load Sample Data'));
    await tester.pumpAndSettle();

    expect(controller.visits.length, 3);
    expect(controller.offices.length, 3);

    // Calling loadSampleData again is idempotent.
    await controller.loadSampleData();
    expect(controller.visits.length, 3);

    // Navigate to Cost Analytics via quick chip on Overview.
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Cost Analytics'), findsOneWidget);
    expect(find.text('Monthly Spend vs Budget'), findsOneWidget);

    // Pop back to Overview and open Claims.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Claims'));
    await tester.pumpAndSettle();
    expect(find.text('Reimbursement Claims'), findsOneWidget);
    expect(find.text('Return Flight'), findsOneWidget);
  });
}
