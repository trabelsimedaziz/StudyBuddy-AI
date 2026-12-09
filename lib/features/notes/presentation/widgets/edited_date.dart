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

/// "Edited 7 Dec 2026" for a note tile (AC6). A null date is a write whose
/// server timestamp is still pending, so it was just edited.
String formatEditedDate(DateTime? updatedAt) {
  if (updatedAt == null) return 'Edited just now';
  final local = updatedAt.toLocal();
  return 'Edited ${local.day} ${_months[local.month - 1]} ${local.year}';
}
