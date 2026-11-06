import 'shelf_fixtures.dart';


import 'package:flutter/material.dart';


import 'package:flutter_test/flutter_test.dart';

import 'package:myshelf/pages/profile_page.dart';
import 'package:myshelf/widgets/visual_shelf.dart';

Widget app(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF1E1E1E),
          colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.brown, brightness: Brightness.dark)),
      home: child,
    );

void main() {
  testWidgets('Sample shelf distinguishes a dislike from no reaction', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1240));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(app(const ProfilePage(items: shelfPreviewItems)));
    for (final item in shelfPreviewItems) {
      await tester.tap(find.text(item.title.toUpperCase()));
      await tester.pumpAndSettle();
      expect(find.text('Status: ${item.status}'), findsOneWidget);
      if (item.review != null) expect(find.text(item.review!), findsOneWidget);
      if (item.liked != null) expect(find.text(item.liked! ? 'Liked' : 'Disliked'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
    }
  });
  testWidgets('Category filters change the displayed collection',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1240));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(app(const ProfilePage(items: shelfPreviewItems)));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Books'));
    await tester.pumpAndSettle();
    expect(find.text('1984'), findsOneWidget);
    expect(find.text('DUNE'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('DUNE'), findsOneWidget);
    await tester.tap(find.text('DUNE'));
    await tester.pumpAndSettle();
    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('9 / 10'), findsOneWidget);
  });

  for (final width in [360.0, 1200.0]) {
    testWidgets('Shelf fits a $width pixel screen', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 1100));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(app(const ProfilePage(items: shelfPreviewItems)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(VisualShelf), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, 'TV Shows'));
      await tester.pumpAndSettle();
      expect(find.text('DUNE'), findsNothing);
      expect(find.text('SEVERANCE'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

}

