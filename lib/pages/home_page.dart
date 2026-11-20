import 'user_search_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../auth/auth_form.dart';
import 'browse_page.dart';
import '../auth/auth_session.dart';
import 'login_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
            child: Column(children: [
          Padding(
              padding: const EdgeInsets.all(20),
              child: Wrap(
                spacing: 20,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text('MyShelf',
                      style:
                          TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
                  TextButton(onPressed: () {}, child: const Text('Home')),
                  TextButton(
                      onPressed: () => _open(context, const BrowsePage()),
                      child: const Text('Browse')),
                  TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/shelf'),
                      child: const Text('My Shelf')),
                  TextButton(
                      onPressed: () => _open(context, const UserSearchPage()),
                      child: const Text('Find people')),
                  if (AuthSession.userOf(context) == null)
                    ElevatedButton(
                        onPressed: () => _open(context, const LoginPage()),
                        child: const Text('Login'))
                  else
                    ElevatedButton(
                        onPressed: () async {
                          try {
                            await FirebaseAuth.instance.signOut();
                          } catch (error) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(authError(error))));
                            }
                          }
                        },
                        child: const Text('Log out')),
                ],
              )),
          Expanded(
              child: Center(
                  child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Your favorites in Your shelf.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),
              const Text('Keep track of the movies, shows, and books you love.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 20)),
              const SizedBox(height: 30),
              ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/shelf'),
                  child: const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                      child: Text('Open My Shelf',
                          style: TextStyle(fontSize: 18)))),
            ]),
          ))),
        ])),
      );
}
