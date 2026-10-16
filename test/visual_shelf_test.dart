import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myshelf/models/shelf_item.dart';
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
  testWidgets('Empty shelf has no sample titles until preview is opened',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1240));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(app(const ProfilePage()));
    expect(find.text('Your shelf is empty.'), findsOneWidget);
    expect(find.text('DUNE'), findsNothing);
    await tester.ensureVisible(find.text('Preview a filled shelf'));
    await tester.tap(find.text('Preview a filled shelf'));
    await tester.pumpAndSettle();
    expect(find.text('DUNE'), findsOneWidget);
    expect(find.textContaining('Preview only'), findsOneWidget);
    await tester.ensureVisible(find.text('Exit preview'));
    await tester.tap(find.text('Exit preview'));
    await tester.pumpAndSettle();
    expect(find.text('Your shelf is empty.'), findsOneWidget);
    expect(find.text('DUNE'), findsNothing);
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

  if (const bool.fromEnvironment('CAPTURE_SHELF')) {
    testWidgets('Capture shelf preview', (tester) async {
      await tester.runAsync(() async {
        final loader = FontLoader('Roboto');
        loader.addFont(Future.value(ByteData.sublistView(
            await File('C:/Windows/Fonts/segoeui.ttf').readAsBytes())));
        await loader.load();
        final serif = FontLoader('Georgia');
        serif.addFont(Future.value(ByteData.sublistView(
            await File('C:/Windows/Fonts/georgia.ttf').readAsBytes())));
        await serif.load();
        final icons = FontLoader('MaterialIcons');
        icons.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
        await icons.load();
      });
      await tester.binding.setSurfaceSize(const Size(1200, 1240));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final key = GlobalKey();
      await tester.pumpWidget(
          RepaintBoundary(key: key, child: app(const ProfilePage())));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preview a filled shelf'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory('build/shelf-previews').create(recursive: true);
        await File('build/shelf-previews/desktop.png')
            .writeAsBytes(data!.buffer.asUint8List());
        image.dispose();
      });
    });
  }
}
