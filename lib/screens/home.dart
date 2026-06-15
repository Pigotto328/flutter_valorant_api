import 'package:flutter/material.dart';
import 'lista_postaci.dart';
import 'lista_map.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;

  final List<Widget> _ekrany = const [
    ListaPostaci(),
    ListaMap(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _ekrany,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.people), label: 'Postacie'),
          NavigationDestination(icon: Icon(Icons.map), label: 'Mapy'),
        ],
      ),
    );
  }
}
