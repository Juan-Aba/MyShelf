import 'package:flutter/material.dart';
import 'package:my_shelf/database/database_classes.dart';
import 'package:my_shelf/database/database_utils.dart';

class DatabaseVisualization extends StatefulWidget {
  const DatabaseVisualization({super.key});

  @override
  State<DatabaseVisualization> createState() => _DatabaseVisualizationState();
}

class _DatabaseVisualizationState extends State<DatabaseVisualization> {
  List<Movie> movies = [];

  @override
  void initState() {
    super.initState();
    print('DatabaseVisualization widget initialized');
    loadMovies();
  }

  Future<void> loadMovies() async {


    print ('Fetching movies from API...');

    try {
      final result = await ApiService.getMovies();

      print("Result fetched: ${result.length} movies");
      setState(() {
        movies = result;
      });
    } catch (e) {
      print('Error fetching movies: $e');
    }
    /*
    final result = await ApiService.getMovies();

    setState(() {
      movies = result;
    });*/
    
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Database Visualization'),
      ),
      body: ListView.builder(
        itemCount: movies.length,
        itemBuilder: (context, index) {
          final movie = movies[index];
          return ListTile(
            leading: Image.network(movie.pictureUrl),
            title: Text(movie.name),
            subtitle: Text('${movie.director} (${movie.year})'),
          );
        },
      ),
    );
  }
}