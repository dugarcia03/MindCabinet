import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mind_cabinet/models/content_item.dart';

/// Maps a stored 3x3 index (0..8) to a Flutter [Alignment].
/// Defaults to center for null/out-of-range values.
Alignment alignmentFromIndex(int? index) {
  switch (index) {
    case 0:
      return Alignment.topLeft;
    case 1:
      return Alignment.topCenter;
    case 2:
      return Alignment.topRight;
    case 3:
      return Alignment.centerLeft;
    case 5:
      return Alignment.centerRight;
    case 6:
      return Alignment.bottomLeft;
    case 7:
      return Alignment.bottomCenter;
    case 8:
      return Alignment.bottomRight;
    case 4:
    default:
      return Alignment.center;
  }
}

/// Shows an item's image with graceful fallbacks:
/// 1. local cached file (works offline),
/// 2. network image (if there's a URL but no local copy yet),
/// 3. a placeholder with the type icon.
///
/// When cropped (BoxFit.cover), the visible region follows the item's
/// stored [ContentItem.imageAlignment].
class ContentImage extends StatelessWidget {
  final ContentItem item;
  final IconData placeholderIcon;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const ContentImage({
    super.key,
    required this.item,
    required this.placeholderIcon,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget child = _buildImage(context);
    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }

  Widget _buildImage(BuildContext context) {
    final align = alignmentFromIndex(item.imageAlignment);
    final path = item.imagePath;
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return Image.file(
        File(path),
        height: height,
        width: width,
        fit: fit,
        alignment: align,
        errorBuilder: (_, __, ___) => _placeholder(context),
      );
    }

    final url = item.imageUrl;
    if (url != null && url.trim().isNotEmpty) {
      return Image.network(
        url,
        height: height,
        width: width,
        fit: fit,
        alignment: align,
        errorBuilder: (_, __, ___) => _placeholder(context),
        loadingBuilder: (context, img, progress) =>
            progress == null ? img : _placeholder(context),
      );
    }

    return _placeholder(context);
  }

  Widget _placeholder(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: width,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer.withValues(alpha: 0.6),
            scheme.surfaceContainerHighest,
          ],
        ),
      ),
      child: Icon(placeholderIcon, size: 40, color: scheme.primary),
    );
  }
}
