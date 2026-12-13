/// Rupees with Indian digit grouping, rounded to whole rupees: ₹12,34,567.
String formatInr(double value) {
  if (!value.isFinite) return '—';
  final digits = value.round().abs().toString();
  final sign = value.round() < 0 ? '-' : '';
  if (digits.length <= 3) return '$sign₹$digits';
  final head = digits
      .substring(0, digits.length - 3)
      .replaceAllMapped(RegExp(r'\B(?=(\d{2})+$)'), (_) => ',');
  return '$sign₹$head,${digits.substring(digits.length - 3)}';
}

/// ISO calendar date: 2026-12-01.
String formatDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

/// Rupees in lakh/crore for headline figures: ₹45 L, ₹35.8 L, ₹1.2 Cr.
String formatInrShort(double value) {
  String trim(double number) =>
      number.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');
  if (value >= 1e7) return '₹${trim(value / 1e7)} Cr';
  if (value >= 1e5) return '₹${trim(value / 1e5)} L';
  return formatInr(value);
}

/// Short day and month: 5 Dec.
String formatDayMonth(DateTime value) =>
    '${value.day} ${const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][value.month - 1]}';

/// Short day, month and time: 5 Dec, 4:05 PM. A dash when not known.
String formatDateTime(DateTime? value) {
  if (value == null) return '—';
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  return '${formatDayMonth(value)}, $hour:$minute ${value.hour < 12 ? 'AM' : 'PM'}';
}
