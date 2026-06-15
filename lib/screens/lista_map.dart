import 'package:flutter/material.dart';
import '../models/valorant_map.dart';
import '../services/valorant_api_service.dart';

class ListaMap extends StatefulWidget {
  const ListaMap({super.key});

  @override
  State<ListaMap> createState() => _ListaMapState();
}

class _ListaMapState extends State<ListaMap> {
  late Future<List<ValorantMap>> _mapsFuture;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _mapsFuture = ValorantApiService.getMaps();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mapy')),
      body: FutureBuilder<List<ValorantMap>>(
        future: _mapsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Błąd: ${snapshot.error}'));
          }

          final maps = snapshot.data ?? [];
          if (maps.isEmpty) return const Center(child: Text('Brak map.'));

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: maps.length,
            itemBuilder: (context, index) {
              final map = maps[index];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    if (map.splash != null)
                      Image.network(map.splash!, height: 150, width: double.infinity, fit: BoxFit.cover),
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Text(map.displayName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
