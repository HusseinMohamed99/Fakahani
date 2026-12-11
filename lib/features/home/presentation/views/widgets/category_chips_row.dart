import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/entities/catalog_category.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:flutter/material.dart';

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
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length + 1,
        separatorBuilder: (context, index) => Gaps.w8,
        itemBuilder: (context, index) {
          final category = index == 0 ? null : categories[index - 1];
          final isSelected = category?.id == selected;
          final count = category == null
              ? products.length
              : counts[category.id] ?? 0;
          final label = category?.label(language) ?? context.localization.all;
          return ChoiceChip(
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) => onSelected(category?.id),
            backgroundColor: colors.surface,
            selectedColor: colors.primary,
            side: BorderSide(
              color: isSelected ? colors.primary : colors.border,
            ),
            label: Text(
              '$label · $count',
              maxLines: 1,
              softWrap: false,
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
