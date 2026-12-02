import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:apartment_survey_app/features/main_screen/application/apartment/apartment.dart';
import 'package:apartment_survey_app/features/main_screen/presentation/screens/apartment_providers.dart';
import 'package:apartment_survey_app/features/main_screen/presentation/screens/survey_screens.dart';

void main() {
  testWidgets(
    "SurveyScreen filters apartments by survey response",
    (tester) async {
      final Apartment apartment1 = Apartment(
        block: "A",
        doorNumber: 101,
        status: "interested",
      );
      final Apartment apartment2 = Apartment(
        block: "A",
        doorNumber: 102,
        status: "not_interested",
      );
      final Apartment apartment3 = Apartment(
        block: "B",
        doorNumber: 201,
        status: "no_answer",
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            apartmentsProvider.overrideWith((ref) {
              return Stream.value([apartment1, apartment2, apartment3]);
            }),
          ],
          child: MaterialApp(
            home: SurveyScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text("A - 101"), findsOneWidget);
      expect(find.text("A - 102"), findsOneWidget);
      expect(find.text("B - 201"), findsOneWidget);
    },
  );
}
