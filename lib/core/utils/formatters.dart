/// Memformat angka harga menjadi `Rp .../bulan`, misalnya `Rp 1.500.000/bulan`.
String formatRupiahPerMonth(int price) {
  final isNegative = price < 0;
  final digits = price.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }

  final prefix = isNegative ? '-Rp ' : 'Rp ';
  return '$prefix$buffer/bulan';
}

/// Menormalisasi nomor WhatsApp ke format internasional `62...` (tanpa tanda `+`).
String normalizeWhatsappNumber(String phone) {
  final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.isEmpty) {
    return '';
  }
  if (digits.startsWith('0')) {
    return '62${digits.substring(1)}';
  }
  if (digits.startsWith('62')) {
    return digits;
  }
  if (digits.startsWith('8')) {
    return '62$digits';
  }
  return digits;
}

/// Membentuk tautan `https://wa.me/62...` dari nomor WhatsApp pemilik kos.
Uri buildWhatsappUri(String phone) {
  final normalized = normalizeWhatsappNumber(phone);
  return Uri.parse('https://wa.me/$normalized');
}
