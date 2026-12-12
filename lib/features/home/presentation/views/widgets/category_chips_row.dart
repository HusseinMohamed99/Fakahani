import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:flutter/material.dart';

/// Category tiles (redesign, Noon-inspired): one elegant
/// horizontally scrollable row of photo tiles — real product
/// photo per category, label + count, magenta ring when
/// selected. Never wraps, no orphan item. Filtering behavior
/// is unchanged (tap selects, All clears).
class CategoryChipsRow extends StatelessWidget {
  const CategoryChipsRow({
    super.key,
    required this.products,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<ProductEntity> products;
  final List<CatalogCategory> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final language = Localizations.localeOf(context).languageCode;
    final counts = <String?, int>{};
    for (final product in products) {
      counts.update(
        product.categoryId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    // Distinct photo per category: never reuse a photo URL
    // already shown on an earlier tile (the old first-product
    // pick made "All" and stone-fruit share the apricot shot).
    final photos = <String?, String?>{};
    final usedPhotos = <String>{};
    for (final category in categories) {
      for (final product in products) {
        if (product.categoryId != category.id) continue;
        final url = product.imageURL ?? '';
        if (url.isEmpty || usedPhotos.contains(url)) continue;
        photos[category.id] = url;
        usedPhotos.add(url);
        break;
      }
    }
    // "All" gets a 2x2 collage of distinct category photos
    // instead of borrowing one category's picture.
    final allCollage = photos.values.whereType<String>().take(4).toList();
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => Gaps.w12,
        itemBuilder: (context, index) {
          final category = index == 0 ? null : categories[index - 1];
          final isSelected = category?.id == selected;
          final count = category == null
              ? products.length
              : counts[category.id] ?? 0;
          final label = category?.label(language) ?? context.localization.all;
          final photo = category == null ? null : photos[category.id];
          return Semantics(
            button: true,
            selected: isSelected,
            label: label,
            child: InkWell(
              onTap: () => onSelected(category?.id),
              borderRadius: BorderRadius.circular(AppRadius.xl),
              child: SizedBox(
                width: 76,
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected ? colors.primary : colors.border,
                          width: isSelected ? 2.5 : 1.2,
                        ),
                        color: isSelected
                            ? colors.primaryContainer
                            : colors.surface,
                      ),
                      child: ClipOval(
                        child: category == null && allCollage.isNotEmpty
                            ? _AllCollage(photos: allCollage)
                            : photo == null || photo.isEmpty
                            ? ColoredBox(
                                color: colors.primaryContainer,
                                child: const Center(
                                  child: FakahaniIcon(
                                    FakahaniIconKind.leaf,
                                    size: 28,
                                  ),
                                ),
                              )
                            : CustomCachedNetworkImageWidget(
                                imageURL: photo,
                                width: 58,
                                height: 58,
                                fit: BoxFit.cover,
                                borderRadius: BorderRadius.circular(29),
                              ),
                      ),
                    ),
                    Gaps.h4,
                    Text(
                      '$label · $count',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: context.textStyles.bodySmall.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: isSelected ? colors.primary : colors.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 2x2 photo collage for the "All" tile: distinct category
/// photos, so it never duplicates a single category's image.
class _AllCollage extends StatelessWidget {
  const _AllCollage({required this.photos});

  final List<String> photos;

  @override
  Widget build(BuildContext context) {
    Widget cell(int index) {
      if (index >= photos.length) {
        return ColoredBox(color: context.colors.primaryContainer);
      }
      return CustomCachedNetworkImageWidget(
        imageURL: photos[index],
        width: 29,
        height: 29,
        fit: BoxFit.cover,
        borderRadius: BorderRadius.zero,
      );
    }

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(child: cell(0)),
              Expanded(child: cell(1)),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(child: cell(2)),
              Expanded(child: cell(3)),
            ],
          ),
        ),
      ],
    );
  }
}
