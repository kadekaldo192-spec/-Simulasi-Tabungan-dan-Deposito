import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/simulation.dart';
import '../providers/simulation_provider.dart';
import '../services/validators.dart';

/// Layar 2: form tambah / ubah simulasi (mode ubah jika [simulation] diisi).
class FormScreen extends StatefulWidget {
  const FormScreen({super.key, this.simulation});

  final Simulasi? simulation;

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _initial;
  late final TextEditingController _monthly;
  late final TextEditingController _rate;
  late final TextEditingController _months;
  late final TextEditingController _target;
  late SimulationType _type;
  bool _saving = false;

  bool get _editing => widget.simulation != null;
  bool get _isSavings => _type == SimulationType.savings;

  @override
  void initState() {
    super.initState();
    final s = widget.simulation;
    _type = s?.type ?? SimulationType.savings;
    _name = TextEditingController(text: s?.name ?? '');
    _initial = TextEditingController(text: s == null ? '' : '${s.initialAmount}');
    _monthly = TextEditingController(text: s == null ? '' : '${s.monthlyDeposit}');
    _rate = TextEditingController(
      text: s == null ? '' : s.annualRate.toString().replaceAll('.', ','),
    );
    _months = TextEditingController(text: s == null ? '' : '${s.months}');
    _target = TextEditingController(text: s?.targetAmount?.toString() ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _initial.dispose();
    _monthly.dispose();
    _rate.dispose();
    _months.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<SimulationProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);

    final targetText = _target.text.trim();
    final draft = Simulasi(
      id: widget.simulation?.id ?? 0,
      name: _name.text.trim(),
      type: _type,
      initialAmount: parseAmount(_initial.text)!,
      monthlyDeposit: _isSavings ? parseAmount(_monthly.text)! : 0,
      annualRate: parseRate(_rate.text)!,
      months: int.parse(_months.text.trim()),
      targetAmount: (_isSavings && targetText.isNotEmpty) ? parseAmount(targetText) : null,
      createdAt: widget.simulation?.createdAt ?? DateTime.now(),
    );

    try {
      if (_editing) {
        await provider.update(draft);
      } else {
        await provider.add(draft);
      }
      navigator.pop();
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Ubah Simulasi' : 'Simulasi Baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<SimulationType>(
              segments: const [
                ButtonSegment(
                  value: SimulationType.savings,
                  label: Text('Tabungan'),
                  icon: Icon(Icons.savings),
                ),
                ButtonSegment(
                  value: SimulationType.deposit,
                  label: Text('Deposito'),
                  icon: Icon(Icons.lock_clock),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (value) => setState(() => _type = value.first),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('nameField'),
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nama simulasi',
                border: OutlineInputBorder(),
              ),
              validator: validateName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('initialField'),
              controller: _initial,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _isSavings ? 'Saldo awal' : 'Pokok deposito',
                prefixText: 'Rp ',
                border: const OutlineInputBorder(),
              ),
              validator: (v) => validateAmount(
                v,
                label: _isSavings ? 'Saldo awal' : 'Pokok deposito',
                allowZero: _isSavings,
              ),
            ),
            if (_isSavings) ...[
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('monthlyField'),
                controller: _monthly,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Setoran bulanan',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => validateAmount(v, label: 'Setoran bulanan'),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('rateField'),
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
              key: const Key('monthsField'),
              controller: _months,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Lama',
                suffixText: 'bulan',
                border: OutlineInputBorder(),
              ),
              validator: validateMonths,
            ),
            if (_isSavings) ...[
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('targetField'),
                controller: _target,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target saldo (opsional)',
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => validateAmount(
                  v,
                  label: 'Target saldo',
                  required: false,
                  allowZero: false,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('saveButton'),
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
