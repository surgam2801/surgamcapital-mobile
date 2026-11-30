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
