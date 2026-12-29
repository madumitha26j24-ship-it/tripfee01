import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/screens/offices_screen.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  testWidgets('OfficesScreen supports adding, favoriting, and planning a visit', (
    tester,
  ) async {
    final controller = TripfeeController(storage: InMemoryVisitStorage());
    await tester.pumpWidget(
      MaterialApp(home: OfficesScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('No saved offices yet'), findsOneWidget);

    await tester.tap(find.text('Add Office'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Office Name *'),
      'Bengaluru Hub',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'City *'),
      'Bengaluru',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Default km'),
      '35',
    );
    await tester.tap(find.text('Save Office'));
    await tester.pumpAndSettle();

    expect(controller.offices.length, 1);
    expect(find.text('Bengaluru Hub'), findsOneWidget);

    await tester.tap(find.byTooltip('Mark favorite'));
    await tester.pumpAndSettle();
    expect(controller.offices.first.isFavorite, isTrue);

    await tester.tap(find.text('Plan Visit'));
    await tester.pumpAndSettle();
    expect(find.text('New Office Visit'), findsOneWidget);
    expect(find.text('Bengaluru Hub'), findsOneWidget);
  });
}
