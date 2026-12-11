import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/product_filter/product_filter.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/app_section_header.dart';
import 'package:fakahani/core/widgets/scrollable_choice_row.dart';
import 'package:flutter/material.dart';

/// Label for a sort order, shared by the sheet and the
/// sort chips row on the search screen.
String productSortLabel(BuildContext context, ProductSort sort) {
  final localization = context.localization;
  return switch (sort) {
    ProductSort.relevance => localization.sort_relevance,
    ProductSort.priceAsc => localization.sort_price_asc,
    ProductSort.priceDesc => localization.sort_price_desc,
    ProductSort.rating => localization.sort_rating,
    ProductSort.nameAsc => localization.sort_name,
  };
}

/// Filter + sort bottom sheet. Edits a local copy of the
/// criteria and only reports back on Apply; the price slider
/// is bounded by the real result prices passed in [bounds].
class SearchFilterSheet extends StatefulWidget {
  const SearchFilterSheet({
    super.key,
    required this.criteria,
    required this.bounds,
    required this.onApply,
  });

  final ProductFilterCriteria criteria;
  final ({num min, num max})? bounds;
  final ValueChanged<ProductFilterCriteria> onApply;

  @override
  State<SearchFilterSheet> createState() => _SearchFilterSheetState();
}

class _SearchFilterSheetState extends State<SearchFilterSheet> {
  late ProductFilterCriteria _draft;
  late RangeValues _priceRange;

  @override
  void initState() {
    super.initState();
    _draft = widget.criteria;
    final bounds = widget.bounds;
    _priceRange = RangeValues(
      (_draft.minPrice ?? bounds?.min ?? 0).toDouble(),
      (_draft.maxPrice ?? bounds?.max ?? 0).toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final bounds = widget.bounds;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSectionHeader(title: localization.filters),
              Gaps.h16,
              Text(localization.sort_by, style: context.textStyles.titleMedium),
              Gaps.h8,
              ScrollableChoiceRow(
                spacing: AppSpacing.xs,

                children: [
                  for (final sort in ProductSort.values)
                    ChoiceChip(
                      label: Text(productSortLabel(context, sort)),
                      selected: _draft.sort == sort,
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() {
                          _draft = _draft.copyWith(sort: sort);
                        });
                      },
                    ),
                ],
              ),
              if (bounds != null && bounds.max > bounds.min) ...[
                Gaps.h20,
                Text(
                  localization.price_range,
                  style: context.textStyles.titleMedium,
                ),
                Gaps.h4,
                Text(
                  '${formatPriceValue(_priceRange.start)} - '
                  '${formatPriceValue(_priceRange.end)} '
                  '${localization.egp}',
                  style: context.textStyles.bodyMedium.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                RangeSlider(
                  values: _priceRange,
                  min: bounds.min.toDouble(),
                  max: bounds.max.toDouble(),
                  activeColor: context.colors.primary,
                  onChanged: (values) {
                    setState(() => _priceRange = values);
                  },
                ),
              ],
              Gaps.h12,
              Text(
                localization.min_rating,
                style: context.textStyles.titleMedium,
              ),
              Gaps.h8,
              ScrollableChoiceRow(
                spacing: AppSpacing.xs,
                children: [
                  for (final rating in const [0.0, 3.0, 4.0, 4.5])
                    ChoiceChip(
                      label: Text(
                        rating == 0
                            ? localization.all
                            : '${rating.toStringAsFixed(1)}+',
                      ),
                      selected: _draft.minRating == rating,
                      showCheckmark: false,
                      onSelected: (_) {
                        setState(() {
                          _draft = _draft.copyWith(minRating: rating);
                        });
                      },
                    ),
                ],
              ),
              Gaps.h12,
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(localization.only_organic),
                value: _draft.onlyOrganic,
                activeThumbColor: context.colors.primary,
                onChanged: (value) {
                  setState(() {
                    _draft = _draft.copyWith(onlyOrganic: value);
                  });
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(localization.only_featured),
                value: _draft.onlyFeatured,
                activeThumbColor: context.colors.primary,
                onChanged: (value) {
                  setState(() {
                    _draft = _draft.copyWith(onlyFeatured: value);
                  });
                },
              ),
              Gaps.h16,
              Row(
                children: [
                  Expanded(
                    child: AppButton.outlined(
                      label: localization.clear_filters,
                      onPressed: () {
                        widget.onApply(_draft.clearedFilters());
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  Gaps.w12,
                  Expanded(
                    child: AppButton.primary(
                      label: localization.apply_filters,
                      onPressed: () {
                        widget.onApply(_appliedCriteria());
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  ProductFilterCriteria _appliedCriteria() {
    final bounds = widget.bounds;
    if (bounds == null || bounds.max <= bounds.min) return _draft;
    final fullRange =
        _priceRange.start <= bounds.min && _priceRange.end >= bounds.max;
    if (fullRange) return _draft.copyWith(clearPriceRange: true);
    return _draft.copyWith(
      minPrice: _priceRange.start,
      maxPrice: _priceRange.end,
    );
  }
}
