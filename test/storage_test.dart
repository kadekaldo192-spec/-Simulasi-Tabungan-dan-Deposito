import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simulasi_tabungan/models/simulation.dart';
import 'package:simulasi_tabungan/providers/simulation_provider.dart';
import 'package:simulasi_tabungan/services/simulation_storage.dart';

Simulasi draft(String name) => Simulasi(
      id: 0,
      name: name,
      type: SimulationType.savings,
      initialAmount: 1000000,
      annualRate: 6,
      months: 12,
      createdAt: DateTime(2026, 12, 11),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('CRUD provider dan data tetap ada setelah dimuat ulang', () async {
    final provider = SimulationProvider(SimulationStorage());
    await provider.load();
    expect(provider.status, LoadStatus.ready);
    expect(provider.items, isEmpty);

    final a = await provider.add(draft('Simulasi A'));
    await provider.add(draft('Simulasi B'));
    expect(provider.items.map((s) => s.name), ['Simulasi B', 'Simulasi A']);

    await provider.update(a.copyWith(name: 'Simulasi A2'));
    expect(provider.byId(a.id)!.name, 'Simulasi A2');

    final reloaded = SimulationProvider(SimulationStorage());
    await reloaded.load();
    expect(reloaded.items.length, 2);

    final index = await provider.remove(a.id);
    expect(provider.items.length, 1);
    await provider.restore(a, index);
    expect(provider.items.length, 2);
  });

  test('pilihan bandingkan dibatasi maksimal 3', () async {
    final provider = SimulationProvider(SimulationStorage());
    await provider.load();
    final ids = <int>[];
    for (var i = 0; i < 4; i++) {
      ids.add((await provider.add(draft('S$i'))).id);
    }
    expect(provider.toggleCompare(ids[0]), isTrue);
    expect(provider.toggleCompare(ids[1]), isTrue);
    expect(provider.toggleCompare(ids[2]), isTrue);
    expect(provider.toggleCompare(ids[3]), isFalse);
    expect(provider.compareIds.length, 3);
  });
}
