import 'auth/username_gate.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'auth/auth_session.dart';
import 'firebase_options.dart';
import 'pages/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    runApp(const MyShelfApp());
  } catch (_) {
    runApp(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: Padding(
      padding: EdgeInsets.all(24),
      child: Text(
          'MyShelf could not connect to authentication. If you are setting up the app, follow docs/firebase-setup.md. Otherwise try restarting the app.'),
    )))));
  }
}

class MyShelfApp extends StatelessWidget {
  const MyShelfApp({super.key, this.userChanges, this.profileLookup});
  final Stream<User?>? userChanges;
  final Future<String?> Function(User)? profileLookup;

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
        stream: userChanges ?? FirebaseAuth.instance.userChanges(),
        builder: (context, snapshot) {
          final user = snapshot.data;
          final waiting = snapshot.connectionState == ConnectionState.waiting;
          // Replacing the navigator discards protected routes on logout, including
          // routes opened above HomePage. No back button can reopen that session.
          return AuthSession(
              user: user,
              child: MaterialApp(
                key: ValueKey('${user?.uid}:${user?.emailVerified}:$waiting'),
                title: 'MyShelf',
                debugShowCheckedModeBanner: false,
                theme: ThemeData(
                  brightness: Brightness.dark,
                  colorScheme: ColorScheme.fromSeed(
                      seedColor: Colors.brown, brightness: Brightness.dark),
                  scaffoldBackgroundColor: const Color(0xFF1E1E1E),
                ),
                builder: (context, child) => user != null && user.emailVerified
                    ? UsernameGate(
                        key: ValueKey(user.uid),
                        user: user,
                        lookup: profileLookup,
                        child: child!)
                    : child!,
                routes: {'/shelf': (_) => const ShelfAccess()},
                home: waiting
                    ? const Scaffold(
                        body: Center(child: CircularProgressIndicator()))
                    : const HomePage(),
              ));
        },
      );
}
