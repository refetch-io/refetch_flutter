/// `12345` → `12,345`.
String formatCount(int value) {
  final digits = value.abs().toString();
  final out = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}

/// `425380` → `425.4K`, `1520000` → `1.5M`, as the web's `compactNumber`.
String compactCount(int value) {
  String scaled(double n, String unit) {
    final text = n.toStringAsFixed(1);
    return '${text.endsWith('.0') ? text.substring(0, text.length - 2) : text}$unit';
  }

  if (value >= 1000000) return scaled(value / 1000000, 'M');
  if (value >= 1000) return scaled(value / 1000, 'K');
  return '$value';
}
