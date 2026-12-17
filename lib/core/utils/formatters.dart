/// Rupees with Indian digit grouping, rounded to whole rupees: ₹12,34,567.
String formatInr(double value) {
  if (!value.isFinite) return '—';
  final digits = value.round().abs().toString();
  final sign = value.round() < 0 ? '\u2212' : '';
  if (digits.length <= 3) return '$sign₹$digits';
  final head = digits
      .substring(0, digits.length - 3)
      .replaceAllMapped(RegExp(r'\B(?=(\d{2})+$)'), (_) => ',');
  return '$sign₹$head,${digits.substring(digits.length - 3)}';
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Calendar date for people: 1 Dec 2026.
String formatDate(DateTime value) =>
    '${value.day} ${_months[value.month - 1]} ${value.year}';

/// Machine date for APIs and storage: 2026-12-01.
String formatIsoDate(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

/// Rupees with an explicit sign: +₹12,340 or −₹1,200 (true minus sign).
String formatSignedInr(double value) {
  if (!value.isFinite) return '—';
  if (value.round() == 0) return formatInr(0);
  return value > 0 ? '+${formatInr(value)}' : formatInr(value);
}

/// Percentage with an explicit sign: +12.4% or −3.1% (true minus sign).
String formatSignedPct(double value, {int decimals = 1}) {
  if (!value.isFinite) return '—';
  final fixed = value.abs().toStringAsFixed(decimals);
  if (double.parse(fixed) == 0) return '$fixed%';
  return '${value > 0 ? '+' : '\u2212'}$fixed%';
}

/// NAV in rupees, always four decimals: ₹123.4567.
String formatNav(double value) =>
    value.isFinite ? '₹${value.toStringAsFixed(4)}' : '—';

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
    '${value.day} ${_months[value.month - 1]}';

/// Short day, month and time: 5 Dec, 4:05 PM. A dash when not known.
String formatDateTime(DateTime? value) {
  if (value == null) return '—';
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  return '${formatDayMonth(value)}, $hour:$minute ${value.hour < 12 ? 'AM' : 'PM'}';
}
