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
    this.isFavorite = false,
  });
  final ProductEntity productEntity;
  final bool isFavorite;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
      context.pushNamed(Routes.productDetailsView);
      },
      child: Container(
        decoration: ShapeDecoration(
          color: ColorManager.cardBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kBorderRadiusRounded).r,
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
                      productEntity.name,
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
                                '${productEntity.price} ${context.localization.egp}',
                            style: TextStyleManager.bold13(
                              context: context,
                            ).copyWith(color: ColorManager.vibrantOrange),
                          ),
                          TextSpan(
                            text: ' / ',
                            style: TextStyleManager.semiBold13(
                              context: context,
                            ).copyWith(color: ColorManager.softOrange),
                          ),
                          TextSpan(
                            text: context.localization.kilo,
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
                      onPressed: () {
                        context.read<CartCubit>().addProduct(productEntity);
                      },
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                onPressed: () {
                  AppLogs.infoLog('Favorite Button Pressed');
                },
                icon: SvgPicture.asset(
                  isFavorite ? Assets.images.heartFill : Assets.images.heartIcon,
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
