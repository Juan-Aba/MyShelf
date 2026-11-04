import 'package:flutter/material.dart';
import 'package:myshelf/database/database_utils.dart';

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
  bool _isOnShelf = false;
  bool _isSaving = false;

  Future<void> _toggleShelf() async {
    if (_isOnShelf) {
      setState(() {
        _isOnShelf = false;
      });
      return;
    }

    if (widget.type != 'Movie') {
      setState(() {
        _isOnShelf = true;
      });
      return;
    }

    setState(() {
      _isSaving = true;
    });
    try {
      await ApiService.addMovieToShelf(
        name: widget.name,
        company: widget.creator,
      );
      if (mounted) {
        setState(() {
          _isOnShelf = true;
        });
      }
    } catch (error) {
      if (mounted) {
        final message = error.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 600;
                final image = SizedBox(
                  width: compact ? 180 : 220,
                  height: compact ? 240 : 300,
                  child: Image.network(
                    widget.pictureUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image_outlined, size: 64),
                  ),
                );
                final details = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.type,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.creatorLabel}: ${widget.creator} · ${widget.year}',
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Score',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Not rated',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving ? null : _toggleShelf,
                        icon: Icon(
                          _isSaving
                              ? Icons.hourglass_top
                              : _isOnShelf
                                  ? Icons.check
                                  : Icons.add,
                        ),
                        label: Text(
                          _isSaving
                              ? 'Adding...'
                              : _isOnShelf
                                  ? 'Remove from shelf'
                                  : 'Add to shelf',
                        ),
                      ),
                    ),
                  ],
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (compact)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(child: image),
                          const SizedBox(height: 24),
                          details,
                        ],
                      )
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          image,
                          const SizedBox(width: 28),
                          Expanded(child: details),
                        ],
                      ),
                    const SizedBox(height: 24),
                    Text(
                      widget.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
