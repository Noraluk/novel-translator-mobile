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

/// Formats an ISO timestamp as an absolute local date-time,
/// e.g. `3 Jul 2026 · 14:05`.
String formatDateTime(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return '';

  final local = date.toLocal();
  final hh = local.hour.toString().padLeft(2, '0');
  final mm = local.minute.toString().padLeft(2, '0');
  return '${local.day} ${_months[local.month - 1]} ${local.year} · $hh:$mm';
}

String compactTimeAgo(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return '';

  final now = DateTime.now();
  final local = date.toLocal();
  final diff = now.isBefore(local) ? Duration.zero : now.difference(local);

  if (diff.inMinutes < 1) return 'now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} hr ago';
  if (diff.inDays < 7) return '${diff.inDays} day ago';
  if (diff.inDays < 30) return '${(diff.inDays / 7).floor()} wk ago';
  if (diff.inDays < 365) return '${(diff.inDays / 30).floor()} mo ago';
  return '${(diff.inDays / 365).floor()} yr ago';
}
