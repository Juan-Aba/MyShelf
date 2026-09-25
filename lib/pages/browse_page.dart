import 'package:flutter/material.dart';
import 'profile_page.dart';

class BrowsePage extends StatelessWidget {
  const BrowsePage({super.key});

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

            const Expanded(
              child: Center(
                child: Text(
                  'Media will appear here.',
                  style: TextStyle(fontSize: 18),
                ),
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
              