/// Format rupiah: 10616779 -> Rp10.616.779
String formatRupiah(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}Rp$buffer';
}

/// Format bunga: 6 -> "6%", 6.5 -> "6,5%"
String formatRate(double rate) {
  final text = rate == rate.roundToDouble()
      ? rate.toInt().toString()
      : rate.toString().replaceAll('.', ',');
  return '$text%';
}

/// 18 -> "18 bulan (1 tahun 6 bulan)"
String formatDuration(int months) {
  if (months < 12) return '$months bulan';
  final years = months ~/ 12;
  final rest = months % 12;
  final detail = rest == 0 ? '$years tahun' : '$years tahun $rest bulan';
  return '$months bulan ($detail)';
}
