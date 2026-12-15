import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/navigation_extension.dart';
import 'package:fakahani/core/helpers/functions/app_logs.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/routing/routes.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/core/widgets/custom_action_button.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/product_labels.dart' show isArabicLocale;
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FruitItem extends StatelessWidget {
  const FruitItem({
    super.key,
    required this.productEntity,
    required this.index,
    required this.addCartFunction,
    required this.addFavoriteFunction,
  });
  final ProductEntity productEntity;
  final int index;
  final VoidCallback? addCartFunction;
  final VoidCallback addFavoriteFunction;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.pushNamed(Routes.productDetailsView, arguments: productEntity);
        AppLogs.infoLog('Product Item Pressed index: $index');
      },
      child: Container(
        decoration: ShapeDecoration(
          color: ColorManager.cardBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadiusMedium).r,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Column(
                children: [
                  verticalSpacing(kSpacingDefault),
                  Flexible(
                    child: CustomCachedNetworkImageWidget(
                      imageURL: productEntity.imageURL,
                    ),
                  ),
                  verticalSpacing(kSpacingXLarge),
                  ListTile(
                    title: Text(
                      productEntity.nameFor(isArabic: isArabicLocale(context)),
                      textAlign: TextAlign.right,
                      style: TextStyleManager.semiBold13(
                        context: context,
                      ).copyWith(color: ColorManager.darkBlack),
                    ),
                    subtitle: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text:
                                '${productEntity.price} '
                                '${context.localization.egp}',
                            style: TextStyleManager.bold13(
                              context: context,
                            ).copyWith(color: ColorManager.vibrantOrange),
                          ),
                          TextSpan(
                            text: ' / ${context.localization.kilo}',
                            style: TextStyleManager.semiBold13(
                              context: context,
                            ).copyWith(color: ColorManager.softOrange),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.right,
                    ),
                    trailing: CustomActionButton(
                      icon: Icons.add,
                      onPressed: addCartFunction ?? () {},
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                onPressed: addFavoriteFunction,
                icon: SvgPicture.asset(
                  productEntity.isFavorite
                      ? Assets.images.heartFill
                      : Assets.images.heartIcon,
                  width: kSizeMediumWidth.w,
                  height: kSizeMediumHeight.h,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
