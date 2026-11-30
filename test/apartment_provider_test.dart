import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:apartment_survey_app/features/main_screen/presentation/screens/apartment_providers.dart';
import 'package:apartment_survey_app/features/main_screen/application/apartment/apartment.dart';

void main() {
  test("Apartments provider returns test apartment data", () async {
    final Apartment testApartment = Apartment(
      block: "A",
      doorNumber: 101,
      status: "interested",
      foodPreferences: "Pizza",
      foodSubscriptionStatus: "interested",
      foodSubscriptionFrequency: "weekly",
    );
    final ProviderContainer container = ProviderContainer.test(
      overrides: [
        apartmentsProvider.overrideWith((ref) {
          return Stream.value([testApartment]);
        }),
      ],
    );
    container.listen(
      apartmentsProvider,
      (previous, next) {},
    );
    List<Apartment> receivedApartments = await container.read(
      apartmentsProvider.future,
    );
    expect(receivedApartments.length, 1);
    expect(receivedApartments.first.block, "A");
    expect(receivedApartments.first.doorNumber, 101);
    expect(receivedApartments.first.foodSubscriptionFrequency, "weekly");
  });
}
