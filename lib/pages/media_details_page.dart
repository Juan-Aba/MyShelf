import 'package:flutter/material.dart';
import '../database/shelf_store.dart';
import '../auth/auth_session.dart';
import '../models/shelf_item.dart';

class MediaDetailsPage extends StatefulWidget {
  const MediaDetailsPage({
    super.key,

    required this.type,
    required this.name,
    required this.description,
    required this.creatorLabel,
    required this.creator,
    required this.year,
    required this.pictureUrl,
  });

  final String type;
  final String name;
  final String description;
  final String creatorLabel;
  final String creator;
  final int year;
  final String pictureUrl;


  @override
  State<MediaDetailsPage> createState() => _MediaDetailsPageState();
}

class _MediaDetailsPageState extends State<MediaDetailsPage> {
  bool _isSaving = false;
  final _review = TextEditingController();

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = AuthSession.userOf(context);
    if (user == null || !user.emailVerified || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      await ShelfStore.save(user, ShelfItem(
        title: widget.name, creator: widget.creator,
        type: widget.type == 'Book' ? ShelfMediaType.book :
          widget.type == 'Movie' ? ShelfMediaType.movie : ShelfMediaType.tv,
        coverUrl: widget.pictureUrl, color: const Color(0xFF5C4230),
        review: _review.text.trim(), rating: _score, status: _status, liked: _liked,
      ));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved to My Shelf')));
      Navigator.pop(context);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your entry. Your draft is still here.')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
  int? _score;
  String? _status;
  bool? _liked;

  Widget _reaction(String label, bool value, IconData icon) {
    final selected = _liked == value;
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        backgroundColor:
            selected ? Theme.of(context).colorScheme.secondaryContainer : null,
        minimumSize: const Size(128, 46),
      ),
      onPressed: () => setState(() => _liked = selected ? null : value),
      icon: Icon(selected ? Icons.check : icon, size: 18),
      label: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final book = widget.type.toLowerCase() == 'book';
    final statuses = [
      book ? 'Want to read' : 'Want to watch',
      book ? 'Reading' : 'Watching',
      'Completed',
      'Stopped'
    ];
    final fallback = Container(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff8a6647), Color(0xff362924)])),
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(book ? Icons.menu_book_outlined : Icons.movie_outlined,
            color: Colors.white70),
        const Spacer(),
        Text(widget.name,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                color: Colors.white, fontFamily: 'serif', fontSize: 20)),
      ]),
    );
    final poster = Transform.rotate(
        angle: -.13,
        child: Container(
          width: 120,
          height: 166,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black45, blurRadius: 12, offset: Offset(3, 6))
              ]),
          child: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: widget.pictureUrl.isEmpty
                  ? fallback
                  : Image.network(widget.pictureUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, error, stack) => fallback)),
        ));
    final fields = Wrap(spacing: 12, runSpacing: 12, children: [
      SizedBox(
          width: 135,
          child: DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                  labelText: 'Score', border: OutlineInputBorder()),
              hint: const Text('Not rated'),
              isExpanded: true,
              initialValue: _score,
              items: [
                for (var n = 1; n <= 10; n++)
                  DropdownMenuItem(value: n, child: Text('$n / 10'))
              ],
              onChanged: (n) => setState(() => _score = n))),
      SizedBox(
          width: 170,
          child: DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                  labelText: 'Status', border: OutlineInputBorder()),
              hint: const Text('Select status'),
              isExpanded: true,
              initialValue: _status,
              items: [
                for (final s in statuses)
                  DropdownMenuItem(value: s, child: Text(s))
              ],
              onChanged: (s) => setState(() => _status = s))),
    ]);
    final review = TextField(controller: _review,
        minLines: 4,
        maxLines: 8,
        decoration: InputDecoration(
            labelText: 'Your review',
            alignLabelWithHint: true,
            hintText: 'What stayed with you?',
            floatingLabelBehavior: FloatingLabelBehavior.always,
            filled: true,
            fillColor: colors.surface,
            border: const OutlineInputBorder()));
    final like = _reaction('Like', true, Icons.thumb_up_outlined);
    final dislike = _reaction('Dislike', false, Icons.thumb_down_outlined);
    return Dialog(
      constraints: const BoxConstraints(maxWidth: 680),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(padding: const EdgeInsets.fromLTRB(24, 8, 8, 8),
          child: Row(children: [
            Expanded(child: Text('Rate and review', style: theme.textTheme.titleLarge)),
            IconButton(tooltip: 'Close', icon: const Icon(Icons.close),
              onPressed: () => Navigator.maybePop(context)),
          ])),
        const Divider(height: 1),
        Flexible(child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(builder: (context, constraints) {
                final narrow = constraints.maxWidth < 480;
                final info = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.type,
                          style: theme.textTheme.labelLarge
                              ?.copyWith(color: colors.primary)),
                      Text(widget.name, style: theme.textTheme.headlineMedium),
                      Text(
                          '${widget.creatorLabel}: ${widget.creator} · ${widget.year}'),
                      const SizedBox(height: 20),
                      fields,
                    ]);
                return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (narrow) ...[
                        Center(child: poster),
                        const SizedBox(height: 24),
                        info
                      ] else
                        Row(children: [
                          Padding(
                              padding: const EdgeInsets.all(12), child: poster),
                          const SizedBox(width: 20),
                          Expanded(child: info)
                        ]),
                      const SizedBox(height: 28),
                      if (narrow) ...[
                        review,
                        const SizedBox(height: 12),
                        Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [like, dislike])
                      ] else
                        Row(children: [
                          Expanded(child: review),
                          const SizedBox(width: 16),
                          Column(children: [
                            like,
                            const SizedBox(height: 8),
                            dislike
                          ])
                        ]),
                      const SizedBox(height: 8),
                      Text(
                          'Unsaved changes are discarded when you close this dialog.',
                          style: theme.textTheme.bodySmall),
                      const Divider(height: 32),
                      Text(widget.description),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: AuthSession.userOf(context)?.emailVerified == true && !_isSaving ? _save : null,
                        icon: const Icon(Icons.bookmark_add_outlined),
                        label: Text(AuthSession.userOf(context) == null ? 'Sign in to save' :
                          AuthSession.userOf(context)?.emailVerified != true ? 'Verify your email to save' :
                          _isSaving ? 'Saving…' : 'Save to My Shelf')),
                    ]);
              }),
        )),
      ]),
    );
  }
}


