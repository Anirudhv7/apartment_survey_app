import 'package:apartment_survey_app/features/main_screen/application/apartment/services/apratment_services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:apartment_survey_app/features/main_screen/application/apartment/apartment.dart';

final Provider<ApartmentServices> apartmentServicesProvider =
    Provider<ApartmentServices>((ref) => throw UnimplementedError());

final StreamProvider<List<Apartment>> apartmentsProvider =
    StreamProvider.autoDispose<List<Apartment>>(
      (ref) => ref.watch(apartmentServicesProvider).watchApartments(),
    );
