import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myshelf/auth/auth_form.dart';
import 'package:myshelf/main.dart';

class TestUser extends Fake implements User {
  @override
  String get uid => 'test-user';
  @override
  String get displayName => 'Test Reader';
  @override
  String get email => 'reader@example.com';
  @override
  bool get emailVerified => true;
}

void main() {
  testWidgets('Login rejects missing credentials', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthForm()));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('Signup rejects mismatched passwords', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthForm(signUp: true)));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'reader');
    await tester.enterText(fields.at(1), 'reader@example.com');
    await tester.enterText(fields.at(2), 'longpassword');
    await tester.enterText(fields.at(3), 'differentpassword');
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump();
    expect(find.text('Passwords must match.'), findsOneWidget);
  });

  testWidgets('Guest starts at Home and My Shelf opens login', (tester) async {
    await tester.pumpWidget(MyShelfApp(
        profileLookup: (_) async => 'reader',
        userChanges: Stream<User?>.value(null)));
    await tester.pumpAndSettle();
    expect(find.text('Your favorites in Your shelf.'), findsOneWidget);
    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('Log out'), findsNothing);
    await tester.tap(find.text('My Shelf'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Guest Browse opens without a login prompt', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1400, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MyShelfApp(
        profileLookup: (_) async => 'reader',
        userChanges: Stream<User?>.value(null)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Browse'));
    await tester.pumpAndSettle();
    expect(find.text('Explore Media'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);
    await tester.tap(find.text('My Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });
  testWidgets('Signed-in My Shelf opens the profile', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MyShelfApp(
        profileLookup: (_) async => 'reader',
        userChanges: Stream<User?>.value(TestUser())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Shelf'));
    await tester.pumpAndSettle();
    expect(find.text('reader'), findsOneWidget);
    expect(find.text('reader@example.com'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });
  testWidgets('Logout discards protected navigation stack', (tester) async {
    final users = StreamController<User?>();
    addTearDown(users.close);
    await tester.pumpWidget(MyShelfApp(
        profileLookup: (_) async => 'reader', userChanges: users.stream));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    users.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Your favorites in Your shelf.'), findsOneWidget);
    users.add(TestUser());
    await tester.pumpAndSettle();
    expect(find.text('Open My Shelf'), findsOneWidget);
    final context = tester.element(find.text('Open My Shelf'));
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Protected content'))));
    await tester.pumpAndSettle();
    users.add(null);
    await tester.pumpAndSettle();
    expect(find.text('Protected content'), findsNothing);
    expect(find.text('Your favorites in Your shelf.'), findsOneWidget);
    expect(
        Navigator.of(tester.element(find.text('Your favorites in Your shelf.')))
            .canPop(),
        isFalse);
  });
}
