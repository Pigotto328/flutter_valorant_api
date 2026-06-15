import 'package:flutter/material.dart';
import '../models/agent.dart';
import '../services/local_database_service.dart';
import '../widgets/karta_postaci.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<Agent> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    final allAgents = LocalDatabaseService.getAgents();
    setState(() {
      _favorites = allAgents.where((agent) => agent.isFavorite).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ulubieni Agenci')),
      body: _favorites.isEmpty
          ? const Center(child: Text('Brak ulubionych agentów.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _favorites.length,
              itemBuilder: (context, index) {
                return KartaPostaci(agent: _favorites[index]);
              },
            ),
    );
  }
}
