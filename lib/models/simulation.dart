/// Jenis simulasi yang didukung aplikasi.
enum SimulationType { savings, deposit }

extension SimulationTypeLabel on SimulationType {
  String get label => this == SimulationType.savings ? 'Tabungan' : 'Deposito';
}

/// Data utama aplikasi: satu simulasi tabungan atau deposito yang disimpan.
/// Kelas ini immutable; perubahan dibuat lewat [copyWith].
class Simulasi {
  const Simulasi({
    required this.id,
    required this.name,
    required this.type,
    required this.initialAmount,
    this.monthlyDeposit = 0,
    required this.annualRate,
    required this.months,
    this.targetAmount,
    required this.createdAt,
  });

  final int id;
  final String name;
  final SimulationType type;

  /// Saldo awal (tabungan) atau pokok deposito, dalam rupiah.
  final int initialAmount;

  /// Setoran per bulan (hanya tabungan), dalam rupiah.
  final int monthlyDeposit;

  /// Bunga per tahun dalam persen, misalnya 6 untuk 6%.
  final double annualRate;
  final int months;

  /// Target saldo (opsional, hanya tabungan).
  final int? targetAmount;
  final DateTime createdAt;

  Simulasi copyWith({
    int? id,
    String? name,
    SimulationType? type,
    int? initialAmount,
    int? monthlyDeposit,
    double? annualRate,
    int? months,
    int? targetAmount,
    bool clearTarget = false,
    DateTime? createdAt,
  }) {
    return Simulasi(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      initialAmount: initialAmount ?? this.initialAmount,
      monthlyDeposit: monthlyDeposit ?? this.monthlyDeposit,
      annualRate: annualRate ?? this.annualRate,
      months: months ?? this.months,
      targetAmount: clearTarget ? null : (targetAmount ?? this.targetAmount),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'type': type.name,
        'initialAmount': initialAmount,
        'monthlyDeposit': monthlyDeposit,
        'annualRate': annualRate,
        'months': months,
        'targetAmount': targetAmount,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Simulasi.fromMap(Map<String, dynamic> map) {
    return Simulasi(
      id: map['id'] as int,
      name: map['name'] as String,
      type: SimulationType.values.firstWhere(
        (t) => t.name == map['type'],
        orElse: () => SimulationType.savings,
      ),
      initialAmount: map['initialAmount'] as int,
      monthlyDeposit: (map['monthlyDeposit'] as int?) ?? 0,
      annualRate: (map['annualRate'] as num).toDouble(),
      months: map['months'] as int,
      targetAmount: map['targetAmount'] as int?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}
