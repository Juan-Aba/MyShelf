import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../pages/login_page.dart';
import '../pages/profile_page.dart';
import 'verification_page.dart';

class AuthSession extends InheritedWidget {
  const AuthSession({super.key, required this.user, required super.child});
  final User? user;
  static User? userOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthSession>()?.user;
  @override
  bool updateShouldNotify(AuthSession oldWidget) => true;
}

/// Personal pages require a verified account; the catalog stays public.
class ShelfAccess extends StatelessWidget {
  const ShelfAccess({super.key});
  @override
  Widget build(BuildContext context) {
    final user = AuthSession.userOf(context);
    if (user == null) return const LoginPage();
    if (!user.emailVerified) return const VerificationPage();
    return const ProfilePage();
  }
}
