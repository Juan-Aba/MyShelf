import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

String authError(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'email-already-in-use' =>
        'An account already uses this email. Try logging in.',
      'invalid-email' => 'Enter a valid email address.',
      'weak-password' => 'Choose a stronger password.',
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        'The email or password is incorrect.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'network-request-failed' => 'Check your connection and try again.',
      'user-disabled' => 'This account has been disabled.',
      _ => 'Unable to complete the request. Please try again.',
    };
  }
  return 'Unable to connect. Please try again.';
}

class AuthForm extends StatefulWidget {
  const AuthForm({super.key, this.signUp = false});
  final bool signUp;
  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _username = TextEditingController();
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _username.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) =>
      RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter a valid email address.';

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final auth = FirebaseAuth.instance;
      final username = _username.text.trim();
      if (widget.signUp) {
        final credential = await auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        // Finish updating the name even if the auth gate has removed the form.
        await credential.user!.updateDisplayName(username);
      } else {
        await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
      }
    } catch (error) {
      if (mounted) setState(() => _message = authError(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_validateEmail(_email.text) != null) {
      setState(
          () => _message = 'Enter your email above to reset your password.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: _email.text.trim());
      if (mounted) {
        setState(() => _message =
            'If an account matches that email, a password reset link will be sent.');
      }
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
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
                key: _form,
                child: AutofillGroup(
                    child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('MyShelf',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 40, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Text(widget.signUp ? 'Create your account' : 'Welcome back',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 24),
                    if (widget.signUp) ...[
                      TextFormField(
                          controller: _username,
                          enabled: !_busy,
                          decoration:
                              const InputDecoration(labelText: 'Username'),
                          autofillHints: const [AutofillHints.nickname],
                          validator: (value) => (value?.trim().length ?? 0) < 3
                              ? 'Use at least 3 characters.'
                              : null),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                        controller: _email,
                        enabled: !_busy,
                        decoration: const InputDecoration(labelText: 'Email'),
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        validator: _validateEmail),
                    const SizedBox(height: 16),
                    TextFormField(
                        controller: _password,
                        enabled: !_busy,
                        obscureText: true,
                        decoration:
                            const InputDecoration(labelText: 'Password'),
                        autofillHints: [
                          widget.signUp
                              ? AutofillHints.newPassword
                              : AutofillHints.password
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Enter your password.';
                          }
                          if (widget.signUp && value.length < 8) {
                            return 'Use at least 8 characters.';
                          }
                          return null;
                        }),
                    if (widget.signUp) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                          enabled: !_busy,
                          obscureText: true,
                          decoration: const InputDecoration(
                              labelText: 'Confirm Password'),
                          validator: (value) => value != _password.text
                              ? 'Passwords must match.'
                              : null),
                    ],
                    if (_message != null)
                      Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(_message!)),
                    const SizedBox(height: 24),
                    ElevatedButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_busy
                            ? 'Please wait…'
                            : widget.signUp
                                ? 'Create Account'
                                : 'Login')),
                    if (!widget.signUp)
                      TextButton(
                          onPressed: _busy ? null : _resetPassword,
                          child: const Text('Forgot password?')),
                    TextButton(
                        onPressed: _busy
                            ? null
                            : () {
                                Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute<void>(
                                        builder: (_) =>
                                            AuthForm(signUp: !widget.signUp)));
                              },
                        child: Text(widget.signUp
                            ? 'Already have an account? Login'
                            : "Don't have an account? Sign up")),
                  ],
                ))),
          ),
        )),
      );
}
