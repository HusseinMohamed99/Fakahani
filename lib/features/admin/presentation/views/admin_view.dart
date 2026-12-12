import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_banners_tab.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_baskets_tab.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_coupons_tab.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_orders_tab.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_products_tab.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_zones_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Simple admin: products, orders, coupons, weekly baskets,
/// promo banners and delivery zones (Stage 4). The route guard in [AdminCubit.start]
/// re-checks access before any data loads; non-admins only
/// ever see the denied state.
class AdminView extends StatelessWidget {
  const AdminView({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return BlocConsumer<AdminCubit, AdminState>(
      listenWhen: (AdminState previous, AdminState current) =>
          current.actionSucceeded != previous.actionSucceeded ||
          (current.errorMessage != null &&
              current.errorMessage != previous.errorMessage &&
              current.status == AdminStatus.ready),
      listener: (BuildContext context, AdminState state) {
        if (state.actionSucceeded) {
          context.showSuccessSnackBar(localization.admin_saved);
          context.read<AdminCubit>().clearFeedback();
        } else if (state.errorMessage != null) {
          context.showErrorSnackBar(localization.admin_failed);
        }
      },
      builder: (BuildContext context, AdminState state) {
        return Scaffold(
          appBar: AppBar(title: Text(localization.admin_title)),
          body: switch (state.status) {
            AdminStatus.initial || AdminStatus.checkingAccess => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(localization.admin_checking),
                ],
              ),
            ),
            AdminStatus.denied => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.lock,
                      size: 56,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      localization.admin_denied_title,
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      localization.admin_denied_message,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            AdminStatus.loading ||
            AdminStatus.ready => _AdminTabs(state: state),
          },
        );
      },
    );
  }
}

class _AdminTabs extends StatelessWidget {
  const _AdminTabs({required this.state});

  final AdminState state;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return DefaultTabController(
      length: 6,
      child: Column(
        children: <Widget>[
          if (state.busy || state.status == AdminStatus.loading)
            const LinearProgressIndicator(),
          TabBar(
            isScrollable: true,
            tabs: <Tab>[
              Tab(text: localization.admin_products),
              Tab(text: localization.admin_orders),
              Tab(text: localization.admin_coupons),
              Tab(text: localization.admin_baskets),
              Tab(text: isArabic ? 'البانرات' : 'Banners'),
              Tab(text: isArabic ? 'مناطق التوصيل' : 'Zones'),
            ],
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => context.read<AdminCubit>().refresh(),
              child: TabBarView(
                children: <Widget>[
                  AdminProductsTab(products: state.products),
                  AdminOrdersTab(orders: state.orders),
                  AdminCouponsTab(coupons: state.coupons),
                  AdminBasketsTab(baskets: state.baskets),
                  AdminBannersTab(banners: state.banners),
                  AdminZonesTab(
                    zones: state.zones,
                    giftWrappingFee: state.giftWrappingFee,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
