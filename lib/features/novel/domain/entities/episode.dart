class Episode {
  const Episode({
    required this.index,
    required this.name,
    required this.isRead,
    required this.createdAt,
  });

  final int index;
  final String name;
  final bool isRead;
  final String createdAt;
}
