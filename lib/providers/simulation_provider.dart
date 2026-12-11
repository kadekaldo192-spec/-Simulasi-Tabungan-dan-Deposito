import 'package:flutter/foundation.dart';

import '../models/simulation.dart';
import '../services/simulation_storage.dart';

enum LoadStatus { loading, ready, error }

/// State management (Provider): daftar simulasi, status muat, dan pilihan
/// simulasi untuk dibandingkan. UI hanya memanggil method di sini.
class SimulationProvider extends ChangeNotifier {
  SimulationProvider(this._storage);

  static const maxCompare = 3;

  final SimulationStorage _storage;
  final List<Simulasi> _items = [];
  final Set<int> _compareIds = {};
  LoadStatus _status = LoadStatus.loading;
  String _errorMessage = '';

  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;
  List<Simulasi> get items => List.unmodifiable(_items);
  Set<int> get compareIds => Set.unmodifiable(_compareIds);

  List<Simulasi> get compareItems =>
      _items.where((s) => _compareIds.contains(s.id)).toList();

  Simulasi? byId(int id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> load() async {
    _status = LoadStatus.loading;
    notifyListeners();
    try {
      final loaded = await _storage.load();
      _items
        ..clear()
        ..addAll(loaded);
      _status = LoadStatus.ready;
    } catch (e) {
      _errorMessage = 'Data tidak dapat dibaca dari perangkat.\n$e';
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  int _nextId() =>
      _items.isEmpty ? 1 : _items.map((s) => s.id).reduce((a, b) => a > b ? a : b) + 1;

  /// Menambah simulasi baru. [draft.id] diabaikan; id dibuat otomatis.
  Future<Simulasi> add(Simulasi draft) async {
    final created = draft.copyWith(id: _nextId(), createdAt: DateTime.now());
    _items.insert(0, created);
    await _commit();
    return created;
  }

  Future<void> update(Simulasi updated) async {
    final index = _items.indexWhere((s) => s.id == updated.id);
    if (index == -1) return;
    _items[index] = updated;
    await _commit();
  }

  /// Menghapus dan mengembalikan posisinya untuk fitur Batalkan.
  Future<int> remove(int id) async {
    final index = _items.indexWhere((s) => s.id == id);
    if (index == -1) return -1;
    _items.removeAt(index);
    _compareIds.remove(id);
    await _commit();
    return index;
  }

  Future<void> restore(Simulasi item, int index) async {
    _items.insert(index.clamp(0, _items.length), item);
    await _commit();
  }

  /// Memilih/membatalkan simulasi untuk dibandingkan. Mengembalikan false
  /// jika sudah mencapai batas [maxCompare].
  bool toggleCompare(int id) {
    if (_compareIds.contains(id)) {
      _compareIds.remove(id);
    } else {
      if (_compareIds.length >= maxCompare) return false;
      _compareIds.add(id);
    }
    notifyListeners();
    return true;
  }

  void clearCompare() {
    _compareIds.clear();
    notifyListeners();
  }

  Future<void> _commit() async {
    notifyListeners();
    await _storage.save(_items);
  }
}
