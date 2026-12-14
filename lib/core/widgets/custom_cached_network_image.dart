import 'package:cached_network_image/cached_network_image.dart';
import 'package:fakahani/features/review/data/review_photo.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/core/widgets/fruit_image_assets.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Network image that never shows a broken or empty box:
/// shimmer placeholder while loading, a token-colored fallback with
/// an icon on error or when the URL is missing/empty. No hard-coded
/// fallback URL (the old one embedded a storage token).
class CustomCachedNetworkImageWidget extends StatelessWidget {
  const CustomCachedNetworkImageWidget({
    super.key,
    required this.imageURL,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.memCacheWidth,
  });

  final String? imageURL;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  /// Decode width cap so grid thumbnails do not decode
  /// full-resolution photos into memory. Defaults to a
  /// grid-sized 600px; hero/details images pass ~1200.
  final int? memCacheWidth;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = borderRadius ?? BorderRadius.circular(AppRadius.lg);
    final url = imageURL?.trim() ?? '';

    final Widget image;
    final fruitAsset = FruitImageAssets.forUrl(url);
    final inlineBytes = decodeReviewPhoto(url);
    if (fruitAsset != null) {
      // Seeded fruit: transparent cutout on the surface,
      // never a photo rectangle. Contain + breathing room.
      image = Padding(
        padding: const EdgeInsets.all(6),
        child: Image.asset(
          fruitAsset,
          width: width,
          height: height,
          fit: BoxFit.contain,
          errorBuilder: (context, _, __) => _fallback(colors),
        ),
      );
    } else if (url.isEmpty) {
      image = _fallback(colors);
    } else if (inlineBytes != null) {
      // Inline base64 photo (review photos until Firebase
      // Storage is wired).
      image = Image.memory(
        inlineBytes,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, _, __) => _fallback(colors),
      );
    } else {
      image = CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        memCacheWidth: memCacheWidth ?? _defaultCacheWidth,
        placeholder: (context, _) => Shimmer.fromColors(
          baseColor: colors.shimmerBase,
          highlightColor: colors.shimmerHighlight,
          child: Container(
            width: width,
            height: height,
            color: colors.shimmerBase,
          ),
        ),
        errorWidget: (context, _, __) => _fallback(colors),
      );
    }

    return ClipRRect(borderRadius: radius, child: image);
  }

  int get _defaultCacheWidth {
    final w = width;
    if (w != null && w.isFinite && w > 0) {
      return (w * 2).round().clamp(100, 1200);
    }
    return 600;
  }

  Widget _fallback(AppColors colors) {
    return Container(
      width: width,
      height: height,
      color: colors.surfaceVariant,
      alignment: Alignment.center,
      // Identity leaf mark, never a broken-image symbol.
      child: FakahaniIcon(
        FakahaniIconKind.leaf,
        size: 36,
        color: colors.primary,
      ),
    );
  }
}
