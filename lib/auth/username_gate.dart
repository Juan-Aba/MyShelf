import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../database/profile_api.dart';

class UsernameIdentity extends InheritedWidget {
  const UsernameIdentity(
      {super.key, required this.username, required super.child});
  final String username;
  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UsernameIdentity>()?.username;
  @override
  bool updateShouldNotify(UsernameIdentity old) => username != old.username;
}

/// All verified accounts must claim a unique handle, including existing users.
class UsernameGate extends StatefulWidget {
  const UsernameGate(
      {super.key, required this.user, required this.child, this.lookup});
  final User user;
  final Widget child;
  final Future<String?> Function(User)? lookup;
  @override
  State<UsernameGate> createState() => _UsernameGateState();
}

class _UsernameGateState extends State<UsernameGate> {
  bool _loading = true;
  bool _saving = false;
  String? _username;
  String? _error;
  final _form = GlobalKey<FormState>();
  final _input = TextEditingController();

  @override
  void initState() {
    super.initState();
    _input.text = widget.user.displayName ?? '';
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final username = await (widget.lookup ?? ProfileApi.mine)(widget.user);
      if (mounted) setState(() => _username = username);
    } catch (_) {
      if (mounted) {
        setState(
            () => _error = 'Could not load your profile. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final username = await ProfileApi.claim(widget.user, _input.text);
      if (mounted) setState(() => _username = username);
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_username != null) {
      return UsernameIdentity(username: _username!, child: widget.child);
    }
    return Scaffold(
        body: Center(
            child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _form,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Text('Choose your username',
                      style: TextStyle(fontSize: 28)),
                  const SizedBox(height: 16),
                  const Text(
                      'Your username, shelf, ratings, and reviews will be public. Your email stays private.'),
                  const SizedBox(height: 20),
                  TextFormField(
                      controller: _input,
                      enabled: !_saving,
                      decoration: const InputDecoration(
                          labelText: 'Username',
                          prefixText: '@',
                          helperText: '3–20 letters, numbers, or underscores'),
                      validator: validateUsername),
                  const SizedBox(height: 16),
                  if (_error != null) ...[
                    Text(_error!),
                    TextButton(
                        onPressed: _saving ? null : _load,
                        child: const Text('Retry profile check')),
                  ],
                  ElevatedButton(
                      onPressed: _saving ? null : _save,
                      child: Text(_saving ? 'Saving…' : 'Save username')),
                  TextButton(
                      onPressed: _saving
                          ? null
                          : () async {
                              try {
                                await FirebaseAuth.instance.signOut();
                              } catch (_) {
                                if (mounted) {
                                  setState(() => _error =
                                      'Could not sign out. Please try again.');
                                }
                              }
                            },
                      child: const Text('Log out')),
                ])),
      ),
    )));
  }
}
