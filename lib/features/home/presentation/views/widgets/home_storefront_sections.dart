import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:flutter/material.dart';

class HomeProductRow extends StatelessWidget {
  const HomeProductRow({
    super.key,
    required this.products,
    this.offersCountdown = false,
  });

  final List<ProductEntity> products;
  final bool offersCountdown;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class WeeklyBasketCard extends StatelessWidget {
  const WeeklyBasketCard({super.key, required this.basket});

  final ResolvedBasket basket;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
