import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simulasi_tabungan/main.dart';
import 'package:simulasi_tabungan/providers/simulation_provider.dart';
import 'package:simulasi_tabungan/services/simulation_storage.dart';

void main() {
  testWidgets('tambah simulasi lewat form dengan validasi', (tester) async {
    SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = const Size(800, 1600);
        tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final provider = SimulationProvider(SimulationStorage());
    await provider.load();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: provider, child: const SimulasiApp()),
    );

    expect(find.textContaining('Belum ada simulasi'), findsOneWidget);

    await tester.tap(find.text('Simulasi Baru'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('saveButton')));
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    expect(find.text('Nama simulasi wajib diisi'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('nameField')), 'Tabungan Liburan');
    await tester.enterText(find.byKey(const Key('initialField')), '10000000');
    await tester.enterText(find.byKey(const Key('monthlyField')), '0');
    await tester.enterText(find.byKey(const Key('rateField')), '6');
    await tester.enterText(find.byKey(const Key('monthsField')), '12');
    await tester.ensureVisible(find.byKey(const Key('saveButton')));
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Tabungan Liburan'), findsOneWidget);
    expect(find.textContaining('Rp10.616.779'), findsOneWidget);
  });
}
