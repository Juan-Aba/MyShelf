import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myshelf/auth/auth_session.dart';
import 'package:myshelf/auth/username_gate.dart';
import 'package:myshelf/database/profile_api.dart';
import 'package:myshelf/pages/profile_page.dart';

class _User extends Fake implements User {
  @override
  String get uid => 'existing-user';
  @override
  String get displayName => 'Old Name';
  @override
  String get email => 'private@example.com';
}

void main() {
  test('Username format is shared by signup and setup', () {
    expect(validateUsername('reader_12'), isNull);
    for (final invalid in ['ab', 'has spaces', 'name@email.com', 'a' * 21]) {
      expect(validateUsername(invalid), isNotNull);
    }
  });

  testWidgets('Existing account without a handle must choose one',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: UsernameGate(
            user: _User(),
            lookup: (_) async => null,
            child: const Text('Private app'))));
    await tester.pumpAndSettle();
    expect(find.text('Choose your username'), findsOneWidget);
    expect(find.text('Private app'), findsNothing);
    await tester.enterText(find.byType(TextFormField), 'ab');
    await tester.tap(find.text('Save username'));
    await tester.pump();
    expect(find.text('Use 3–20 letters, numbers, or underscores.'),
        findsOneWidget);
  });

  testWidgets('Existing username opens app, network error allows retry',
      (tester) async {
    var calls = 0;
    await tester.pumpWidget(MaterialApp(
        home: UsernameGate(
            user: _User(),
            lookup: (_) async {
              if (++calls == 1) throw Exception('offline');
              return 'reader';
            },
            child: const Text('App content'))));
    await tester.pumpAndSettle();
    expect(find.text('App content'), findsNothing);
    await tester.tap(find.text('Retry profile check'));
    await tester.pumpAndSettle();
    expect(find.text('App content'), findsOneWidget);
  });

  testWidgets(
      'Public profile never displays viewer email or loads viewer shelf',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(AuthSession(
        user: _User(),
        child: const MaterialApp(
            home: ProfilePage(publicUsername: 'someone_else'))));
    await tester.pumpAndSettle();
    expect(find.text('someone_else'), findsOneWidget);
    expect(find.text('private@example.com'), findsNothing);
    expect(find.text('Old Name'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
