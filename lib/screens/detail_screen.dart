import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/simulation.dart';
import '../providers/simulation_provider.dart';
import '../services/finance_calculator.dart';
import '../utils/formatters.dart';
import '../widgets/balance_chart.dart';
import '../widgets/growth_table.dart';
import '../widgets/info_row.dart';
import 'form_screen.dart';

/// Layar 3: hasil simulasi (ringkasan, grafik, tabel pertumbuhan per bulan).
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.simulationId});

  final int simulationId;

  Future<void> _confirmDelete(BuildContext context) async {
    final provider = context.read<SimulationProvider>();
    final navigator = Navigator.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus simulasi?'),
        content: const Text('Simulasi yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await provider.remove(simulationId);
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sim = context.watch<SimulationProvider>().byId(simulationId);
    if (sim == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Simulasi')),
        body: const Center(child: Text('Simulasi tidak ditemukan')),
      );
    }

    final isSavings = sim.type == SimulationType.savings;
    final rows = isSavings
        ? simulateSavings(
            initialBalance: sim.initialAmount,
            monthlyDeposit: sim.monthlyDeposit,
            annualRate: sim.annualRate,
            months: sim.months,
          )
        : const <SavingsRow>[];
    final summary = summarize(sim);
    final target = sim.targetAmount;
    final targetResult = (isSavings && target != null)
        ? monthsToReachTarget(
            initialBalance: sim.initialAmount,
            monthlyDeposit: sim.monthlyDeposit,
            annualRate: sim.annualRate,
            target: target,
          )
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(sim.name),
        actions: [
          IconButton(
            tooltip: 'Ubah',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => FormScreen(simulation: sim)),
            ),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          InfoRow(label: 'Jenis', value: sim.type.label),
                          InfoRow(
                            label: isSavings ? 'Saldo awal' : 'Pokok deposito',
                            value: formatRupiah(sim.initialAmount),
                          ),
                          if (isSavings)
                            InfoRow(
                              label: 'Setoran bulanan',
                              value: formatRupiah(sim.monthlyDeposit),
                            ),
                          InfoRow(label: 'Bunga per tahun', value: formatRate(sim.annualRate)),
                          InfoRow(label: 'Lama', value: formatDuration(sim.months)),
                        ],
                      ),
                    ),
                  ),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: isSavings
                          ? Column(
                              children: [
                                InfoRow(
                                  label: 'Total setoran',
                                  value: formatRupiah(summary.totalDeposited),
                                ),
                                InfoRow(
                                  label: 'Total bunga',
                                  value: formatRupiah(summary.interestEarned),
                                ),
                                const Divider(),
                                InfoRow(
                                  label: 'Saldo akhir',
                                  value: formatRupiah(summary.finalBalance),
                                  bold: true,
                                ),
                              ],
                            )
                          : _DepositBreakdown(sim: sim),
                    ),
                  ),
                  if (isSavings && target != null)
                    Card(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          targetResult == null
                              ? 'Target ${formatRupiah(target)} tidak tercapai dalam $maxTargetMonths bulan.'
                              : 'Target ${formatRupiah(target)} tercapai di bulan ke-${targetResult.months} '
                                  'dengan saldo ${formatRupiah(targetResult.balance)}.',
                        ),
                      ),
                    ),
                  if (isSavings) ...[
                    const SizedBox(height: 8),
                    Text('Grafik pertumbuhan saldo',
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 8),
                    BalanceChart(rows: rows, initialBalance: sim.initialAmount),
                    const SizedBox(height: 16),
                    Text('Tabel pertumbuhan per bulan',
                        style: Theme.of(context).textTheme.titleSmall),
                  ],
                ],
              ),
            ),
          ),
          if (isSavings) ...[
            const SliverToBoxAdapter(child: GrowthTableHeader()),
            SliverList.builder(
              itemCount: rows.length,
              itemBuilder: (context, index) => GrowthTableRow(
                row: rows[index],
                highlight: targetResult != null && rows[index].month == targetResult.months,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ],
      ),
    );
  }
}

class _DepositBreakdown extends StatelessWidget {
  const _DepositBreakdown({required this.sim});

  final Simulasi sim;

  @override
  Widget build(BuildContext context) {
    final r = calculateDeposit(
      principal: sim.initialAmount,
      annualRate: sim.annualRate,
      months: sim.months,
    );
    return Column(
      children: [
        InfoRow(label: 'Bunga kotor', value: formatRupiah(r.grossInterest)),
        InfoRow(label: 'Pajak bunga ($depositTaxPercent%)', value: formatRupiah(r.tax)),
        InfoRow(label: 'Bunga bersih', value: formatRupiah(r.netInterest)),
        const Divider(),
        InfoRow(label: 'Total diterima', value: formatRupiah(r.total), bold: true),
      ],
    );
  }
}
