import 'package:hive_ce/hive.dart';
import 'related_link.dart';

part 'content_item.g.dart';

/// A single stored piece of content / reference.
///
/// Minimum fields required by the project: title, type (category), description.
/// Extensible: new optional [HiveField]s can be added with increasing indices
/// without breaking existing data.
@HiveType(typeId: 2)
class ContentItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  /// Reference to the owning [ContentType.id].
  @HiveField(2)
  final String typeId;

  @HiveField(3)
  final String description;

  @HiveField(4)
  final List<RelatedLink> links;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime updatedAt;

  const ContentItem({
    required this.id,
    required this.title,
    required this.typeId,
    required this.description,
    required this.links,
    required this.createdAt,
    required this.updatedAt,
  });

  ContentItem copyWith({
    String? title,
    String? typeId,
    String? description,
    List<RelatedLink>? links,
    DateTime? updatedAt,
  }) {
    return ContentItem(
      id: id,
      title: title ?? this.title,
      typeId: typeId ?? this.typeId,
      description: description ?? this.description,
      links: links ?? this.links,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
