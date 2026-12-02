import 'package:hive_ce/hive.dart';

part 'related_link.g.dart';

/// A reference associated with a content item.
///
/// Not limited to videos: any URL (an article, a summary to read later,
/// a video that inspired watching a series, etc.).
@HiveType(typeId: 1)
class RelatedLink {
  /// Human-friendly label, e.g. "Video that inspired me".
  @HiveField(0)
  final String label;

  @HiveField(1)
  final String url;

  /// Optional extra note about the link.
  @HiveField(2)
  final String? note;

  const RelatedLink({
    required this.label,
    required this.url,
    this.note,
  });
}
