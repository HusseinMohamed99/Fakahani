import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CommentWidget extends StatelessWidget {
  const CommentWidget({
    super.key,
    required this.controller,
    required this.productId, required this.reviewEntity,
  });
  final TextEditingController controller;
  final String productId;
  final ReviewEntity reviewEntity;
  @override
  Widget build(BuildContext context) {
    return CustomTextFormField(
      
      hintText: 'اكتب التعليق..',
      controller: controller,
      onChanged: (p0) {
        context.read<ProductsCubit>().addReviewToProduct(productId,reviewEntity);
      },
      onFieldSubmitted: (value) {
        if (value.isNotEmpty) {
          // هنا يمكن إرسال التعليق إلى الخادم أو قاعدة البيانات
           context.read<ProductsCubit>().addReviewToProduct(productId,reviewEntity); // هنا استبدلها بأي منطق آخر حسب احتياجاتك
          // بعد إرسال التعليق، يمكنك مسح الحقل:
          controller.clear();
        } else {
          // إذا كان التعليق فارغًا، يمكن إظهار تحذير
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('من فضلك اكتب تعليقًا')));
        }
      },
      prefixIcon: CustomCachedNetworkImageWidget(
        imageURL: getUser().image,
        width: 50.w,
        height: 50.h,
        fit: BoxFit.fitHeight,
      ),
    );
  }
}
    