import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Shared grid geometry for product lists, so the skeleton and
/// the real grid occupy exactly the same space. A fixed main
/// extent keeps the card (image + two-line name + price row)
/// from overflowing on narrow phones.
abstract final class ProductGridLayout {
  static const double mainAxisExtent = 296;
  static const double spacing = AppSpacing.sm;

  static const SliverGridDelegate delegate =
      SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 210,
        mainAxisExtent: mainAxisExtent,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
      );
}

/// Shimmer placeholder cards shown while products load, in
/// sliver form for scroll views and box form for plain grids.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key, this.itemCount = 6}) : asSliver = false;

  const ProductGridSkeleton.sliver({super.key, this.itemCount = 6})
    : asSliver = true;

  final int itemCount;
  final bool asSliver;

  @override
  Widget build(BuildContext context) {
    if (asSliver) {
      return SliverGrid.builder(
        gridDelegate: ProductGridLayout.delegate,
        itemCount: itemCount,
        itemBuilder: (context, index) => const _SkeletonCard(),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
      gridDelegate: ProductGridLayout.delegate,
      itemCount: itemCount,
      itemBuilder: (context, index) => const _SkeletonCard(),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Shimmer.fromColors(
      baseColor: colors.shimmerBase,
      highlightColor: colors.shimmerHighlight,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: _Block(color: colors.shimmerBase),
            ),
            Gaps.h12,
            _Block(color: colors.shimmerBase, height: 16),
            Gaps.h8,
            _Block(color: colors.shimmerBase, height: 12, width: 80),
            const Spacer(),
            _Block(color: colors.shimmerBase, height: 20, width: 110),
          ],
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.color, this.height, this.width});

  final Color color;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
    );
  }
}
