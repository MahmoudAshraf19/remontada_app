import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../config/theme/app_radius.dart';
import '../extensions/context_extensions.dart';
import 'app_loading.dart';

/// Cached network image with consistent placeholder, error fallback, and clipping.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = AppRadius.mdBorder,
    this.semanticLabel,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Semantics(
      image: true,
      label: semanticLabel,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Container(
          width: width,
          height: height,
          color: colors.surfaceHigh,
          child: imageUrl.isEmpty
              ? Icon(
                  Icons.image_outlined,
                  color: colors.mutedText,
                )
              : CachedNetworkImage(
                  imageUrl: imageUrl,
                  width: width,
                  height: height,
                  fit: fit,
                  placeholder: (_, __) => const AppLoadingIndicator(size: 20),
                  errorWidget: (_, __, ___) => Icon(
                    Icons.broken_image_outlined,
                    color: colors.mutedText,
                  ),
                ),
        ),
      ),
    );
  }
}
