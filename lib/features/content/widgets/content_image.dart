import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mind_cabinet/models/content_item.dart';

/// Shows an item's image with graceful fallbacks:
/// 1. local cached file (works offline),
/// 2. network image (if there's a URL but no local copy yet),
/// 3. a placeholder with the type icon.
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
    final path = item.imagePath;
    if (path != null && path.isNotEmpty && File(path).existsSync()) {
      return Image.file(
        File(path),
        height: height,
        width: width,
        fit: fit,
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
