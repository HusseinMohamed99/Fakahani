import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/home/domain/entities/cart_item_entity.dart';
import 'package:fakahani/features/recipes/domain/fruit_recipes.dart';
import 'package:flutter/material.dart';

/// Quick recipes from the fruit in the cart (Stage 5).
/// Renders nothing when no recipe matches — never filler.
class CartRecipesSection extends StatelessWidget {
  const CartRecipesSection({super.key, required this.cartItems});

  final List<CartItemEntity> cartItems;

  @override
  Widget build(BuildContext context) {
    final recipes = recipesForCart(cartItems);
    if (recipes.isEmpty) return const SizedBox.shrink();
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const FakahaniIcon(FakahaniIconKind.leaf, size: 26),
            Gaps.w8,
            Text(
              isArabic ? 'وصفات سريعة من سلتك' : 'Quick recipes from your cart',
              style: context.textStyles.titleMedium,
            ),
          ],
        ),
        Gaps.h12,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final recipe in recipes) ...[
                SizedBox(
                  width: 220,
                  child: Material(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      onTap: () => _showRecipe(context, recipe, isArabic),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                          border: Border.all(color: colors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              recipe.titleFor(isArabic: isArabic),
                              style: context.textStyles.labelLarge,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Gaps.h4,
                            Text(
                              isArabic
                                  ? '${recipe.minutes} دقايق · '
                                        '${recipe.ingredientsAr.length} مكونات'
                                  : '${recipe.minutes} min · '
                                        '${recipe.ingredientsEn.length} '
                                        'ingredients',
                              style: context.textStyles.bodySmall.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            Gaps.h8,
                            Text(
                              recipe
                                  .ingredientsFor(isArabic: isArabic)
                                  .take(3)
                                  .join(' · '),
                              style: context.textStyles.bodySmall,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Gaps.w12,
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showRecipe(
    BuildContext context,
    FruitRecipe recipe,
    bool isArabic,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                recipe.titleFor(isArabic: isArabic),
                style: sheetContext.textStyles.titleLarge,
              ),
              Gaps.h4,
              Text(
                isArabic
                    ? '${recipe.minutes} دقايق'
                    : '${recipe.minutes} minutes',
                style: sheetContext.textStyles.bodyMedium,
              ),
              Gaps.h16,
              Text(
                isArabic ? 'المكونات' : 'Ingredients',
                style: sheetContext.textStyles.labelLarge,
              ),
              for (final ingredient in recipe.ingredientsFor(
                isArabic: isArabic,
              ))
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text('• $ingredient'),
                ),
              Gaps.h16,
              Text(
                isArabic ? 'الخطوات' : 'Steps',
                style: sheetContext.textStyles.labelLarge,
              ),
              for (
                var i = 0;
                i < recipe.stepsFor(isArabic: isArabic).length;
                i++
              )
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    '${i + 1}. ${recipe.stepsFor(isArabic: isArabic)[i]}',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
