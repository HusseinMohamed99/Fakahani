import 'package:cached_network_image/cached_network_image.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomCachedNetworkImageWidget extends StatelessWidget {
  const CustomCachedNetworkImageWidget({
    super.key,
    required this.imageURL,
    this.width,
    this.height,
    this.fit,
  });

  final String? imageURL;
  final double? width, height;
  final BoxFit? fit;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      width: width,
      height: height,
      fit: fit,
      imageUrl: imageURL?.isNotEmpty == true
          ? imageURL!
          : 'https://firebasestorage.googleapis.com/v0/b/fakahani-73130.firebasestorage.app/o/Dummy%2Fic_launcher_foreground.png?alt=media&token=27151728-8028-4ad8-91e1-459f7d2095b2',
      placeholder: (context, url) => const Center(
        child: SpinKitDoubleBounce(
          color: ColorManager.mediumGreen,
          duration: Duration(milliseconds: 3000),
          size: 50.0,
        ),
      ),
      errorWidget: (context, url, error) => SvgPicture.asset(
        Assets.images.error,
        fit: BoxFit.fitWidth,
        width: width,
        height: height ?? 90.h,
      ),
    );
  }
}
