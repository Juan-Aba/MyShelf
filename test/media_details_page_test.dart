import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myshelf/pages/media_details_page.dart';

void main() {
  testWidgets('shelf button toggles its label', (tester) async {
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
    expect(find.text('Add to shelf'), findsOneWidget);

    await tester.tap(find.text('Add to shelf'));
    await tester.pump();

    expect(find.text('Remove from shelf'), findsOneWidget);
  });
}
