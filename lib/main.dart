import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/simulation_provider.dart';
import 'screens/home_screen.dart';
import 'services/simulation_storage.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => SimulationProvider(SimulationStorage())..load(),
      child: const SimulasiApp(),
    ),
  );
}

class SimulasiApp extends StatelessWidget {
  const SimulasiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Simulasi Tabungan dan Deposito',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
