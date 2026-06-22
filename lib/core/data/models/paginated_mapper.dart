import 'package:novel_translator_mobile/core/domain/entities/paginated.dart';

Paginated<T> parsePaginated<T>(
  Map<String, dynamic> json,
  T Function(Map<String, dynamic>) fromItemJson,
) {
  final items = (json['items'] as List<dynamic>? ?? [])
      .map((e) => fromItemJson(e as Map<String, dynamic>))
      .toList();

  final p = json['pagination'] as Map<String, dynamic>? ?? const {};
  return Paginated(
    items: items,
    page: PageInfo(
      page: (p['page'] as num?)?.toInt() ?? 1,
      limit: (p['limit'] as num?)?.toInt() ?? items.length,
      total: (p['total'] as num?)?.toInt() ?? items.length,
      totalPages: (p['total_pages'] as num?)?.toInt() ?? 1,
      hasNext: p['has_next'] as bool? ?? false,
      hasPrev: p['has_prev'] as bool? ?? false,
    ),
  );
}
