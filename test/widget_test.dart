import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:country_search_app/main.dart';

void main() {
  testWidgets('App starts and displays title and search field', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CountryApp());

    // Verify that the title 'Country' is displayed.
    expect(find.text('Country'), findsOneWidget);

    // Verify that the search input field is present.
    expect(find.byType(TextField), findsOneWidget);
  });
}

