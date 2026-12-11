import 'package:flutter_test/flutter_test.dart';
import 'package:simulasi_tabungan/models/simulation.dart';
import 'package:simulasi_tabungan/services/finance_calculator.dart';
import 'package:simulasi_tabungan/services/validators.dart';
import 'package:simulasi_tabungan/utils/formatters.dart';

void main() {
  group('Contoh uji dari soal', () {
    test('Deposito Rp10.000.000, 6%, 1 bulan: bunga 50.000, pajak 10.000, bersih 40.000', () {
      final r = calculateDeposit(principal: 10000000, annualRate: 6, months: 1);
      expect(r.grossInterest, 50000);
      expect(r.tax, 10000);
      expect(r.netInterest, 40000);
      expect(r.total, 10040000);
    });

    test('Tabungan Rp10.000.000 tanpa setoran, 6%, 12 bulan: Rp10.616.779', () {
      final rows = simulateSavings(
        initialBalance: 10000000,
        monthlyDeposit: 0,
        annualRate: 6,
        months: 12,
      );
      expect(rows.length, 12);
      expect(rows.last.closingBalance, 10616779);
    });

    test('Setoran 1 juta/bulan, 6%, target 12 juta: bulan ke-12, saldo Rp12.335.562', () {
      final result = monthsToReachTarget(
        initialBalance: 0,
        monthlyDeposit: 1000000,
        annualRate: 6,
        target: 12000000,
      );
      expect(result, isNotNull);
      expect(result!.months, 12);
      expect(result.balance, 12335562);
    });
  });

  group('Aturan bisnis lain', () {
    test('Urutan bulan: bunga dari saldo awal bulan, lalu setoran ditambahkan', () {
      final rows = simulateSavings(
        initialBalance: 1000000,
        monthlyDeposit: 100000,
        annualRate: 12,
        months: 2,
      );
      expect(rows[0].interest, 10000); // 1.000.000 x 12% / 12
      expect(rows[0].closingBalance, 1110000);
      expect(rows[1].interest, 11100); // dari saldo 1.110.000
      expect(rows[1].closingBalance, 1221100);
    });

    test('Pajak bunga deposito 20%', () {
      expect(depositTaxPercent, 20);
      final r = calculateDeposit(principal: 5000000, annualRate: 6, months: 12);
      expect(r.grossInterest, 300000);
      expect(r.tax, 60000);
      expect(r.netInterest, 240000);
    });

    test('Pembulatan half-even ke rupiah terdekat', () {
      expect(divRoundHalfEven(10, 4), 2); // 2,5 -> 2
      expect(divRoundHalfEven(14, 4), 4); // 3,5 -> 4
      expect(divRoundHalfEven(11, 4), 3); // 2,75 -> 3
      expect(divRoundHalfEven(9, 4), 2); // 2,25 -> 2
    });

    test('Target sudah terpenuhi di awal = 0 bulan', () {
      final r = monthsToReachTarget(
        initialBalance: 5000000,
        monthlyDeposit: 0,
        annualRate: 0,
        target: 5000000,
      );
      expect(r!.months, 0);
    });

    test('Target tidak tercapai jika tanpa setoran dan tanpa bunga', () {
      final r = monthsToReachTarget(
        initialBalance: 1000,
        monthlyDeposit: 0,
        annualRate: 0,
        target: 2000,
      );
      expect(r, isNull);
    });

    test('summarize tabungan dan deposito', () {
      final savings = Simulasi(
        id: 1,
        name: 'A',
        type: SimulationType.savings,
        initialAmount: 10000000,
        annualRate: 6,
        months: 12,
        createdAt: DateTime(2026, 12, 11),
      );
      final s = summarize(savings);
      expect(s.finalBalance, 10616779);
      expect(s.interestEarned, 616779);

      final deposit = savings.copyWith(type: SimulationType.deposit, months: 1);
      expect(summarize(deposit).finalBalance, 10040000);
    });
  });

  group('Model', () {
    test('toMap dan fromMap saling mengembalikan data', () {
      final sim = Simulasi(
        id: 7,
        name: 'Dana darurat',
        type: SimulationType.savings,
        initialAmount: 1000000,
        monthlyDeposit: 500000,
        annualRate: 5.5,
        months: 24,
        targetAmount: 20000000,
        createdAt: DateTime(2026, 12, 11, 10),
      );
      final copy = Simulasi.fromMap(sim.toMap());
      expect(copy.id, 7);
      expect(copy.name, 'Dana darurat');
      expect(copy.type, SimulationType.savings);
      expect(copy.annualRate, 5.5);
      expect(copy.targetAmount, 20000000);
      expect(copy.createdAt, DateTime(2026, 12, 11, 10));
    });
  });

  group('Validasi dan format', () {
    test('validateAmount menolak kosong, huruf, dan nol bila tidak boleh', () {
      expect(validateAmount('', label: 'Saldo awal'), 'Saldo awal wajib diisi');
      expect(validateAmount('abc', label: 'Saldo awal'), isNotNull);
      expect(validateAmount('0', label: 'Target', allowZero: false), 'Target harus lebih dari 0');
      expect(validateAmount('', label: 'Target', required: false), isNull);
      expect(validateAmount('10.000.000', label: 'Saldo awal'), isNull);
    });

    test('validateRate dan validateMonths', () {
      expect(validateRate(''), 'Bunga per tahun wajib diisi');
      expect(validateRate('101'), 'Bunga per tahun maksimal 100%');
      expect(validateRate('6,5'), isNull);
      expect(validateMonths('0'), 'Lama minimal 1 bulan');
      expect(validateMonths('601'), isNotNull);
      expect(validateMonths('12'), isNull);
    });

    test('formatRupiah, formatRate, dan parseRate', () {
      expect(formatRupiah(10616779), 'Rp10.616.779');
      expect(formatRupiah(0), 'Rp0');
      expect(formatRate(6), '6%');
      expect(formatRate(6.5), '6,5%');
      expect(parseRate('6,5'), 6.5);
    });
  });
}
