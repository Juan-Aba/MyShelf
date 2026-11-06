import 'package:flutter/material.dart';


import 'package:myshelf/database/database_classes.dart';
import 'package:myshelf/database/database_utils.dart';
import 'media_details_page.dart';


class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});



  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> {

    List<Movie> movies = [];
    List<Books> books = [];
    List<TVShow> tvShows = [];
    
    // Increases based on how many filters are selected
    // 0 means no filters. Each filter adds 1, indicating that a filter is active, preventing unselected filters from being applied.
    int selectedMediaTypeIndex = 0; 
    // Filters false on  boot
    bool moviesFilter = false;
    bool booksFilter = false;
    bool tvShowsFilter = false;

    int selectedGenreIndex = 0;
    List<String> selectedGenres = ['Action', 'Drama', 'Fantasy'];
    List<bool> selectedGenreFilters = [false, false, false];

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
      if (!mounted) return;
      setState(() {
        movies = result;
      });
    } catch (e) {
      print('Error fetching movies: $e');
    }

    try{
      final Bresults = await ApiService.getBooks();

      print("Result fetched: ${Bresults.length} books");
      if (!mounted) return;
      setState(() {
        books = Bresults;
      });
    } catch (e) {
      print('Error fetching books: $e');
    }

    try{
      final Tresults = await ApiService.getTVShows();

      print("Result fetched: ${Tresults.length} TV shows");
      if (!mounted) return;
      setState(() {
        tvShows = Tresults;
      });
    } catch (e) {
      print('Error fetching TV shows: $e');
    }
  }

  Widget _mediaButton({
    required BuildContext context,
    required String type,
    required String name,
    required String description,
    required String creatorLabel,
    required String creator,
    required int year,
    required String pictureUrl,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.all(12),
          ),
          onPressed: () {
            showDialog<void>(
                context: context,
                barrierColor: Colors.black.withValues(alpha: .68),
                builder: (_) => MediaDetailsPage(
                  type: type,
                  name: name,
                  description: description,
                  creatorLabel: creatorLabel,
                  creator: creator,
                  year: year,
                  pictureUrl: pictureUrl,
                ),
            );
          },
          child: Row(
            children: [
              SizedBox(
                width: 52,
                height: 72,
                child: pictureUrl.isEmpty ? const Icon(Icons.collections_bookmark_outlined) : Image.network(
                  pictureUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const Icon(Icons.broken_image_outlined),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text('$creatorLabel: $creator ($year)'),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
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
                    Navigator.pushNamed(context, '/shelf');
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
      Ink(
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
              value: moviesFilter,
              onChanged: (value) {
                setState(() {
                  moviesFilter = value!;
                  if (moviesFilter) {
                    selectedMediaTypeIndex++;
                  } else {
                    selectedMediaTypeIndex--;
                  }
                });
              },
            ),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('TV Shows'),
              value: tvShowsFilter,
              onChanged: (value) {
                setState(() {
                  tvShowsFilter = value!;
                  if (tvShowsFilter) {
                    selectedGenreIndex++;
                  } else {
                    selectedGenreIndex--;
                  }
                });
              },
            ),

            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Books'),
              value: booksFilter,
              onChanged: (value) {
                setState(() {
                  booksFilter = value!;
                  if (booksFilter) {
                    selectedGenreIndex++;
                  } else {
                    selectedGenreIndex--;
                  }
                });
              },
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
            
            ...List.generate(selectedGenres.length, (index) {
              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(selectedGenres[index]),
                value: selectedGenreFilters[index],
                onChanged: (value) {
                  setState(() {
                    selectedGenreFilters[index] = value!;
                    if (value) {
                      selectedGenreIndex++;
                    } else {
                      selectedGenreIndex--;
                    }
                  });
                },
              );
            }),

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
              isExpanded: true,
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

            // Display media items if no filters are selected or if the corresponding filter is active
            if (moviesFilter || selectedMediaTypeIndex == 0 && selectedGenreIndex == 0)
              Expanded(
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Movies'),
              
                   Expanded(
                     child: ListView.builder(
                      itemCount: movies.length,
                      itemBuilder: (context, index) {
                      final movie = movies[index];
                      return _mediaButton(
                        context: context,
                        type: 'Movie',
                        name: movie.name,
                        description: movie.description,
                        creatorLabel: 'Director',
                        creator: movie.director,
                        year: movie.year,
                        pictureUrl: movie.pictureUrl,
                      );
                     },
          ),
        ),
      ],
    ),
  ),
            

            if (tvShowsFilter || selectedMediaTypeIndex == 0 && selectedGenreIndex == 0)
              Expanded(

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TV Shows'),

                  Expanded(
                   child: ListView.builder(
                      itemCount: tvShows.length, // Placeholder for TV shows count
                      itemBuilder: (context, index) {
                        final tvShow = tvShows[index];
                        return _mediaButton(
                          context: context,
                          type: 'TV show',
                          name: tvShow.name,
                          description: tvShow.description,
                          creatorLabel: 'Company',
                          creator: tvShow.company,
                          year: tvShow.year,
                          pictureUrl: tvShow.pictureUrl,
                        );
                     },
                   ),
                  ),        
                ]
              ),    
              ),
            

            if (booksFilter || selectedMediaTypeIndex == 0 && selectedGenreIndex == 0)
              Expanded(
                child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Books'),
                Expanded(
                  child: ListView.builder(
                    itemCount: books.length, // Placeholder for books count
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return _mediaButton(
                        context: context,
                        type: 'Book',
                        name: book.name,
                        description: book.description,
                        creatorLabel: 'Author',
                        creator: book.author,
                        year: book.year,
                        pictureUrl: book.pictureUrl,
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
            ],
          ),
        ),
      ),
    );
  }
}



