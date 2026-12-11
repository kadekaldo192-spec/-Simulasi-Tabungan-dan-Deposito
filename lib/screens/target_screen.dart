import 'package:flutter/material.dart';

import '../services/finance_calculator.dart';
import '../services/validators.dart';
import '../utils/formatters.dart';

/// Layar 4: hitung lama waktu untuk mencapai target (tidak disimpan).
class TargetScreen extends StatefulWidget {
  const TargetScreen({super.key});

  @override
  State<TargetScreen> createState() => _TargetScreenState();
}

class _TargetScreenState extends State<TargetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _initial = TextEditingController(text: '0');
  final _monthly = TextEditingController();
  final _rate = TextEditingController();
  final _target = TextEditingController();
  String? _result;
  bool _reached = false;

  @override
  void dispose() {
    _initial.dispose();
    _monthly.dispose();
    _rate.dispose();
    _target.dispose();
    super.dispose();
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _result = null);
      return;
    }
    final target = parseAmount(_target.text)!;
    final result = monthsToReachTarget(
      initialBalance: parseAmount(_initial.text)!,
      monthlyDeposit: parseAmount(_monthly.text)!,
      annualRate: parseRate(_rate.text)!,
      target: target,
    );
    setState(() {
      _reached = result != null;
      _result = result == null
          ? 'Target ${formatRupiah(target)} tidak tercapai dalam $maxTargetMonths bulan. '
              'Naikkan setoran atau bunga.'
          : 'Target tercapai dalam ${formatDuration(result.months)}.\n'
              'Saldo pada bulan itu: ${formatRupiah(result.balance)}.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hitung Waktu Mencapai Target')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('tInitial'),
              controller: _initial,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Saldo awal',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (v) => validateAmount(v, label: 'Saldo awal'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('tMonthly'),
              controller: _monthly,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Setoran bulanan',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (v) => validateAmount(v, label: 'Setoran bulanan'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('tRate'),
              controller: _rate,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Bunga per tahun',
                suffixText: '%',
                border: OutlineInputBorder(),
              ),
              validator: validateRate,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('tTarget'),
              controller: _target,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Target saldo',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              validator: (v) => validateAmount(v, label: 'Target saldo', allowZero: false),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('calcButton'),
              onPressed: _calculate,
              child: const Text('Hitung'),
            ),
            if (_result != null) ...[
              const SizedBox(height: 24),
              Card(
                color: _reached
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(_result!, key: const Key('targetResult')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
