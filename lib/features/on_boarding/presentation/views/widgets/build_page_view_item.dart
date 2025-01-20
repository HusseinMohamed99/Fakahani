import 'package:fakahani/core/theming/style_manager/text_style.dart';
import 'package:fakahani/features/on_boarding/presentation/views/widgets/page_view_item.dart';
import 'package:flutter/material.dart';

class PageViewItemWidget extends StatelessWidget {

  const PageViewItemWidget({
    super.key,
    required this.titleParts,
    required this.subTitle,
    required this.image,
    required this.backgroundImage,
    required this.isVisible,
  });
  final List<TitlePart> titleParts;
  final String subTitle, image, backgroundImage;
  final bool isVisible;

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
      isVisible: isVisible,
    );
  }
}

class TitlePart {

  const TitlePart({
    required this.text,
    this.color,
  });
  final String text;
  final Color? color;

  TextSpan toTextSpan(BuildContext context) {
    return TextSpan(
      text: text,
      style: TextStyleManager.bold23(
        context: context,
        color: color,
      ),
    );
  }
}
