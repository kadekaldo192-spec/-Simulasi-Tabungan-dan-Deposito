import 'package:flutter/material.dart';

import '../services/finance_calculator.dart';
import '../utils/formatters.dart';

/// Kepala tabel pertumbuhan per bulan.
class GrowthTableHeader extends StatelessWidget {
  const GrowthTableHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold);
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          SizedBox(width: 36, child: Text('Bln', style: style)),
          Expanded(child: Text('Bunga', style: style, textAlign: TextAlign.right)),
          Expanded(child: Text('Setoran', style: style, textAlign: TextAlign.right)),
          Expanded(flex: 2, child: Text('Saldo', style: style, textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}

/// Satu baris tabel pertumbuhan.
class GrowthTableRow extends StatelessWidget {
  const GrowthTableRow({super.key, required this.row, this.highlight = false});

  final SavingsRow row;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: highlight ? scheme.primaryContainer : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 36, child: Text('${row.month}')),
          Expanded(child: Text(formatRupiah(row.interest), textAlign: TextAlign.right)),
          Expanded(child: Text(formatRupiah(row.deposit), textAlign: TextAlign.right)),
          Expanded(
            flex: 2,
            child: Text(
              formatRupiah(row.closingBalance),
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
