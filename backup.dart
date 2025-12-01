import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FaB Deck Builder',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'FaB Deck Builder'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<dynamic> _cards = [];
  List<dynamic> _filteredCards = [];
  String _selectedFilter = '';

  @override
  void initState() {
    super.initState();
    _loadCardsFromJson();
  }

  Future<void> _loadCardsFromJson() async {
    const url = "https://raw.githubusercontent.com/wpfagk/fab-cards/main/cards.json";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _cards = data;
          _filteredCards = data;
        });
      } else {
        throw Exception("Erreur de chargement: ${response.statusCode}");
      }
    } catch (e) {
      print("Erreur lors du chargement des cartes : $e");
    }
  }

  void _applyFilter() {
    if (_selectedFilter == '') {
      _filteredCards = _cards;
    } else if (_selectedFilter.startsWith('cost_')) {
      final cost = int.parse(_selectedFilter.split('_')[1]);
      _filteredCards = _cards.where((c) => c['cost'] == cost).toList();
    } else if (_selectedFilter.startsWith('type_')) {
      final typeMap = {
        'attack': 'Attack Action',
        'defense': 'Defense Reaction',
        'react': 'Attack Reaction',
        'generic': 'Generic Action',
      };
      final type = _selectedFilter.split('_')[1];
      _filteredCards = _cards.where((c) => c['type'] == typeMap[type]).toList();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedFilter = value;
                _applyFilter();
              });
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'cost_1', child: Text('Coût 1')),
              PopupMenuItem(value: 'cost_2', child: Text('Coût 2')),
              PopupMenuItem(value: 'cost_3', child: Text('Coût 3')),
              PopupMenuItem(value: 'type_attack', child: Text('Attack Action')),
              PopupMenuItem(value: 'type_defense', child: Text('Defense Reaction')),
              PopupMenuItem(value: 'type_react', child: Text('Attack Reaction')),
              PopupMenuItem(value: 'type_generic', child: Text('Generic Action')),
              PopupMenuItem(value: '', child: Text('Tout afficher')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text('Bienvenue dans FaB Deck Builder !', style: TextStyle(fontSize: 20)),
                SizedBox(height: 8),
                Text('Les cartes sont chargées depuis GitHub ✔️', style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredCards.length,
              itemBuilder: (context, index) {
                final card = _filteredCards[index];
                return ListTile(
                  leading: Image.network(
                    card['image'] ?? '',
                    width: 50,
                    height: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => const Icon(Icons.broken_image),
                  ),
                  title: Text(card['name'] ?? 'Unknown'),
                  subtitle: Text('${card['type']} - Coût: ${card['cost']}'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CardDetailsPage(card: card),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class CardDetailsPage extends StatelessWidget {
  final Map<String, dynamic> card;
  const CardDetailsPage({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(card['name']),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (card['image'] != null)
              Image.network(card['image'], errorBuilder: (c, e, s) => const Icon(Icons.broken_image)),
            const SizedBox(height: 16),
            Text(card['type'], style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            Text('Coût : ${card['cost']}'),
          ],
        ),
      ),
    );
  }
}
