import 'package:fakahani/core/entities/review_entity.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/helpers/responsive/spacing.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/widgets/custom_cached_network_image.dart';
import 'package:fakahani/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CommentWidget extends StatefulWidget {
  const CommentWidget({
    super.key,
    required this.controller,
    required this.productId,
  });
  final TextEditingController controller;
  final String productId;

  @override
  State<CommentWidget> createState() => _CommentWidgetState();
}

class _CommentWidgetState extends State<CommentWidget> {
  double rating = 5.0;
  bool isSubmitting = false;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomTextFormField(
          hintText: 'اكتب التعليق..',
          controller: widget.controller,
          prefixIcon: CustomCachedNetworkImageWidget(
            imageURL: getUser().image,
            width: 50.w,
            height: 50.h,
            fit: BoxFit.fitHeight,
          ),
        ),
        verticalSpacing(kSpacingDefault),
        // ✅ RatingBar
        RatingBar.builder(
          minRating: 1,
          allowHalfRating: true,
          itemSize: 32,
          itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
          itemBuilder: (context, _) =>
              const Icon(Icons.star, color: Colors.amber),
          onRatingUpdate: (newRating) {
            setState(() {
              rating = newRating;
            });
          },
        ),
        verticalSpacing(kSpacingDefault),
        isSubmitting
            ? const CircularProgressIndicator()
            : ElevatedButton(
                onPressed: isSubmitting ? null : _submitReview,
                child: const Text('أضف التقييم'),
              ),
      ],
    );
  }

  Future<void> _submitReview() async {
    final comment = widget.controller.text.trim();
    if (comment.isEmpty) return;

    final user = getUser();

    setState(() {
      isSubmitting = true;
    });

    final review = ReviewEntity(
      ratting: rating,
      reviewDescription: comment,
      name: user.name,
      image: user.image,
      date: DateTime.now().toString(),
      id: getUser().uId,
    );

    await context.read<ProductsCubit>().addReviewToProduct(
      widget.productId,
      review,
    );

    widget.controller.clear();
    setState(() {
      rating = 5.0;
      isSubmitting = false;
    });
  }
}
