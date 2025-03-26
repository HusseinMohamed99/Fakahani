import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/widget_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/helpers/value_manager/dimensions.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/features/checkout/domain/entities/order_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/shipping_address_entity.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/add_order_cubit_bloc_builder.dart';
import 'package:fakahani/features/checkout/presentation/views/widgets/check_out_view_body.dart';
import 'package:fakahani/features/home/domain/entities/cart_entity.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CheckOutView extends StatefulWidget {
  const CheckOutView({super.key, required this.cartEntity});
  final CartEntity cartEntity;

  @override
  State<CheckOutView> createState() => _CheckOutViewState();
}

class _CheckOutViewState extends State<CheckOutView> {
  late OrderEntity orderEntity;

  @override
  void initState() {
    super.initState();
    orderEntity = OrderEntity(
      userID: getUser().uId,
      widget.cartEntity,
      shippingAddressEntity: ShippingAddressEntity(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: context.localization.shipping,
      ),
      body: Provider.value(
        value: orderEntity,
        child: const SafeArea(
          child: AddOrderCubitBlocBuilder(child: CheckOutViewBody()),
        ).allPadding(
          vPadding: kPaddingDefaultVertical,
          hPadding: kPaddingDefaultHorizontal,
        ),
      ),
    );
  }
}
