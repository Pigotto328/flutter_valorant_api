import 'package:flutter/material.dart';
import 'services/local_database_service.dart';
import 'screens/lista_postaci.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalDatabaseService.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Valorant App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFA4454),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ListaPostaci(),
    );
  }
}
