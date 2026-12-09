import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:flutter/material.dart';

/// Label for a data-derived category, shared by the chips
/// row and the home section header.
String productCategoryLabel(
  BuildContext context,
  ProductCategory category,
) {
  final localization = context.localization;
  return switch (category) {
    ProductCategory.all => localization.all,
    ProductCategory.featured => localization.featured,
    ProductCategory.organic => localization.organic,
    ProductCategory.topRated => localization.top_rated,
  };
}

/// Horizontally scrolling category chips with real counts.
/// Categories with no products are hidden, except "all".
class CategoryChipsRow extends StatelessWidget {
  const CategoryChipsRow({
    super.key,
    required this.counts,
    required this.selected,
    required this.onSelected,
  });

  final Map<ProductCategory, int> counts;
  final ProductCategory selected;
  final ValueChanged<ProductCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final categories = ProductCategory.values.where((category) {
      return category == ProductCategory.all ||
          (counts[category] ?? 0) > 0;
    }).toList();
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => Gaps.w8,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selected;
          final count = counts[category] ?? 0;
          return ChoiceChip(
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) => onSelected(category),
            backgroundColor: colors.surface,
            selectedColor: colors.primary,
            side: BorderSide(
              color: isSelected ? colors.primary : colors.border,
            ),
            label: Text(
              '${productCategoryLabel(context, category)} · $count',
              style: context.textStyles.labelLarge.copyWith(
                color: isSelected ? colors.onPrimary : colors.onSurface,
              ),
            ),
          );
        },
      ),
    );
  }
}
