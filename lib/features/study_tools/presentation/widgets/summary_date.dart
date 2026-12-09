const List<String> _months = [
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

/// "Generated 2 Dec 2026" (AC4). A null date is a summary whose server
/// timestamp is still pending, so it was just generated.
String formatSummaryDate(DateTime? generatedAt) {
  if (generatedAt == null) return 'Generated just now';
  final local = generatedAt.toLocal();
  return 'Generated ${local.day} ${_months[local.month - 1]} ${local.year}';
}
