import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/simulation.dart';
import '../providers/simulation_provider.dart';
import '../services/finance_calculator.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';

/// Layar 5: bandingkan simulasi yang dipilih secara berdampingan.
class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SimulationProvider>();
    final items = provider.compareItems;

    if (items.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bandingkan')),
        body: const EmptyView(
          message: 'Pilih minimal 2 simulasi di Beranda untuk dibandingkan.',
          icon: Icons.compare_arrows,
        ),
      );
    }

    final summaries = items.map(summarize).toList();
    final best = summaries.map((s) => s.finalBalance).reduce((a, b) => a > b ? a : b);

    DataRow row(String label, List<String> cells) => DataRow(
          cells: [
            DataCell(Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
            ...cells.map((c) => DataCell(Text(c))),
          ],
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bandingkan'),
        actions: [
          TextButton(
            onPressed: provider.clearCompare,
            child: const Text('Kosongkan'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: DataTable(
            columns: [
              const DataColumn(label: Text('')),
              ...items.map((s) => DataColumn(label: Text(s.name))),
            ],
            rows: [
              row('Jenis', items.map((s) => s.type.label).toList()),
              row('Awal', items.map((s) => formatRupiah(s.initialAmount)).toList()),
              row(
                'Setoran/bln',
                items
                    .map((s) => s.type == SimulationType.savings
                        ? formatRupiah(s.monthlyDeposit)
                        : '-')
                    .toList(),
              ),
              row('Bunga/thn', items.map((s) => formatRate(s.annualRate)).toList()),
              row('Lama', items.map((s) => '${s.months} bln').toList()),
              row('Total setoran', summaries.map((s) => formatRupiah(s.totalDeposited)).toList()),
              row('Bunga bersih', summaries.map((s) => formatRupiah(s.interestEarned)).toList()),
              row(
                'Saldo akhir',
                summaries
                    .map((s) => s.finalBalance == best
                        ? '${formatRupiah(s.finalBalance)} ★'
                        : formatRupiah(s.finalBalance))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
