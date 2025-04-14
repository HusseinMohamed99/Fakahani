import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CommentWidget extends StatelessWidget {
  const CommentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      hintText: 'اكتب التعليق..',
      controller: TextEditingController(),
      prefixIcon: CustomCachedNetworkImageWidget(
        imageURL: getUser().image,
        width: 50.w,
        height: 50.h,
        fit: BoxFit.fitHeight,
      ),
    );
  }
}


