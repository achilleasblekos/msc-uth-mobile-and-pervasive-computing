import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

const String apiKey = '16be4e8df39a7a1816a1fe87f27ab466';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Πληροφορίες Ταινιών', home: const MyHomePage());
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.all(50.0),
          child: Text('Πληροφορίες Ταινιών'),
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                'Επιλογές',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              title: const Text('Περίληψη Ταινίας'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MovieSummaryScreen(),
                  ),
                );
              },
            ),
            ListTile(
              title: const Text('Λεπτομέρειες Ταινίας'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MovieDetailsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[const Text('Επιλέξτε την επιθυμητή επιλογή.')],
        ),
      ),
    );
  }
}

class MovieSummaryScreen extends StatefulWidget {
  const MovieSummaryScreen({super.key});

  @override
  State<MovieSummaryScreen> createState() => _MovieSummaryScreenState();
}

class _MovieSummaryScreenState extends State<MovieSummaryScreen> {
  final TextEditingController _controller = TextEditingController();
  String _overview = '';

  Future<void> fetchMovieOverview(String title) async {
    final url = Uri.parse(
      'https://api.themoviedb.org/3/search/movie?api_key=$apiKey&query=$title',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['results'].isNotEmpty) {
        setState(() {
          _overview = data['results'][0]['overview'] ?? 'Δεν υπάρχει περίληψη.';
        });
      } else {
        setState(() {
          _overview = 'Δεν βρέθηκε ταινία.';
        });
      }
    } else {
      setState(() {
        _overview = 'Σφάλμα κατά τη λήψη δεδομένων.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.all(50.0),
          child: const Text('Περίληψη Ταινίας'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Εισάγετε το όνομα της ταινίας',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                fetchMovieOverview(_controller.text);
              },
              child: const Text('Λήψη περίληψης'),
            ),
            const SizedBox(height: 20),
            Text(_overview),
          ],
        ),
      ),
    );
  }
}

class MovieDetailsScreen extends StatefulWidget {
  const MovieDetailsScreen({super.key});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  final TextEditingController _controller = TextEditingController();
  String _details = '';

  Future<void> fetchMovieDetails(String title) async {
    final url = Uri.parse(
      'https://api.themoviedb.org/3/search/movie?api_key=$apiKey&query=$title',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['results'].isNotEmpty) {
        final movie = data['results'][0];
        setState(() {
          _details =
              'Popularity: ${movie['popularity']}\nVote Average: ${movie['vote_average']}\nVote Count: ${movie['vote_count']}';
        });
      } else {
        setState(() {
          _details = 'Δεν βρέθηκε ταινία.';
        });
      }
    } else {
      setState(() {
        _details = 'Σφάλμα κατά τη λήψη δεδομένων.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.all(50.0),
          child: const Text('Λεπτομέρειες Ταινίας'),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Εισάγετε το όνομα της ταινίας',
              ),
            ),
            ElevatedButton(
              onPressed: () {
                fetchMovieDetails(_controller.text);
              },
              child: const Text('Λήψη λεπτομερειών'),
            ),
            const SizedBox(height: 20),
            Text(_details),
          ],
        ),
      ),
    );
  }
}
