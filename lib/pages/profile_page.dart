import '../database/database_utils.dart';
import 'package:flutter/material.dart';
import '../database/shelf_store.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../auth/username_gate.dart';
import '../auth/auth_session.dart';
import '../models/shelf_item.dart';
import '../widgets/visual_shelf.dart';
import 'browse_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.items = const [], this.publicUsername});
  final List<ShelfItem> items;
  final String? publicUsername;
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  ShelfMediaType? _category;
  List<ShelfItem> _shelfItems = [];
  bool _isLoading = false;
  String? _loadError;
  String? _loadedUserId;
  String? _loadedUserName;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.publicUsername != null) return;

    final user = AuthSession.userOf(context);
    final userName = user?.displayName?.trim();
    if (user == null ||
        (_loadedUserId == user.uid && _loadedUserName == userName)) {
      return;
    }

    _loadedUserId = user.uid;
    _loadedUserName = userName;
    _loadShelf(user);
  }

  Future<void> _loadShelf(User user) async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final items = await ShelfStore.read(user);
      final legacyName = user.displayName?.trim();
      if (legacyName != null && legacyName.isNotEmpty) {
        final legacy = await ApiService.getUserShelf(userName: legacyName);
        for (final item in legacy) {
          if (!items.any(item.sameTitle)) items.add(item);
        }
      }
      if (mounted && _loadedUserId == user.uid) {
        setState(() {
          _shelfItems = items;
        });
      }
    } catch (error) {
      if (mounted && _loadedUserId == user.uid) {
        setState(() {
          _loadError = error.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted && _loadedUserId == user.uid) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _browse() async {
    await Navigator.push(
        context, MaterialPageRoute<void>(builder: (_) => const BrowsePage()));
    if (!mounted || widget.publicUsername != null) return;
    final user = AuthSession.userOf(context);
    if (user != null) await _loadShelf(user);
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthSession.userOf(context);
    final name = user?.displayName?.trim();
    final displayName = widget.publicUsername ??
        UsernameIdentity.of(context) ??
        (name == null || name.isEmpty ? 'My Profile' : name);
    final items = widget.publicUsername != null || user == null
        ? widget.items
        : _shelfItems;
    final visible = items
        .where((item) => _category == null || item.type == _category)
        .toList();
    return Scaffold(
        body: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
      final compact = constraints.maxWidth < 600;
      return SingleChildScrollView(
        padding:
            EdgeInsets.symmetric(horizontal: compact ? 20 : 48, vertical: 28),
        child: Center(
            child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              TextButton(
                  onPressed: () =>
                      Navigator.popUntil(context, (route) => route.isFirst),
                  style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      foregroundColor: const Color(0xFFF0E3D7)),
                  child: const Text('MyShelf',
                      style: TextStyle(
                          fontSize: 25, fontWeight: FontWeight.w700))),
              const Spacer(),
              TextButton.icon(
                  onPressed: _browse,
                  icon: const Icon(Icons.explore_outlined, size: 18),
                  label: const Text('Browse')),
            ]),
            const SizedBox(height: 36),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                  width: compact ? 58 : 76,
                  height: compact ? 58 : 76,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF3A3028),
                      border: Border.all(color: const Color(0xFF715840))),
                  child: const Icon(Icons.person_outline_rounded,
                      size: 34, color: Color(0xFFD6B48F))),
              const SizedBox(width: 20),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(displayName,
                        style: TextStyle(
                            fontSize: compact ? 25 : 32,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -.6)),
                    const SizedBox(height: 4),
                    Text(
                        widget.publicUsername != null ? '@' : user?.email ?? '',
                        style: const TextStyle(
                            color: Color(0xFFB5AAA0), fontSize: 13)),
                    const SizedBox(height: 12),
                  ])),
            ]),
            const SizedBox(height: 28),
            Wrap(
                spacing: 28,
                runSpacing: 12,
                children: ShelfMediaType.values
                    .map((type) =>
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(
                              '${items.where((item) => item.type == type).length}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 18,
                                  color: Color(0xFFE3C29B))),
                          const SizedBox(width: 7),
                          Text(type.label,
                              style: const TextStyle(
                                  color: Color(0xFFB5AAA0), fontSize: 13)),
                        ]))
                    .toList()),
            const SizedBox(height: 30),
            const Divider(color: Color(0xFF3A322C)),
            const SizedBox(height: 26),
            Wrap(
                spacing: 16,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                      widget.publicUsername == null ? 'My Shelf' : '@\'s Shelf',
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -.5)),
                  Text('${items.length} collected',
                      style: const TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.3,
                          color: Color(0xFFB5AAA0))),
                ]),
            const SizedBox(height: 6),
            const SizedBox(height: 20),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _filter('All', null),
              ...ShelfMediaType.values.map((type) => _filter(type.label, type)),
            ]),
            const SizedBox(height: 24),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else if (_loadError != null)
              Center(
                child: Column(
                  children: [
                    Text(_loadError!),
                    TextButton(
                      onPressed: user == null ? null : () => _loadShelf(user),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              )
            else
              VisualShelf(
                items: visible,
                emptyTitle: items.isEmpty
                    ? 'Your shelf is empty.'
                    : 'No ${_category?.label.toLowerCase() ?? 'titles'} here yet.',
                emptyMessage: items.isEmpty
                    ? 'A little space for the stories that stay with you.'
                    : 'Your other stories are waiting on the All shelf.',
                emptyAction: items.isEmpty
                    ? TextButton.icon(
                        onPressed: _browse,
                        icon: const Icon(Icons.add, size: 17),
                        label: const Text('Discover something good'))
                    : TextButton(
                        onPressed: () => setState(() => _category = null),
                        child: const Text('View all')),
              ),
            const SizedBox(height: 16),
          ]),
        )),
      );
    })));
  }

  Widget _filter(String label, ShelfMediaType? category) => ChoiceChip(
        label: Text(label),
        selected: _category == category,
        onSelected: (_) => setState(() => _category = category),
        showCheckmark: false,
        selectedColor: const Color(0xFF604731),
        backgroundColor: const Color(0xFF24211E),
        side: BorderSide(
            color: _category == category
                ? const Color(0xFF947151)
                : const Color(0xFF494038)),
        labelStyle: TextStyle(
            color: _category == category
                ? const Color(0xFFF5E2CC)
                : const Color(0xFFBFB4AA),
            fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      );
}
