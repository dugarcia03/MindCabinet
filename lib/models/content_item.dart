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

  /// Original image URL the user pasted (source of truth for re-downloading).
  @HiveField(7)
  final String? imageUrl;

  /// Absolute path to the locally-cached image file (for offline display).
  @HiveField(8)
  final String? imagePath;

  /// Which part of the image to keep when cropping to a square (0..8),
  /// mapped as a 3x3 grid: 0=topLeft … 4=center … 8=bottomRight.
  /// Null defaults to center (4).
  @HiveField(9)
  final int? imageAlignment;

  const ContentItem({
    required this.id,
    required this.title,
    required this.typeId,
    required this.description,
    required this.links,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
    this.imagePath,
    this.imageAlignment,
  });

  ContentItem copyWith({
    String? title,
    String? typeId,
    String? description,
    List<RelatedLink>? links,
    DateTime? updatedAt,
    String? imageUrl,
    String? imagePath,
    int? imageAlignment,
  }) {
    return ContentItem(
      id: id,
      title: title ?? this.title,
      typeId: typeId ?? this.typeId,
      description: description ?? this.description,
      links: links ?? this.links,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePath: imagePath ?? this.imagePath,
      imageAlignment: imageAlignment ?? this.imageAlignment,
    );
  }

  /// Variant of copyWith that can explicitly clear the image fields to null
  /// (the normal copyWith can't set a nullable field back to null).
  /// Preserves [imageAlignment] unless overridden.
  ContentItem withImage({
    String? imageUrl,
    String? imagePath,
    int? imageAlignment,
  }) {
    return ContentItem(
      id: id,
      title: title,
      typeId: typeId,
      description: description,
      links: links,
      createdAt: createdAt,
      updatedAt: updatedAt,
      imageUrl: imageUrl,
      imagePath: imagePath,
      imageAlignment: imageAlignment ?? this.imageAlignment,
    );
  }
}
