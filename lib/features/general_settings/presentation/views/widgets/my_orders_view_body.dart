import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MyOrdersViewBody extends StatelessWidget {
  const MyOrdersViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      slivers: [SliverToBoxAdapter(child: MyOrderItem())],
    ).allPadding(
      vPadding: kPaddingDefaultVertical.h,
      hPadding: kPaddingDefaultHorizontal.w,
    );
  }
}

class MyOrderItem extends StatelessWidget {
  const MyOrderItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 342,
      height: 110,
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(color: Color(0x7FF2F3F3)),
      padding: EdgeInsets.only(left: 32.w, right: 5.w, top: 19.h, bottom: 19.h),
      child: Row(
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: const ShapeDecoration(
              color: Color(0xFFEBF9F1),
              shape: OvalBorder(),
            ),
            child: Center(
              child: SvgPicture.asset(
                Assets.images.boxing,
                width: 30.w,
                height: 30.h,
              ),
            ),
          ),
          const SizedBox(width: 15),
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'طلب رقم: 1234567#',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 13,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'تم الطلب :22 مارس ,2024',
                style: TextStyle(
                  color: Color(0xFF949D9E),
                  fontSize: 11,
                  fontFamily: 'Cairo',
                  fontWeight: FontWeight.w400,
                  height: 1.40,
                ),
              ),
              SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,

                children: [
                  Text.rich(
                    textAlign: TextAlign.center,
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'عدد الطلبات',
                          style: TextStyle(
                            color: Color(0xFF949D9E),
                            fontSize: 13,
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w400,
                            height: 1.60,
                          ),
                        ),
                        TextSpan(
                          text: ' : ',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 10,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w400,
                            letterSpacing: 0.30,
                          ),
                        ),
                        TextSpan(
                          text: '10',
                          style: TextStyle(
                            color: Color(0xFF0C0D0D),
                            fontSize: 13,
                            fontFamily: 'Cairo',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 15),
                  Text(
                    '250 جنية',
                    style: TextStyle(
                      color: Color(0xFF0C0D0D),
                      fontSize: 13,
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Align(
            alignment: Alignment.topLeft,
            child: SvgPicture.asset(Assets.images.arrowDown, width: 20.w, height: 20.h,),
          ),
        ],
      ),
    );
  }
}
