import 'package:hive_ce/hive.dart';

part 'content_type.g.dart';

/// A user-created content category (e.g. "Movie", "Book", "Podcast").
///
/// Types are created by the user at runtime; there is no fixed list.
/// Designed to be extensible: add new [HiveField]s with increasing indices
/// and old data stays readable.
@HiveType(typeId: 0)
class ContentType {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  /// Optional Material icon codepoint, so each type can show its own icon.
  @HiveField(2)
  final int? iconCodePoint;

  @HiveField(3)
  final DateTime createdAt;

  const ContentType({
    required this.id,
    required this.name,
    this.iconCodePoint,
    required this.createdAt,
  });

  ContentType copyWith({
    String? name,
    int? iconCodePoint,
  }) {
    return ContentType(
      id: id,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      createdAt: createdAt,
    );
  }
}
