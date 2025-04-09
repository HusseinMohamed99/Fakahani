import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/features/home/presentation/views/widgets/products_details_view_body.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProductsDetailsView extends StatelessWidget {
  const ProductsDetailsView({super.key, required this.productEntity});
  final ProductEntity productEntity;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customSecondaryAppBar(context, title: ''),
      body: ProductsDetailsViewBody(productEntity: productEntity),
    );
  }
}
