import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/simulation.dart';

/// Menyimpan daftar simulasi di perangkat (shared_preferences, format JSON).
class SimulationStorage {
  static const _key = 'simulations';

  Future<List<Simulasi>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => Simulasi.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<Simulasi> simulations) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(simulations.map((s) => s.toMap()).toList());
    final ok = await prefs.setString(_key, raw);
    if (!ok) throw StateError('Gagal menulis data ke perangkat');
  }
}
