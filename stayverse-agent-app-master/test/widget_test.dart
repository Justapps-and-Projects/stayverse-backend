import 'package:flutter_test/flutter_test.dart';
import 'package:stayvers_agent/feature/apartmentOwner/view/ui_state/amenity_ui_state.dart';

void main() {
  test('apartment amenities include requested options while preserving Lift',
      () {
    final repository = AmenitiesRepositoryImpl();
    final amenities = repository.getAmenities().map((amenity) => amenity.name);

    expect(
        amenities,
        containsAll(
            <String>['Lift', 'Swimming Pool', 'Indoor Chef', 'Elevator']));
  });
}
