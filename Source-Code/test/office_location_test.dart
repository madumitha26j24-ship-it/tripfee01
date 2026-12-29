import 'package:flutter_test/flutter_test.dart';
import 'package:tripfee/data/visit_storage.dart';
import 'package:tripfee/models/office_location.dart';
import 'package:tripfee/models/office_visit.dart';
import 'package:tripfee/state/tripfee_controller.dart';

void main() {
  test('OfficeLocation serializes and restores cleanly', () {
    const office = OfficeLocation(
      id: 'off_1',
      name: 'Bengaluru Tech Park',
      city: 'Bengaluru',
      address: 'Outer Ring Road',
      defaultDistanceKm: 42.5,
      defaultTransportMode: TransportMode.cab,
      contactPerson: 'Ananya Rao',
      notes: 'Parking at Gate 3',
      isFavorite: true,
    );

    final restored = OfficeLocation.fromJson(office.toJson());
    expect(restored.id, 'off_1');
    expect(restored.name, 'Bengaluru Tech Park');
    expect(restored.defaultDistanceKm, 42.5);
    expect(restored.defaultTransportMode, TransportMode.cab);
    expect(restored.isFavorite, isTrue);
  });

  test('TripfeeController persists office directory CRUD and favorites', () async {
    final storage = InMemoryVisitStorage();
    final controller = TripfeeController(storage: storage);
    await controller.load();

    final created = await controller.addOffice(
      const OfficeLocation(
        id: '',
        name: 'Mumbai BKC',
        city: 'Mumbai',
        defaultDistanceKm: 18,
      ),
    );
    expect(controller.offices.length, 1);
    expect(controller.favoriteOffices, isEmpty);

    await controller.toggleOfficeFavorite(created.id);
    expect(controller.favoriteOffices.length, 1);

    final current = controller.officeById(created.id)!;
    await controller.updateOffice(
      current.copyWith(contactPerson: 'Rohan Mehta'),
    );
    expect(controller.officeById(created.id)?.contactPerson, 'Rohan Mehta');

    final reloaded = TripfeeController(storage: storage);
    await reloaded.load();
    expect(reloaded.offices.length, 1);
    expect(reloaded.offices.first.isFavorite, isTrue);

    await controller.deleteOffice(created.id);
    expect(controller.offices, isEmpty);
  });
}
