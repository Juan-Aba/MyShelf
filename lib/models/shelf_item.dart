import 'package:flutter/material.dart';

enum ShelfMediaType {
  movie('Movies', Icons.movie_outlined),
  book('Books', Icons.menu_book_outlined),
  tv('TV Shows', Icons.tv_outlined);

  const ShelfMediaType(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Presentation data, separate from the catalog and future saved-shelf API.
class ShelfItem {
  const ShelfItem({
    required this.title,
    required this.creator,
    required this.type,
    required this.color,
    this.coverUrl,
    this.rating,
  });
  final String title;
  final String creator;
  final ShelfMediaType type;
  final Color color;
  final String? coverUrl;
  final int? rating;
}

