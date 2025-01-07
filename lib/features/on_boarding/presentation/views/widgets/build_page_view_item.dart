import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/on_boarding/presentation/views/widgets/page_view_item.dart';
import 'package:flutter/material.dart';

class PageViewItemWidget extends StatelessWidget {
  final List<TitlePart> titleParts;
  final String subTitle;
  final String image;
  final String backgroundImage;

  const PageViewItemWidget({
    super.key,
    required this.titleParts,
    required this.subTitle,
    required this.image,
    required this.backgroundImage,
  });

  @override
  Widget build(BuildContext context) {
    return PageViewItem(
      title: RichText(
        textAlign: TextAlign.center,
        text: TextSpan(
          children: titleParts.map((part) => part.toTextSpan(context)).toList(),
        ),
      ),
      subTitle: subTitle,
      image: image,
      backgroundImage: backgroundImage,
    );
  }
}

class TitlePart {
  final String text;
  final Color? color;

  const TitlePart({
    required this.text,
    this.color,
  });

  TextSpan toTextSpan(BuildContext context) {
    return TextSpan(
      text: text,
      style: StyleManager.onBoardingTitleStyle(
        context: context,
        color: color,
      ),
    );
  }
}
