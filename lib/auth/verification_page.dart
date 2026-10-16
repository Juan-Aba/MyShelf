import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'auth_form.dart';

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key});
  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  bool _busy = false;
  String? _message;

  Future<void> _perform(Future<void> Function() action, String message) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
      if (mounted) setState(() => _message = message);
    } catch (error) {
      if (mounted) setState(() => _message = authError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
          body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('Verify your email', style: TextStyle(fontSize: 28)),
              const SizedBox(height: 16),
              Text(
                  'Send a verification link to ${FirebaseAuth.instance.currentUser?.email ?? 'your email'}, then open it to activate your account.'),
              const SizedBox(height: 20),
              ElevatedButton(
                  onPressed: _busy
                      ? null
                      : () => _perform(
                          () => FirebaseAuth.instance.currentUser!
                              .sendEmailVerification(),
                          'Verification email sent. Check your inbox and spam folder.'),
                  child: const Text('Send verification email')),
              TextButton(
                  onPressed: _busy
                      ? null
                      : () => _perform(() async {
                            await FirebaseAuth.instance.currentUser
                                ?.getIdToken(true);
                            await FirebaseAuth.instance.currentUser!.reload();
                          }, 'If you have verified your email, your account will open. Otherwise check your inbox.'),
                  child: const Text('I have verified my email')),
              TextButton(
                  onPressed: _busy
                      ? null
                      : () =>
                          _perform(() => FirebaseAuth.instance.signOut(), ''),
                  child: const Text('Log out')),
              if (_message != null) Text(_message!),
            ]),
          ),
        ),
      ));
}
