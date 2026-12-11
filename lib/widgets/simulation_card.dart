import 'package:flutter/material.dart';

import '../models/simulation.dart';
import '../services/finance_calculator.dart';
import '../utils/formatters.dart';

/// Satu kartu simulasi di daftar Beranda.
class SimulationCard extends StatelessWidget {
  const SimulationCard({
    super.key,
    required this.simulation,
    required this.selected,
    required this.onTap,
    required this.onCompareChanged,
  });

  final Simulasi simulation;
  final bool selected;
  final VoidCallback onTap;
  final ValueChanged<bool> onCompareChanged;

  @override
  Widget build(BuildContext context) {
    final summary = summarize(simulation);
    final isDeposit = simulation.type == SimulationType.deposit;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        child: Icon(isDeposit ? Icons.lock_clock : Icons.savings),
      ),
      title: Text(simulation.name),
      subtitle: Text(
        '${simulation.type.label} • ${formatRate(simulation.annualRate)} • '
        '${simulation.months} bulan\nSaldo akhir ${formatRupiah(summary.finalBalance)}',
      ),
      isThreeLine: true,
      trailing: Checkbox(
        key: Key('compare_${simulation.id}'),
        value: selected,
        onChanged: (value) => onCompareChanged(value ?? false),
      ),
    );
  }
}
