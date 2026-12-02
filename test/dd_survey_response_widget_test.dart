import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:apartment_survey_app/features/main_screen/presentation/widgets/dd_survey_response_widget.dart';

void main() {
  //Widget Testing
  testWidgets(
    "Dropdown displays the initial selected filter",
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DropDownSurveyResponse(
              selectedFilter: "all",
              onFilterChanged: (value) {},
            ),
          ),
        ),
      );
      expect(find.text("All Apartments"), findsOneWidget);
    },
  );

  testWidgets("Selecting Interested triggers the correct callback", (
    tester,
  ) async {
    String? receivedFilter;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DropDownSurveyResponse(
            selectedFilter: "all",
            onFilterChanged: (value) {
              receivedFilter = value;
            },
          ),
        ),
      ),
    );
    // Checking if all the Dropdown widget is actually working

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    expect(find.text("Interested"), findsOneWidget);
    await tester.tap(find.text("Interested"));
    expect(receivedFilter, "interested");
  });
}
