import '../auth/auth_session.dart';
import 'package:flutter/material.dart';
import 'browse_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 60,
              vertical: 40,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'MyShelf',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const BrowsePage(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.explore),
                      label: const Text('Browse'),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Profile information
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 55,
                      child: Icon(
                        Icons.person,
                        size: 60,
                      ),
                    ),
                    const SizedBox(width: 30),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AuthSession.userOf(context)?.displayName ??
                              'My Profile',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          AuthSession.userOf(context)?.email ?? '',
                          style: TextStyle(
                            fontSize: 16,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Movies, shows, and books I love.',
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // Stats
                const Row(
                  children: [
                    _ProfileStat(
                      number: '0',
                      label: 'Movies',
                    ),
                    SizedBox(width: 50),
                    _ProfileStat(
                      number: '0',
                      label: 'TV Shows',
                    ),
                    SizedBox(width: 50),
                    _ProfileStat(
                      number: '0',
                      label: 'Books',
                    ),
                  ],
                ),

                const SizedBox(height: 50),
                const Divider(),
                const SizedBox(height: 30),

                const Text(
                  'My Shelf',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                // Shelf filters
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {},
                      child: const Text('All'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Movies'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('TV Shows'),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      onPressed: () {},
                      child: const Text('Books'),
                    ),
                  ],
                ),

                const SizedBox(height: 80),

                const Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.shelves,
                        size: 60,
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Your shelf is empty.',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Browse media to start building your shelf.',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String number;
  final String label;

  const _ProfileStat({
    required this.number,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          number,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label),
      ],
    );
  }
}
