import 'package:flutter/material.dart';
import 'profile_page.dart';
import 'package:myshelf/database/database_classes.dart';
import 'package:myshelf/database/database_utils.dart';


class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});



  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> {

    List<Movie> movies = [];
    List<Books> books = [];
    List<TVShow> tvShows = [];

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

    try{
      final Bresults = await ApiService.getBooks();

      print("Result fetched: ${Bresults.length} books");
      setState(() {
        books = Bresults;
      });
    } catch (e) {
      print('Error fetching books: $e');
    }

    try{
      final Tresults = await ApiService.getTVShows();

      print("Result fetched: ${Tresults.length} TV shows");
      setState(() {
        tvShows = Tresults;
      });
    } catch (e) {
      print('Error fetching TV shows: $e');
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 60,
            vertical: 30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Row(
              children: [
                const Text(
                  'Browse',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Spacer(),

                TextButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.person),
                  label: const Text('My Profile'),
                ),
              ],
            ),

            const SizedBox(height: 10),

              const Text(
                'Discover movies, TV shows, and books.',
                style: TextStyle(
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 30),

           Expanded(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Filter sidebar
      Container(
        width: 220,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filters',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Media Type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Movies'),
              value: false,
              onChanged: (value) {},
            ),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('TV Shows'),
              value: false,
              onChanged: (value) {},
            ),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Books'),
              value: false,
              onChanged: (value) {},
            ),

            const Divider(),

            const SizedBox(height: 10),

            const Text(
              'Genre',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Action'),
              value: false,
              onChanged: (value) {},
            ),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Drama'),
              value: false,
              onChanged: (value) {},
            ),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Fantasy'),
              value: false,
              onChanged: (value) {},
            ),

            const Divider(),

            const SizedBox(height: 10),

            const Text(
              'Rating',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: 'Any',
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Any',
                  child: Text('Any Rating'),
                ),
                DropdownMenuItem(
                  value: '8+',
                  child: Text('8+'),
                ),
                DropdownMenuItem(
                  value: '6+',
                  child: Text('6+'),
                ),
              ],
              onChanged: (value) {},
            ),
          ],
        ),
      ),

      const SizedBox(width: 30),

      // Browse results area
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TextField(
              decoration: InputDecoration(
                hintText: 'Search for movies, shows, or books...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Explore Media',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Text('Movies'),

            Expanded(
              child: ListView.builder(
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
            ),
            const Text('Books'),

            Expanded( 
              child: ListView.builder(
                itemCount: books.length, // Placeholder for books count
                itemBuilder: (context, index) {
                  final book = books[index];
                  return ListTile(
                    leading: Image.network(book.pictureUrl),
                    title: Text(book.name),
                    subtitle: Text('${book.author} ${book.year}'),
                  );
                },
              ),
            ),

            const Text('TV Shows'),

            Expanded(
              child: ListView.builder(
                itemCount: tvShows.length, // Placeholder for TV shows count
                itemBuilder: (context, index) {
                  final tvShow = tvShows[index];
                  return ListTile(
                    leading: Image.network(tvShow.pictureUrl),
                    title: Text(tvShow.name),
                    subtitle: Text('${tvShow.company} (${tvShow.year})'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ],
  ),
), 
            ],
          ),
        ),
      ),
    );
  }
}
              