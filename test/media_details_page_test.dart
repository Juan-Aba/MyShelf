import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myshelf/pages/media_details_page.dart';

void main() {
  testWidgets('guest cannot save a personal shelf entry', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaDetailsPage(
          type: 'Book',
          name: 'Example',
          description: 'An example description.',
          creatorLabel: 'Author',
          creator: 'A. Author',
          year: 2025,
          pictureUrl: '',
        ),
      ),
    );

    expect(find.text('Score'), findsOneWidget);
    expect(find.text('Sign in to save'), findsOneWidget);
    expect(tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed, isNull);
  });
}
