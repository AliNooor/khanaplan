/// 7500 -> "7,500"
String groupThousands(int value) {
  final digits = value.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return value < 0 ? '-$out' : out.toString();
}

/// 7500 -> "Rs 7,500"
String formatRs(int value) => 'Rs ${groupThousands(value)}';
