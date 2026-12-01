/// Mengubah angka menjadi format rupiah, contoh: 15000 -> "Rp 15.000".
String formatRupiah(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final remaining = digits.length - i; // jumlah digit tersisa (termasuk ini)
    buffer.write(digits[i]);
    // Beri titik setiap 3 digit dari belakang.
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write('.');
    }
  }
  return 'Rp $buffer';
}