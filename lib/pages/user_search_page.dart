import 'package:flutter/material.dart';
import '../database/profile_api.dart';
import 'profile_page.dart';

class UserSearchPage extends StatefulWidget {
  const UserSearchPage({super.key});
  @override
  State<UserSearchPage> createState() => _UserSearchPageState();
}

class _UserSearchPageState extends State<UserSearchPage> {
  final _query = TextEditingController();
  List<String> _results = [];
  bool _loading = false;
  String? _message;
  int _request = 0;
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final request = ++_request;
    final query = _query.text.trim();
    if (query.length < 2) {
      setState(() {
        _loading = false;
        _results = [];
        _message = 'Enter at least two characters.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _message = null;
      _results = [];
    });
    try {
      final results = await ProfileApi.search(query);
      if (mounted && request == _request) {
        setState(() {
          _results = results;
          _message = results.isEmpty ? 'No users found.' : null;
        });
      }
    } catch (_) {
      if (mounted && request == _request) {
        setState(() => _message = 'Search is unavailable. Please try again.');
      }
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Find people')),
        body: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                TextField(
                    controller: _query,
                    maxLength: 20,
                    onSubmitted: (_) => _search(),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                        labelText: 'Search by username',
                        prefixText: '@',
                        suffixIcon: IconButton(
                            tooltip: 'Search',
                            onPressed: _search,
                            icon: const Icon(Icons.search)))),
                const SizedBox(height: 16),
                if (_loading) const LinearProgressIndicator(),
                if (_message != null) Text(_message!),
                Expanded(
                    child: ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (_, index) {
                          final name = _results[index];
                          return ListTile(
                              leading: const CircleAvatar(
                                  child: Icon(Icons.person_outline)),
                              title: Text('@$name'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                      builder: (_) =>
                                          _PublicProfile(username: name))));
                        })),
              ])),
        )),
      );
}

class _PublicProfile extends StatefulWidget {
  const _PublicProfile({required this.username});
  final String username;
  @override
  State<_PublicProfile> createState() => _PublicProfileState();
}

class _PublicProfileState extends State<_PublicProfile> {
  late var _future = ProfileApi.shelf(widget.username);
  @override
  Widget build(BuildContext context) => FutureBuilder(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return ProfilePage(
              publicUsername: widget.username, items: snapshot.data!);
        }
        return Scaffold(
            appBar: AppBar(title: Text('@${widget.username}')),
            body: Center(
                child: snapshot.hasError
                    ? Column(mainAxisSize: MainAxisSize.min, children: [
                        const Text('Could not load this public profile.'),
                        TextButton(
                            onPressed: () => setState(() =>
                                _future = ProfileApi.shelf(widget.username)),
                            child: const Text('Try again')),
                      ])
                    : const CircularProgressIndicator()));
      });
}
