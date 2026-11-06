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
    this.review,
    this.status,
    this.liked,
  });
  final String title;
  final String creator;
  final ShelfMediaType type;
  final Color color;
  final String? coverUrl;
  final int? rating;
  final String? review;
  final String? status;
  final bool? liked;
  Map<String, dynamic> toJson() => {
    'title': title, 'creator': creator, 'type': type.name, 'picture': coverUrl,
    'rating': rating, 'review': review, 'status': status, 'liked': liked,
  };

  factory ShelfItem.fromJson(Map<String, dynamic> json) => ShelfItem(
    title: json['title'] as String, creator: json['creator'] as String,
    type: ShelfMediaType.values.byName(json['type'] as String),
    color: const Color(0xFF5C4230), coverUrl: json['picture'] as String?,
    rating: json['rating'] as int?, review: json['review'] as String?,
    status: json['status'] as String?, liked: json['liked'] as bool?,
  );

  bool sameTitle(ShelfItem other) =>
      type == other.type && title == other.title && creator == other.creator;
}
