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

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "3 Jan"
String formatDay(DateTime date) => '${date.day} ${_months[date.month - 1]}';

/// Monday 14 Dec -> "14–20 Dec", Monday 28 Dec -> "28 Dec–3 Jan"
String formatWeek(DateTime monday) {
  final sunday = DateTime(monday.year, monday.month, monday.day + 6);
  final start = monday.month == sunday.month ? '${monday.day}' : '${monday.day} ${_months[monday.month - 1]}';
  return '$start–${sunday.day} ${_months[sunday.month - 1]}';
}
