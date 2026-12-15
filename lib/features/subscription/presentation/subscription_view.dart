import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/logic/products_cubit/products_cubit.dart';
import 'package:fakahani/core/logic/products_cubit/products_state.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/widgets/app_button.dart';
import 'package:fakahani/core/widgets/custom_secondary_app_bar.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/core/widgets/scrollable_choice_row.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_state.dart';
import 'package:fakahani/features/subscription/data/reminder_scheduler.dart';
import 'package:fakahani/features/subscription/data/subscription_store.dart';
import 'package:fakahani/features/subscription/domain/weekly_subscription.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// Weekly fruit subscription: pick a weekly basket or the
/// current cart items, a weekday and a delivery slot; pause,
/// resume or cancel anytime. Cash on delivery only. The
/// discount percent is the admin-stored value (honest 0
/// until the owner sets one) and is shown exactly as stored.
class SubscriptionView extends StatefulWidget {
  const SubscriptionView({super.key});

  @override
  State<SubscriptionView> createState() => _SubscriptionViewState();
}

class _SubscriptionViewState extends State<SubscriptionView> {
  late final SubscriptionStore _store;
  WeeklySubscription? _subscription;
  double _discountPercent = 0;
  bool _loading = true;
  int _weekday = 6; // Saturday default
  (int, int) _slot = (9, 12);
  String? _source; // 'cart' or basket id
  bool _reminder = true;

  static const _slots = [(9, 12), (12, 15), (15, 18), (18, 21)];

  @override
  void initState() {
    super.initState();
    _store = SubscriptionStore(getIt<DatabaseServices>());
    _load();
  }

  Future<void> _load() async {
    final results = await Future.wait([
      _store.load(),
      _store.loadDiscountPercent(),
    ]);
    if (!mounted) return;
    final sub = results[0] as WeeklySubscription?;
    setState(() {
      _subscription = sub;
      _discountPercent = results[1] as double;
      if (sub != null) {
        _weekday = sub.weekday;
        _slot = (sub.slotStartHour, sub.slotEndHour);
        _reminder = sub.reminderEnabled;
        _source = sub.basketId ?? 'cart';
      }
      _loading = false;
    });
  }

  String _weekdayName(int weekday, bool isArabic) {
    // 2024-01-01 was a Monday; offset to the wanted weekday.
    final date = DateTime(2024, 1, weekday);
    return DateFormat.EEEE(isArabic ? 'ar' : 'en').format(date);
  }

  Future<void> _save(WeeklySubscription sub, bool isArabic) async {
    final stamped = sub.copyWith(updatedAt: DateTime.now());
    await _store.save(stamped);
    await ReminderScheduler().scheduleForSubscription(
      stamped,
      isArabic: isArabic,
    );
    if (!mounted) return;
    setState(() => _subscription = stamped);
    context.showSuccessSnackBar(
      isArabic ? 'اتحفظ اشتراكك الأسبوعي' : 'Weekly subscription saved',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final colors = context.colors;
    return Scaffold(
      appBar: customSecondaryAppBar(
        context,
        title: isArabic ? 'اشتراك فاكهة أسبوعي' : 'Weekly fruit subscription',
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : BlocBuilder<ProductsCubit, ProductsState>(
              builder: (context, state) {
                final baskets = state is HomeProductsSuccess
                    ? basketsToShow(
                        stored: state.baskets,
                        bestSelling: state.bestSellingProducts,
                        products: state.products,
                      )
                    : const <ResolvedBasket>[];
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    _header(context, isArabic),
                    Gaps.h16,
                    if (_subscription != null && _subscription!.isUsable) ...[
                      _currentCard(context, isArabic, baskets),
                      Gaps.h16,
                    ],
                    Text(
                      isArabic ? 'اختار سلتك' : 'Choose your basket',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Gaps.h8,
                    _sourceRow(context, isArabic, baskets),
                    Gaps.h16,
                    Text(
                      isArabic ? 'يوم التوصيل' : 'Delivery day',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Gaps.h8,
                    ScrollableChoiceRow(
                      spacing: AppSpacing.xs,
                      children: [
                        for (final day in const [1, 2, 3, 4, 5, 6, 7])
                          ChoiceChip(
                            label: Text(_weekdayName(day, isArabic)),
                            selected: _weekday == day,
                            onSelected: (_) => setState(() => _weekday = day),
                          ),
                      ],
                    ),
                    Gaps.h16,
                    Text(
                      isArabic ? 'ميعاد التوصيل' : 'Delivery slot',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Gaps.h8,
                    ScrollableChoiceRow(
                      spacing: AppSpacing.xs,
                      children: [
                        for (final slot in _slots)
                          ChoiceChip(
                            label: Text('${slot.$1}:00 – ${slot.$2}:00'),
                            selected: _slot == slot,
                            onSelected: (_) => setState(() => _slot = slot),
                          ),
                      ],
                    ),
                    Gaps.h16,
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      secondary: const FakahaniIcon(
                        FakahaniIconKind.info,
                        size: 26,
                      ),
                      title: Text(
                        isArabic
                            ? 'فكرني قبل ما فاكهة الأسبوع تخلص'
                            : 'Remind me before the weekly fruit runs out',
                      ),
                      subtitle: Text(
                        isArabic
                            ? 'تنبيه الساعة ٦ مساء اليوم اللي قبل التوصيل'
                            : 'A reminder at 6pm the day before delivery',
                      ),
                      value: _reminder,
                      onChanged: (value) => setState(() => _reminder = value),
                    ),
                    Gaps.h8,
                    Text(
                      _discountPercent > 0
                          ? () {
                              final pct = _discountPercent.toStringAsFixed(0);
                              return isArabic
                                  ? 'خصم الاشتراك: $pct٪ — '
                                        'الدفع كاش عند الاستلام'
                                  : 'Subscription discount: $pct% — '
                                        'cash on delivery';
                            }()
                          : (isArabic
                                ? 'الدفع كاش عند الاستلام'
                                : 'Cash on delivery'),
                      style: TextStyle(color: colors.primary),
                    ),
                    Gaps.h16,
                    AppButton.primary(
                      label: _subscription?.isUsable == true
                          ? (isArabic ? 'حدّث الاشتراك' : 'Update subscription')
                          : (isArabic
                                ? 'فعّل الاشتراك الأسبوعي'
                                : 'Start weekly subscription'),
                      onPressed: () => _activate(context, isArabic, baskets),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _header(BuildContext context, bool isArabic) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [colors.primary, colors.secondary]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const FakahaniIcon(
            FakahaniIconKind.delivery,
            size: 44,
            color: Colors.white,
          ),
          Gaps.w12,
          Expanded(
            child: Text(
              isArabic
                  ? 'فاكهة طازة كل أسبوع لحد بابك، من غير ما تفكر'
                  : 'Fresh fruit every week to your door, '
                        'without thinking about it',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sourceRow(
    BuildContext context,
    bool isArabic,
    List<ResolvedBasket> baskets,
  ) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, _) {
        final cartCount = context.read<CartCubit>().cartEntity.cartItems.length;
        final choices = <String>[
          if (cartCount > 0) 'cart',
          ...baskets.map((b) => b.basket.id),
        ];
        if (choices.isEmpty) {
          return Text(
            isArabic
                ? 'ضيف منتجات لسلتك أو استنى سلة الأسبوع'
                : 'Add items to your cart or wait for the weekly basket',
          );
        }
        _source ??= choices.first;
        final selected = choices.contains(_source) ? _source : choices.first;
        return ScrollableChoiceRow(
          spacing: AppSpacing.xs,
          children: [
            for (final id in choices)
              ChoiceChip(
                label: Text(
                  id == 'cart'
                      ? (isArabic
                            ? 'سلتي الحالية ($cartCount)'
                            : 'My current cart ($cartCount)')
                      : (baskets
                                .firstWhere((b) => b.basket.id == id)
                                .basket
                                .nameFor(isArabic: isArabic) ??
                            (isArabic ? 'سلة الأسبوع' : 'Weekly basket')),
                ),
                selected: selected == id,
                onSelected: (_) => setState(() => _source = id),
              ),
          ],
        );
      },
    );
  }

  Widget _currentCard(
    BuildContext context,
    bool isArabic,
    List<ResolvedBasket> baskets,
  ) {
    final sub = _subscription!;
    final next = sub.nextDeliveryDate(DateTime.now());
    final dateFormat = DateFormat.yMMMMEEEEd(isArabic ? 'ar' : 'en');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FakahaniIcon(
                  sub.isActive
                      ? FakahaniIconKind.check
                      : FakahaniIconKind.warning,
                  size: 26,
                ),
                Gaps.w8,
                Expanded(
                  child: Text(
                    sub.isActive
                        ? (isArabic ? 'اشتراكك شغال' : 'Subscription active')
                        : (isArabic
                              ? 'اشتراكك متوقف مؤقتًا'
                              : 'Subscription paused'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            Gaps.h8,
            for (final item in sub.items)
              Text('• ${item.nameFor(isArabic: isArabic)} × ${item.quantity}'),
            Gaps.h8,
            Text(() {
              final nextText = next == null
                  ? ''
                  : ' • ${isArabic ? 'الجاي' : 'Next'}: '
                        '${dateFormat.format(next)}';
              return '${_weekdayName(sub.weekday, isArabic)} • '
                  '${sub.slotLabel}$nextText';
            }()),
            if (sub.discountPercent > 0)
              Text(
                isArabic
                    ? 'خصم الاشتراك ${sub.discountPercent.toStringAsFixed(0)}٪'
                    : 'Subscription discount '
                          '${sub.discountPercent.toStringAsFixed(0)}%',
              ),
            Gaps.h12,
            Row(
              children: [
                Expanded(
                  child: AppButton.outlined(
                    label: sub.isActive
                        ? (isArabic ? 'إيقاف مؤقت' : 'Pause')
                        : (isArabic ? 'استئناف' : 'Resume'),
                    onPressed: () => _save(
                      sub.copyWith(
                        status: sub.isActive
                            ? SubscriptionStatus.paused
                            : SubscriptionStatus.active,
                      ),
                      isArabic,
                    ),
                  ),
                ),
                Gaps.w12,
                Expanded(
                  child: AppButton.outlined(
                    label: isArabic ? 'إلغاء الاشتراك' : 'Cancel subscription',
                    onPressed: () async {
                      await _save(
                        sub.copyWith(status: SubscriptionStatus.cancelled),
                        isArabic,
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _activate(
    BuildContext context,
    bool isArabic,
    List<ResolvedBasket> baskets,
  ) async {
    final items = <SubscriptionItem>[];
    String? basketId;
    if (_source == 'cart') {
      for (final line in context.read<CartCubit>().cartEntity.cartItems) {
        items.add(
          SubscriptionItem(
            productCode: line.productEntity.code,
            quantity: line.quantity,
            nameAr: line.productEntity.nameAr,
            nameEn: line.productEntity.nameEn,
            name: line.productEntity.name,
          ),
        );
      }
    } else {
      final basket = baskets.where((b) => b.basket.id == _source).firstOrNull;
      if (basket != null) {
        basketId = basket.basket.id;
        for (final line in basket.lines) {
          items.add(
            SubscriptionItem(
              productCode: line.product.code,
              quantity: line.quantity,
              nameAr: line.product.nameAr,
              nameEn: line.product.nameEn,
              name: line.product.name,
            ),
          );
        }
      }
    }
    if (items.isEmpty) {
      context.showErrorSnackBar(
        isArabic
            ? 'اختار سلة أو ضيف منتجات لسلتك الأول'
            : 'Choose a basket or add items to your cart first',
      );
      return;
    }
    await _save(
      WeeklySubscription(
        items: items,
        weekday: _weekday,
        slotStartHour: _slot.$1,
        slotEndHour: _slot.$2,
        discountPercent: _discountPercent,
        reminderEnabled: _reminder,
        basketId: basketId,
        createdAt: _subscription?.createdAt ?? DateTime.now(),
      ),
      isArabic,
    );
  }
}
