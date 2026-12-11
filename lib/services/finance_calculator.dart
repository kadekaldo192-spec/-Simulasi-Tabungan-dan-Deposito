import '../models/simulation.dart';

/// Pajak bunga deposito (persen). Ubah di sini jika tarif berubah.
const int depositTaxPercent = 20;

/// Batas aman agar perhitungan target tidak berjalan selamanya (100 tahun).
const int maxTargetMonths = 1200;

/// Bagi bilangan bulat non-negatif dan bulatkan ke bilangan bulat terdekat.
/// Jika tepat di tengah (.5) dibulatkan ke genap (half-even / banker's
/// rounding). Cara ini yang cocok dengan contoh uji soal (Rp12.335.562).
int divRoundHalfEven(int numerator, int denominator) {
  final quotient = numerator ~/ denominator;
  final twiceRemainder = (numerator % denominator) * 2;
  if (twiceRemainder > denominator) return quotient + 1;
  if (twiceRemainder < denominator) return quotient;
  return quotient.isEven ? quotient : quotient + 1;
}

/// Bunga persen -> basis poin (6% = 600), supaya hitungan memakai bilangan bulat.
int toBasisPoints(double annualRatePercent) =>
    (annualRatePercent * 100).round();

/// Bunga satu bulan = saldo x bunga per tahun / 12, dibulatkan ke rupiah.
int monthlyInterest(int balance, double annualRatePercent) {
  return divRoundHalfEven(balance * toBasisPoints(annualRatePercent), 120000);
}

/// Satu baris tabel pertumbuhan.
class SavingsRow {
  const SavingsRow({
    required this.month,
    required this.openingBalance,
    required this.interest,
    required this.deposit,
    required this.closingBalance,
  });

  final int month;
  final int openingBalance;
  final int interest;
  final int deposit;
  final int closingBalance;
}

/// Hasil simulasi deposito.
class DepositResult {
  const DepositResult({
    required this.principal,
    required this.grossInterest,
    required this.tax,
    required this.netInterest,
  });

  final int principal;
  final int grossInterest;
  final int tax;
  final int netInterest;

  int get total => principal + netInterest;
}

/// Hasil hitung lama mencapai target.
class TargetResult {
  const TargetResult({required this.months, required this.balance});

  final int months;
  final int balance;
}

/// Ringkasan satu simulasi, dipakai untuk kartu dan perbandingan.
class SimulationSummary {
  const SimulationSummary({
    required this.finalBalance,
    required this.totalDeposited,
    required this.interestEarned,
  });

  final int finalBalance;
  final int totalDeposited;

  /// Bunga bersih (setelah pajak untuk deposito).
  final int interestEarned;
}

/// Simulasi tabungan: tiap akhir bulan bunga dihitung dari saldo, lalu
/// setoran bulanan ditambahkan. Saldo dibulatkan ke rupiah setiap bulan.
List<SavingsRow> simulateSavings({
  required int initialBalance,
  required int monthlyDeposit,
  required double annualRate,
  required int months,
}) {
  final rows = <SavingsRow>[];
  var balance = initialBalance;
  for (var month = 1; month <= months; month++) {
    final interest = monthlyInterest(balance, annualRate);
    final closing = balance + interest + monthlyDeposit;
    rows.add(SavingsRow(
      month: month,
      openingBalance: balance,
      interest: interest,
      deposit: monthlyDeposit,
      closingBalance: closing,
    ));
    balance = closing;
  }
  return rows;
}

/// Simulasi deposito: bunga = pokok x bunga/tahun x bulan / 12,
/// pajak [depositTaxPercent]% dari bunga.
DepositResult calculateDeposit({
  required int principal,
  required double annualRate,
  required int months,
}) {
  final gross = divRoundHalfEven(
    principal * toBasisPoints(annualRate) * months,
    120000,
  );
  final tax = divRoundHalfEven(gross * depositTaxPercent, 100);
  return DepositResult(
    principal: principal,
    grossInterest: gross,
    tax: tax,
    netInterest: gross - tax,
  );
}

/// Jumlah bulan sampai saldo >= target. Mengembalikan null jika target
/// tidak akan tercapai dalam [maxTargetMonths] bulan.
TargetResult? monthsToReachTarget({
  required int initialBalance,
  required int monthlyDeposit,
  required double annualRate,
  required int target,
}) {
  var balance = initialBalance;
  var month = 0;
  while (balance < target) {
    if (month >= maxTargetMonths) return null;
    balance = balance + monthlyInterest(balance, annualRate) + monthlyDeposit;
    month++;
  }
  return TargetResult(months: month, balance: balance);
}

/// Ringkasan hasil akhir satu simulasi tersimpan.
SimulationSummary summarize(Simulasi sim) {
  if (sim.type == SimulationType.deposit) {
    final result = calculateDeposit(
      principal: sim.initialAmount,
      annualRate: sim.annualRate,
      months: sim.months,
    );
    return SimulationSummary(
      finalBalance: result.total,
      totalDeposited: sim.initialAmount,
      interestEarned: result.netInterest,
    );
  }
  final rows = simulateSavings(
    initialBalance: sim.initialAmount,
    monthlyDeposit: sim.monthlyDeposit,
    annualRate: sim.annualRate,
    months: sim.months,
  );
  final finalBalance = rows.isEmpty ? sim.initialAmount : rows.last.closingBalance;
  final deposited = sim.initialAmount + sim.monthlyDeposit * sim.months;
  return SimulationSummary(
    finalBalance: finalBalance,
    totalDeposited: deposited,
    interestEarned: finalBalance - deposited,
  );
}
