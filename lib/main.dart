import 'package:flutter/material.dart';
import 'pages/home_page.dart';
import 'pages/browse_page.dart';

void main() {
  runApp(const MyShelfApp());
}

class MyShelfApp extends StatelessWidget {
  const MyShelfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MyShelf',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.brown,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
      ),
      home: const HomePage(),
    );
  }
}