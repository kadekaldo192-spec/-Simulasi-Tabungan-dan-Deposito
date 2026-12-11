// Validasi dan parsing input form. Murni Dart, tanpa widget, sehingga mudah diuji.

const int maxAmount = 1000000000000; // Rp1 triliun
const int maxMonths = 600; // 50 tahun

/// Ubah teks ("10.000.000", "Rp 10000000") menjadi bilangan bulat, atau null.
int? parseAmount(String? input) {
  if (input == null) return null;
  final cleaned = input.replaceAll(RegExp(r'[\s.]|Rp', caseSensitive: false), '');
  if (cleaned.isEmpty || !RegExp(r'^\d+$').hasMatch(cleaned)) return null;
  return int.tryParse(cleaned);
}

/// Ubah teks bunga ("6", "6,5", "6.25") menjadi double, atau null.
double? parseRate(String? input) {
  if (input == null) return null;
  final cleaned = input.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(cleaned)) return null;
  return double.tryParse(cleaned);
}

String? validateName(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Nama simulasi wajib diisi';
  if (text.length < 3) return 'Nama simulasi minimal 3 karakter';
  if (text.length > 40) return 'Nama simulasi maksimal 40 karakter';
  return null;
}

String? validateAmount(
  String? value, {
  required String label,
  bool required = true,
  bool allowZero = true,
}) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) {
    return required ? '$label wajib diisi' : null;
  }
  final amount = parseAmount(text);
  if (amount == null) return '$label harus berupa angka bulat, tanpa huruf';
  if (!allowZero && amount <= 0) return '$label harus lebih dari 0';
  if (amount > maxAmount) return '$label terlalu besar (maksimal Rp1 triliun)';
  return null;
}

String? validateRate(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Bunga per tahun wajib diisi';
  final rate = parseRate(text);
  if (rate == null) return 'Bunga harus berupa angka, contoh 6 atau 6,5';
  if (rate > 100) return 'Bunga per tahun maksimal 100%';
  return null;
}

String? validateMonths(String? value) {
  final text = value?.trim() ?? '';
  if (text.isEmpty) return 'Lama (bulan) wajib diisi';
  final months = int.tryParse(text);
  if (months == null) return 'Lama harus berupa bilangan bulat';
  if (months < 1) return 'Lama minimal 1 bulan';
  if (months > maxMonths) return 'Lama maksimal $maxMonths bulan (50 tahun)';
  return null;
}
