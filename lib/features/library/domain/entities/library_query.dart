import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_query.freezed.dart';

/// User library status a followed novel can be filtered by. The [wire] value
/// is what the `/v1/novels/following` endpoint expects for its `status` query
/// param; [label] is the user-facing chip text.
enum LibraryStatus {
  reading('reading', 'Reading'),
  favourite('favourite', 'Favorites'),
  completed('completed', 'Finished');

  const LibraryStatus(this.wire, this.label);

  final String wire;
  final String label;
}

@freezed
abstract class LibraryQuery with _$LibraryQuery {
  const factory LibraryQuery({
    @Default(1) int page,
    @Default(20) int limit,
    @Default(LibraryStatus.reading) LibraryStatus status,
    String? q,
  }) = _LibraryQuery;
}
