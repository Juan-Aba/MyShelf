import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/shelf_item.dart';

const _muted = Color(0xFFB7AAA0);

class VisualShelf extends StatelessWidget {
  const VisualShelf(
      {super.key,
      required this.items,
      this.emptyTitle = 'Your shelf is empty.',
      this.emptyMessage = 'A little space for the stories that stay with you.',
      this.emptyAction});
  final List<ShelfItem> items;
  final String emptyTitle;
  final String emptyMessage;
  final Widget? emptyAction;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final columns = ((constraints.maxWidth - 32) / 156).floor().clamp(1, 6);
        final rows = math.max(2, (items.length / columns).ceil());
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 24, 12, 28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF42352E)),
            gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF282320), Color(0xFF201D1B)]),
          ),
          child: Column(
              children: List.generate(rows, (row) {
            final rowItems = items.skip(row * columns).take(columns).toList();
            return Padding(
              padding: EdgeInsets.only(top: row == 0 ? 0 : 30),
              child: Column(children: [
                if (items.isEmpty && row == 0)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 216),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 20),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.auto_stories_outlined,
                                size: 30, color: Color(0xFFC9A47E)),
                            const SizedBox(height: 14),
                            Text(emptyTitle,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 20, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 8),
                            Text(emptyMessage,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    color: _muted, height: 1.5)),
                            if (emptyAction != null) ...[
                              const SizedBox(height: 12),
                              emptyAction!
                            ],
                          ]),
                    ),
                  )
                else
                  SizedBox(
                    height: rowItems.isEmpty ? 126 : 216,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(
                          columns,
                          (index) => Expanded(
                                child: index < rowItems.length
                                    ? Align(
                                        alignment: Alignment.bottomCenter,
                                        child:
                                            _ShelfCover(item: rowItems[index]))
                                    : const SizedBox.shrink(),
                              )),
                    ),
                  ),
                const _WoodenLedge(),
              ]),
            );
          })),
        );
      });
}

class _WoodenLedge extends StatelessWidget {
  const _WoodenLedge();
  @override
  Widget build(BuildContext context) => Container(
        height: 24,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(3),
          boxShadow: const [
            BoxShadow(
                color: Color(0x99000000), blurRadius: 16, offset: Offset(0, 13))
          ],
        ),
        child: ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: CustomPaint(
                painter: _WoodPainter(),
                size: const Size(double.infinity, 24))),
      );
}

class _WoodPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFAA7D55),
              Color(0xFF795336),
              Color(0xFF68442D),
              Color(0xFF3E291D)
            ],
            stops: [0, .24, .8, 1],
          ).createShader(rect));
    final grain = Paint()
      ..color = const Color(0x24512F19)
      ..strokeWidth = .7
      ..style = PaintingStyle.stroke;
    for (var line = 0; line < 12; line++) {
      final path = Path();
      for (var x = 0.0; x <= size.width; x += 4) {
        final y = 5 + line * 1.5 + math.sin(x / 85 + line * 1.9) * .7;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(path, grain);
    }
    canvas.drawLine(
        const Offset(0, 1),
        Offset(size.width, 1),
        Paint()
          ..color = const Color(0x77EBC9A0)
          ..strokeWidth = 1);
    canvas.drawLine(
        const Offset(0, 5),
        Offset(size.width, 5),
        Paint()
          ..color = const Color(0x66412618)
          ..strokeWidth = 1);
  }

  @override
  bool shouldRepaint(_WoodPainter oldDelegate) => false;
}

class _ShelfCover extends StatefulWidget {
  const _ShelfCover({required this.item});
  final ShelfItem item;
  @override
  State<_ShelfCover> createState() => _ShelfCoverState();
}

class _ShelfCoverState extends State<_ShelfCover> {
  bool _highlighted = false;
  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Semantics(
      button: true,
      label:
          '${item.title}, ${item.type.label}${item.rating == null ? '' : ', rated ${item.rating} out of 10'}',
      child: Tooltip(
        message: '${item.title} · ${item.creator}',
        child: SizedBox(
          width: 126,
          height: 196,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            transform: Matrix4.translationValues(0, _highlighted ? -6 : 0, 0),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: .55),
                      blurRadius: _highlighted ? 20 : 9,
                      offset: const Offset(5, 4))
                ]),
            child: Material(
              color: item.color,
              borderRadius: BorderRadius.circular(4),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onHover: (value) => setState(() => _highlighted = value),
                onFocusChange: (value) => setState(() => _highlighted = value),
                onTap: () => showDialog<void>(
                    context: context, builder: (_) => _ItemDialog(item: item)),
                child: Stack(fit: StackFit.expand, children: [
                  _CoverArt(item: item),
                  IgnorePointer(
                      child: DecoratedBox(
                          decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.black.withValues(alpha: .35),
                      Colors.white.withValues(alpha: .12),
                      Colors.transparent,
                      Colors.black.withValues(alpha: .14)
                    ], stops: const [
                      0,
                      .045,
                      .09,
                      1
                    ]),
                    border:
                        Border.all(color: Colors.white.withValues(alpha: .12)),
                    borderRadius: BorderRadius.circular(4),
                  ))),
                  if (item.rating != null)
                    Positioned(
                        right: 7,
                        bottom: 7,
                        child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                                color: const Color(0xE6201C19),
                                borderRadius: BorderRadius.circular(4)),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.star_rounded,
                                  size: 12, color: Color(0xFFE2BC83)),
                              const SizedBox(width: 3),
                              Text('${item.rating}',
                                  style: const TextStyle(
                                      fontSize: 11, color: Color(0xFFF3E7D9))),
                            ]))),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CoverArt extends StatelessWidget {
  const _CoverArt({required this.item});
  final ShelfItem item;
  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
            item.color,
            Color.lerp(item.color, Colors.black, .65)!
          ])),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 17, 12, 32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(item.type.icon, size: 15, color: const Color(0xFFEFDDC5)),
          const Spacer(),
          Text(item.title.toUpperCase(),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontFamily:
                      item.type == ShelfMediaType.book ? 'Georgia' : null,
                  fontSize:
                      item.title.split(' ').any((word) => word.length > 10)
                          ? 13
                          : 16,
                  height: 1.08,
                  letterSpacing: .6,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFFFFF1DF))),
          const SizedBox(height: 10),
          Container(width: 24, height: 1, color: const Color(0xFFDDC5A3)),
          const SizedBox(height: 8),
          Text(item.creator,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 9, height: 1.3, color: Color(0xFFE3D4C1))),
        ]),
      ),
    );
    if (item.coverUrl == null || item.coverUrl!.isEmpty) return fallback;
    return Image.network(item.coverUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, error, stackTrace) => fallback,
        loadingBuilder: (_, child, progress) =>
            progress == null ? child : fallback);
  }
}

class _ItemDialog extends StatelessWidget {
  const _ItemDialog({required this.item});
  final ShelfItem item;
  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: const Color(0xFF29231F),
        title: Text(item.title),
        content: SingleChildScrollView(
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Text(item.creator),
              const SizedBox(height: 12),
              Text(item.type.label, style: const TextStyle(color: _muted)),
              if (item.rating != null) ...[
                const SizedBox(height: 20),
                Text('${item.rating} / 10',
                    style:
                        const TextStyle(fontSize: 28, color: Color(0xFFE2BC83)))
              ],
              if (item.status != null) ...[
                const SizedBox(height: 12), Text('Status: ${item.status}'),
              ],
              if (item.liked != null) ...[
                const SizedBox(height: 8),
                Text(item.liked! ? 'Liked' : 'Disliked'),
              ],
              if (item.review?.trim().isNotEmpty == true) ...[
                const Divider(height: 28),
                Text('Your review', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6), Text(item.review!),
              ],
            ])),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'))
        ],
      );
}

