import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/models/office_location.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/screens/visit_form_screen.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  testWidgets('VisitFormScreen applies saved office preset, tags, and status', (
    tester,
  ) async {
    final controller = TripfeeController(
      storage: InMemoryVisitStorage(
        initialOffices: const [
          OfficeLocation(
            id: 'off_1',
            name: 'Hyderabad Campus',
            city: 'Hyderabad',
            defaultDistanceKm: 50,
            defaultTransportMode: TransportMode.train,
          ),
        ],
      ),
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(home: VisitFormScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    // Quick-fill from saved office dropdown.
    await tester.tap(find.text('Quick-fill from saved office'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hyderabad Campus (Hyderabad)').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Budget (₹) *'),
      '7200',
    );

    final listScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Client'),
      200,
      scrollable: listScrollable,
    );
    await tester.tap(find.text('Client'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('In Progress'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Create Visit'),
      200,
      scrollable: listScrollable,
    );
    await tester.tap(find.text('Create Visit'));
    await tester.pumpAndSettle();

    expect(controller.visits.length, 1);
    final visit = controller.visits.first;
    expect(visit.officeName, 'Hyderabad Campus');
    expect(visit.city, 'Hyderabad');
    expect(visit.distanceKm, 50);
    expect(visit.transportMode, TransportMode.train);
    expect(visit.status, VisitStatus.inProgress);
    expect(visit.tags, contains('Client'));
  });
}
