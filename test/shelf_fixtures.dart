import 'package:flutter/material.dart';
import 'package:myshelf/models/shelf_item.dart';
const shelfPreviewItems = [
  ShelfItem(title: 'Dune', creator: 'Denis Villeneuve', type: ShelfMediaType.movie,
    color: Color(0xFFAD7245), rating: 9, status: 'Completed', liked: true,
    review: 'The sound made the desert feel enormous. I wanted another hour on Arrakis.'),
  ShelfItem(title: '1984', creator: 'George Orwell', type: ShelfMediaType.book,
    color: Color(0xFFA45246), status: 'Reading'),
  ShelfItem(title: 'Severance', creator: 'Dan Erickson', type: ShelfMediaType.tv,
    color: Color(0xFF587F80), rating: 5, status: 'Stopped', liked: false,
    review: 'I loved the office design, but the pacing wasn’t for me.'),
];


