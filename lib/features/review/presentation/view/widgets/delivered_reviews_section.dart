import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:flutter/material.dart';

class DeliveredReviewsSection extends StatelessWidget {
  const DeliveredReviewsSection({super.key, required this.order});

  final OrderPreviewEntity order;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
