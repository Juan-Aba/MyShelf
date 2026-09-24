import 'package:flutter/material.dart';
import 'pages/home_page.dart';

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.brown,
        ),
      ),
      home: const HomePage(),
    );
  }
}