class Paginated<T> {
  const Paginated({required this.items, required this.page});

  final List<T> items;
  final PageInfo page;

  Paginated<R> map<R>(R Function(T) convert) =>
      Paginated(items: items.map(convert).toList(), page: page);
}

class PageInfo {
  const PageInfo({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrev,
  });

  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final bool hasNext;
  final bool hasPrev;
}
