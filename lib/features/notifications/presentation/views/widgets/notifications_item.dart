import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class NotificationsItem extends StatelessWidget {
  const NotificationsItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 13,
      children: [
        Container(
          width: 59.w,
          height: 59.h,
          decoration: const ShapeDecoration(
            color: Color(0xFFEBF9F1),
            shape: OvalBorder(),
          ),
          child: const CustomCachedNetworkImageWidget(imageURL: ''),
        ),
        const Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'خصم',
                  style: TextStyle(
                    color: Color(0xFF313131),
                    fontSize: 13,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    height: 1.70,
                  ),
                ),
                TextSpan(
                  text: ' ',
                  style: TextStyle(
                    color: Color(0xFF313131),
                    fontSize: 16,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    height: 1.40,
                  ),
                ),
                TextSpan(
                  text: '50%',
                  style: TextStyle(
                    color: Color(0xFFEB5757),
                    fontSize: 16,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    height: 1.40,
                  ),
                ),
                TextSpan(
                  text: ' علي اسعار الفواكه بمناسبه العيد',
                  style: TextStyle(
                    color: Color(0xFF313131),
                    fontSize: 13,
                    fontFamily: 'Cairo',
                    fontWeight: FontWeight.w600,
                    height: 1.70,
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.right,
          ),
        ),

        const Text(
          '9 صباحا',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: Color(0xFF949D9E),
            fontSize: 13,
            fontFamily: 'Cairo',
            fontWeight: FontWeight.w400,
            height: 1.60,
          ),
        ),
      ],
    );
  }
}
