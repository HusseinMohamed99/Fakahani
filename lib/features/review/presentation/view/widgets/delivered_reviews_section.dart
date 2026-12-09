import 'dart:typed_data';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/repos/products_repo/products_repo.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/features/checkout/data/model/order_product_model.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/review/data/reviewed_orders_store.dart';
import 'package:fakahani/features/review/data/review_photo.dart';
import 'package:fakahani/features/review/domain/review_eligibility.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

/// Post-delivery reviews on the order details screen: one
/// rating + text form per distinct product, submitted
/// through the existing products repo review flow. A local
/// marker (plus `orderId` on the review itself) prevents a
/// duplicate review per order + product. A photo can be
/// attached with `image_picker` (gallery or camera),
/// previewed and removed before submitting; it is stored
/// inline (see review_photo.dart) in `photoUrl` and
/// displayed wherever reviews render.
class DeliveredReviewsSection extends StatefulWidget {
  const DeliveredReviewsSection({super.key, required this.order});

  final OrderPreviewEntity order;

  @override
  State<DeliveredReviewsSection> createState() =>
      _DeliveredReviewsSectionState();
}

class _DeliveredReviewsSectionState
    extends State<DeliveredReviewsSection> {
  final ReviewedOrdersStore _store = const ReviewedOrdersStore();
  late Set<String> _reviewedKeys;
  List<ProductEntity>? _catalogue;

  @override
  void initState() {
    super.initState();
    _reviewedKeys = _store.read();
  }

  Future<ProductEntity?> _resolveProduct(String code) async {
    List<ProductEntity>? catalogue = _catalogue;
    if (catalogue == null) {
      final result = await getIt<ProductsRepo>().getProducts();
      catalogue = result.fold<List<ProductEntity>>(
        (_) => <ProductEntity>[],
        (products) => products,
      );
      _catalogue = catalogue;
    }
    final List<ProductEntity> products =
        catalogue ?? const <ProductEntity>[];
    for (final product in products) {
      if (product.code == code) return product;
    }
    return null;
  }

  Future<bool> _submit({
    required OrderProductModel item,
    required double rating,
    required String text,
    String? photoUrl,
  }) async {
    final product = await _resolveProduct(item.code);
    if (product == null) return false;
    // Duplicate guard from the product's own reviews too
    // (covers reviews submitted from another device).
    final alreadyOnProduct = product.reviews.any(
      (review) => review.orderId == widget.order.orderId,
    );
    if (alreadyOnProduct) {
      await _store.markReviewed(
        orderId: widget.order.orderId,
        productCode: item.code,
      );
      if (mounted) {
        setState(() => _reviewedKeys = _store.read());
      }
      return true;
    }
    final user = getUser();
    final review = ReviewEntity(
      id: '${user.uId}_${widget.order.orderId}_${item.code}',
      name: user.name,
      image: user.image,
      ratting: rating,
      date: DateTime.now().toString(),
      reviewDescription: text,
      orderId: widget.order.orderId,
      photoUrl: photoUrl,
    );
    final result = await getIt<ProductsRepo>().addReviewToProduct(
      product.id,
      review,
    );
    final done = result.fold((_) => false, (_) => true);
    if (done) {
      await _store.markReviewed(
        orderId: widget.order.orderId,
        productCode: item.code,
      );
      if (mounted) {
        setState(() => _reviewedKeys = _store.read());
      }
    }
    return done;
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    final codes = distinctReviewableCodes(
      widget.order.orderProducts.map((p) => p.code),
    );
    if (codes.isEmpty) return const SizedBox.shrink();
    final itemsByCode = <String, OrderProductModel>{
      for (final item in widget.order.orderProducts)
        item.code: item,
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localization.rate_your_order,
            style: context.textStyles.titleMedium,
          ),
          Gaps.h4,
          Text(
            localization.review_photo_note,
            style: context.textStyles.bodySmall.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          Gaps.h12,
          for (final code in codes) ...[
            _ProductReviewForm(
              item: itemsByCode[code]!,
              alreadyReviewed: !canReviewOrderProduct(
                status: widget.order.orderStatus,
                orderId: widget.order.orderId,
                productCode: code,
                reviewedKeys: _reviewedKeys,
              ),
              onSubmit: (rating, text, photoUrl) => _submit(
                item: itemsByCode[code]!,
                rating: rating,
                text: text,
                photoUrl: photoUrl,
              ),
            ),
            if (code != codes.last) const Divider(height: 32),
          ],
        ],
      ),
    );
  }
}

class _ProductReviewForm extends StatefulWidget {
  const _ProductReviewForm({
    required this.item,
    required this.alreadyReviewed,
    required this.onSubmit,
  });

  final OrderProductModel item;
  final bool alreadyReviewed;
  final Future<bool> Function(
    double rating,
    String text,
    String? photoUrl,
  ) onSubmit;

  @override
  State<_ProductReviewForm> createState() =>
      _ProductReviewFormState();
}

class _ProductReviewFormState extends State<_ProductReviewForm> {
  final TextEditingController _controller = TextEditingController();
  double _rating = 5;
  bool _submitting = false;
  String? _photoDataUri;
  Uint8List? _photoBytes;

  Future<void> _pickPhoto(ImageSource source) async {
    final localization = context.localization;
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 55,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      final encoded = encodeReviewPhoto(bytes);
      if (!mounted) return;
      if (encoded == null) {
        context.showSnackBar(localization.review_photo_too_large);
        return;
      }
      setState(() {
        _photoBytes = bytes;
        _photoDataUri = encoded;
      });
    } on PlatformException {
      // Permission denied or no camera/gallery available.
      if (mounted) {
        context.showSnackBar(localization.review_photo_pick_failed);
      }
    } catch (_) {
      if (mounted) {
        context.showSnackBar(localization.review_photo_pick_failed);
      }
    }
  }

  Future<void> _choosePhotoSource() async {
    final localization = context.localization;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(localization.review_photo_gallery),
              onTap: () =>
                  Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(localization.review_photo_camera),
              onTap: () =>
                  Navigator.pop(sheetContext, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source != null && mounted) await _pickPhoto(source);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: SizedBox(
                width: 44,
                height: 44,
                child: CustomCachedNetworkImageWidget(
                  imageURL: widget.item.imageUrl,
                ),
              ),
            ),
            Gaps.w12,
            Expanded(
              child: Text(
                widget.item.name,
                style: context.textStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        Gaps.h8,
        if (widget.alreadyReviewed)
          Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 18,
                color: colors.primary,
              ),
              Gaps.w4,
              Text(
                localization.review_already_submitted,
                style: context.textStyles.bodyMedium.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          )
        else ...[
          Row(
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  key: ValueKey(
                    'review-star-${widget.item.code}-$star',
                  ),
                  onPressed: () =>
                      setState(() => _rating = star.toDouble()),
                  icon: Icon(
                    _rating >= star
                        ? Icons.star
                        : Icons.star_border,
                    color: colors.accent,
                    size: 30,
                  ),
                ),
            ],
          ),
          Gaps.h8,
          TextField(
            key: ValueKey('review-text-${widget.item.code}'),
            controller: _controller,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: localization.rate_product_hint,
              border: const OutlineInputBorder(),
            ),
          ),
          Gaps.h12,
          if (_photoBytes != null) ...[
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Image.memory(
                    _photoBytes!,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: IconButton.filled(
                    key: ValueKey(
                      'remove-review-photo-${widget.item.code}',
                    ),
                    tooltip: localization.review_remove_photo,
                    onPressed: _submitting
                        ? null
                        : () => setState(() {
                              _photoBytes = null;
                              _photoDataUri = null;
                            }),
                    icon: const Icon(Icons.close),
                  ),
                ),
              ],
            ),
            Gaps.h12,
          ] else ...[
            OutlinedButton.icon(
              key: ValueKey('add-review-photo-${widget.item.code}'),
              onPressed: _submitting ? null : _choosePhotoSource,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: Text(localization.review_add_photo),
            ),
            Gaps.h12,
          ],
          AppButton.primary(
            key: ValueKey('submit-review-${widget.item.code}'),
            label: localization.submit_review,
            icon: Icons.rate_review_outlined,
            isLoading: _submitting,
            onPressed: _submitting
                ? null
                : () async {
                    setState(() => _submitting = true);
                    final done = await widget.onSubmit(
                      _rating,
                      _controller.text.trim(),
                      _photoDataUri,
                    );
                    if (!mounted) return;
                    setState(() => _submitting = false);
                    context.showSnackBar(
                      done
                          ? localization.review_submitted
                          : localization.review_submit_failed,
                    );
                  },
          ),
        ],
      ],
    );
  }
}
