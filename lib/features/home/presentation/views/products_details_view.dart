import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/share/product_share.dart';
import 'package:fakahani/core/widgets/product_labels.dart' show isArabicLocale;
import 'package:fakahani/features/home/presentation/views/widgets/products_details_view_body.dart';
import 'package:flutter/material.dart';

class ProductsDetailsView extends StatelessWidget {
  const ProductsDetailsView({super.key, required this.productEntity});
  final ProductEntity productEntity;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          productEntity.nameFor(isArabic: isArabicLocale(context)),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: isArabicLocale(context) ? 'مشاركة' : 'Share',
            onPressed: () => ProductShare.share(
              context,
              productEntity,
              isArabic: isArabicLocale(context),
            ),
          ),
        ],
      ),
      body: ProductsDetailsViewBody(productEntity: productEntity),
    );
  }
}
