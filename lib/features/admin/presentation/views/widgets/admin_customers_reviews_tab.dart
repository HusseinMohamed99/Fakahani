import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_avatar.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/admin/domain/admin_repo.dart';
import 'package:fakahani/features/admin/domain/dashboard_stats.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Customers tab (Stage 5): aggregated from real orders,
/// enriched with user documents. Search by name/email/phone.
class AdminCustomersTab extends StatefulWidget {
  const AdminCustomersTab({super.key, required this.customers});

  final List<AdminCustomer> customers;

  @override
  State<AdminCustomersTab> createState() => _AdminCustomersTabState();
}

class _AdminCustomersTabState extends State<AdminCustomersTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final needle = _query.trim().toLowerCase();
    final visible = widget.customers.where((customer) {
      if (needle.isEmpty) return true;
      return '${customer.name} ${customer.email} ${customer.phone}'
          .toLowerCase()
          .contains(needle);
    }).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: isArabic
                  ? 'دور باسم أو إيميل أو موبايل'
                  : 'Search name, email or phone',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? Center(
                  child: Text(
                    isArabic
                        ? 'لسه مفيش عملاء — أول طلب هيظهر هنا'
                        : 'No customers yet — the first order will show here',
                  ),
                )
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) {
                    final customer = visible[index];
                    final name = customer.name.isEmpty
                        ? (isArabic ? 'عميل فاكهاني' : 'Fakahani customer')
                        : customer.name;
                    return ListTile(
                      leading: AppAvatar(name: name, size: 44),
                      title: Text(name),
                      subtitle: Text(
                        <String>[
                          if (customer.email.isNotEmpty) customer.email,
                          if (customer.phone.isNotEmpty) customer.phone,
                          if (customer.lastOrderAt != null)
                            customer.lastOrderAt!
                                .toIso8601String()
                                .split('T')
                                .first,
                        ].join(' · '),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${adminNumText(customer.totalSpent)} '
                            '${isArabic ? 'جنيه' : 'EGP'}',
                            style: context.textStyles.labelLarge,
                          ),
                          Text(
                            isArabic
                                ? '${customer.ordersCount} طلب · '
                                      '${customer.loyaltyPoints} نقطة'
                                : '${customer.ordersCount} orders · '
                                      '${customer.loyaltyPoints} pts',
                            style: context.textStyles.bodySmall,
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Reviews moderation tab (Stage 5): every embedded product
/// review with approve / hide / delete. Hidden or
/// unapproved reviews never render to customers.
class AdminReviewsTab extends StatefulWidget {
  const AdminReviewsTab({super.key, required this.products});

  final List<ProductEntity> products;

  @override
  State<AdminReviewsTab> createState() => _AdminReviewsTabState();
}

class _AdminReviewsTabState extends State<AdminReviewsTab> {
  int _filter = 0; // 0 all, 1 visible, 2 hidden

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final entries = <(ProductEntity, ReviewEntity)>[
      for (final product in widget.products)
        for (final review in product.reviews)
          if (_filter == 0 ||
              (_filter == 1 && review.isVisible) ||
              (_filter == 2 && !review.isVisible))
            (product, review),
    ];
    final labels = isArabic
        ? const <String>['الكل', 'ظاهرة', 'مخفية']
        : const <String>['All', 'Visible', 'Hidden'];
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              for (var i = 0; i < labels.length; i++) ...[
                ChoiceChip(
                  label: Text(labels[i]),
                  selected: _filter == i,
                  onSelected: (_) => setState(() => _filter = i),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        Expanded(
          child: entries.isEmpty
              ? Center(
                  child: Text(
                    isArabic ? 'مفيش تقييمات هنا' : 'No reviews here',
                  ),
                )
              : ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final (product, review) = entries[index];
                    return Card(
                      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const FakahaniIcon(FakahaniIconKind.loyalty),
                                Gaps.w8,
                                Expanded(
                                  child: Text(
                                    '${product.nameFor(isArabic: isArabic)} · '
                                    '${review.name} · ★ '
                                    '${adminNumText(review.ratting)}',
                                    style: context.textStyles.labelLarge,
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    review.isVisible
                                        ? (isArabic ? 'ظاهر' : 'Visible')
                                        : (isArabic ? 'مخفي' : 'Hidden'),
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                            if (review.reviewDescription.trim().isNotEmpty) ...[
                              Gaps.h8,
                              Text(review.reviewDescription.trim()),
                            ],
                            Gaps.h12,
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  FilledButton.tonal(
                                    onPressed: review.isVisible
                                        ? null
                                        : () => _moderate(
                                            context,
                                            product,
                                            review,
                                            ReviewModeration.approve,
                                          ),
                                    child: Text(
                                      isArabic ? 'اعتمد واظهر' : 'Approve',
                                    ),
                                  ),
                                  Gaps.w8,
                                  OutlinedButton(
                                    onPressed: review.isVisible
                                        ? () => _moderate(
                                            context,
                                            product,
                                            review,
                                            ReviewModeration.hide,
                                          )
                                        : null,
                                    child: Text(isArabic ? 'اخفي' : 'Hide'),
                                  ),
                                  Gaps.w8,
                                  OutlinedButton(
                                    onPressed: () => _moderate(
                                      context,
                                      product,
                                      review,
                                      ReviewModeration.delete,
                                      confirm: true,
                                    ),
                                    child: Text(
                                      isArabic ? 'امسح' : 'Delete',
                                      style: TextStyle(
                                        color: context.colors.error,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _moderate(
    BuildContext context,
    ProductEntity product,
    ReviewEntity review,
    ReviewModeration action, {
    bool confirm = false,
  }) async {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    if (confirm) {
      final confirmed = await showAdminConfirm(
        context,
        title: isArabic ? 'مسح التقييم' : 'Delete review',
        message: isArabic
            ? 'التقييم هيتمسح نهائيًا من المنتج'
            : 'The review will be permanently removed from the product',
      );
      if (!confirmed || !context.mounted) return;
    }
    await context.read<AdminCubit>().moderateReview(
      product: product,
      review: review,
      action: action,
    );
  }
}
