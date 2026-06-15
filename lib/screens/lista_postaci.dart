import 'package:flutter/material.dart';
import '../models/agent.dart';
import '../services/valorant_api_service.dart';
import '../services/local_database_service.dart';
import '../widgets/karta_postaci.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'favorites_screen.dart';

class ListaPostaci extends StatefulWidget {
  const ListaPostaci({super.key});

  @override
  State<ListaPostaci> createState() => _ListaPostaciState();
}

class _ListaPostaciState extends State<ListaPostaci> {
  late Future<List<Agent>> _agentsFuture;
  List<Agent> _wszyscyAgenci = [];
  List<Agent> _przefiltrowaniAgenci = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _agentsFuture = _fetchAgents();
    });
  }

  Future<List<Agent>> _fetchAgents() async {
    try {
      final agents = await ValorantApiService.getAgents();
      await LocalDatabaseService.saveAgents(agents);
      _wszyscyAgenci = agents;
      _zastosujFiltrowanie();
      return agents;
    } catch (e) {
      if (!LocalDatabaseService.isEmpty()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Brak połączenia. Tryb offline.'),
              duration: Duration(seconds: 3),
            ),
          );
        }
        final agents = LocalDatabaseService.getAgents();
        _wszyscyAgenci = agents;
        _zastosujFiltrowanie();
        return agents;
      } else {
        throw Exception('Brak internetu i brak danych lokalnie.');
      }
    }
  }

  void _zastosujFiltrowanie() {
    setState(() {
      if (_searchQuery.isEmpty) {
        _przefiltrowaniAgenci = _wszyscyAgenci;
      } else {
        _przefiltrowaniAgenci = _wszyscyAgenci
            .where((a) => a.displayName.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Agents'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const FavoritesScreen()),
              ).then((_) {
                _loadData();
              });
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Szukaj postaci...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
              ),
              onChanged: (value) {
                _searchQuery = value;
                _zastosujFiltrowanie();
              },
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          try {
            await FirebaseAnalytics.instance.logEvent(name: 'manual_refresh');
          } catch (_) {}
          _loadData();
          await _agentsFuture;
        },
        child: FutureBuilder<List<Agent>>(
          future: _agentsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting && _wszyscyAgenci.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError && _wszyscyAgenci.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: Colors.red, size: 64),
                    const SizedBox(height: 16),
                    Text(snapshot.error.toString(), textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadData,
                      child: const Text('Spróbuj ponownie'),
                    ),
                  ],
                ),
              );
            }

            if (_przefiltrowaniAgenci.isEmpty) return const Center(child: Text('Brak postaci.'));

            return ListView.builder(
              padding: const EdgeInsets.all(8.0),
              itemCount: _przefiltrowaniAgenci.length,
              itemBuilder: (context, index) {
                return KartaPostaci(agent: _przefiltrowaniAgenci[index]);
              },
            );
          },
        ),
      ),
    );
  }
}
