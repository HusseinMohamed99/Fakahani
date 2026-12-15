import 'package:fakahani/core/helpers/extensions/responsive_size_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AboutUsViewBody extends StatelessWidget {
  const AboutUsViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      slivers: [
        //  SliverToBoxAdapter(child: verticalSpacing(20)),
        SliverToBoxAdapter(child: AboutUsContentWidget()),
      ],
    ).allPadding(
      vPadding: kPaddingDefaultVertical,
      hPadding: kPaddingDefaultHorizontal,
    );
  }
}

class AboutUsContentWidget extends StatelessWidget {
  const AboutUsContentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.width,
      padding: EdgeInsets.symmetric(horizontal: kPaddingDefaultHorizontal.w),
      child: Column(
        spacing: kSpacingSmall.h,
        children: const [
          AboutUsTextWidget(
            text:
                'هنالك العديد من الأنواع المتوفرة لنصوص لوريم إيبسوم، ولكن '
                'الغالبية تم تعديلها بشكل ما عبر إدخال بعض النوادر أو الكلمات '
                'العشوائية إلى النص. إن كنت تريد أن تستخدم نص لوريم إيبسوم ما، '
                'عليك أن تتحقق أولاً أن ليس هناك أي كلمات أو عبارات محرجة أو '
                'غير لائقة مخبأة في هذا النص',
          ),
          AboutUsTextWidget(
            text:
                'هنالك العديد من الأنواع المتوفرة لنصوص لوريم إيبسوم، ولكن '
                'الغالبية تم تعديلها بشكل ما عبر إدخال بعض النوادر أو الكلمات '
                'العشوائية إلى النص. إن كنت تريد أن تستخدم نص لوريم إيبسوم ما، '
                'عليك أن تتحقق أولاً أن ليس هناك أي كلمات أو عبارات محرجة أو '
                'غير لائقة مخبأة في هذا النص',
          ),
          AboutUsTextWidget(
            text:
                'هنالك العديد من الأنواع المتوفرة لنصوص لوريم إيبسوم، ولكن '
                'الغالبية تم تعديلها بشكل ما عبر إدخال بعض النوادر أو الكلمات '
                'العشوائية إلى النص. إن كنت تريد أن تستخدم نص لوريم إيبسوم ما، '
                'عليك أن تتحقق أولاً أن ليس هناك أي كلمات أو عبارات محرجة أو '
                'غير لائقة مخبأة في هذا النص',
          ),
          AboutUsTextWidget(
            text:
                'هنالك العديد من الأنواع المتوفرة لنصوص لوريم إيبسوم، ولكن '
                'الغالبية تم تعديلها بشكل ما عبر إدخال بعض النوادر أو الكلمات '
                'العشوائية إلى النص. إن كنت تريد أن تستخدم نص لوريم إيبسوم ما، '
                'عليك أن تتحقق أولاً أن ليس هناك أي كلمات أو عبارات محرجة أو '
                'غير لائقة مخبأة في هذا النص',
          ),
        ],
      ),
    );
  }
}

class AboutUsTextWidget extends StatelessWidget {
  const AboutUsTextWidget({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text, style: TextStyleManager.semiBold13(context: context));
  }
}
