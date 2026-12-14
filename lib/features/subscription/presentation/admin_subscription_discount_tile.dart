import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/subscription/data/subscription_store.dart';
import 'package:flutter/material.dart';

/// Admin control for the weekly-subscription discount
/// percent, stored at `settings/subscription.discountPercent`.
/// Default is honestly 0 until the owner sets a value here.
class AdminSubscriptionDiscountTile extends StatefulWidget {
  const AdminSubscriptionDiscountTile({super.key});

  @override
  State<AdminSubscriptionDiscountTile> createState() =>
      _AdminSubscriptionDiscountTileState();
}

class _AdminSubscriptionDiscountTileState
    extends State<AdminSubscriptionDiscountTile> {
  late final SubscriptionStore _store;
  final _controller = TextEditingController();
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _store = SubscriptionStore(getIt<DatabaseServices>());
    _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final percent = await _store.loadDiscountPercent();
    if (!mounted) return;
    setState(() {
      _controller.text = percent.toStringAsFixed(0);
      _loading = false;
    });
  }

  Future<void> _save(bool isArabic) async {
    final percent = double.tryParse(_controller.text.trim());
    if (percent == null || percent < 0 || percent > 100) {
      context.showErrorSnackBar(
        isArabic
            ? 'دخل نسبة خصم من ٠ ل ١٠٠'
            : 'Enter a discount percent from 0 to 100',
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await _store.saveDiscountPercent(percent);
      if (!mounted) return;
      context.showSuccessSnackBar(
        isArabic ? 'اتحفظ خصم الاشتراك' : 'Subscription discount saved',
      );
    } catch (_) {
      if (!mounted) return;
      context.showErrorSnackBar(
        isArabic
            ? 'ما اتحفظش — اتأكد إن قواعد قاعدة البيانات منشورة'
            : 'Not saved — check Firestore rules are published',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const FakahaniIcon(FakahaniIconKind.coupon, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic
                        ? 'خصم الاشتراك الأسبوعي ٪'
                        : 'Weekly subscription discount %',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    isArabic
                        ? 'صفر يعني مفيش خصم لحد ما تحدده'
                        : 'Zero means no discount until you set one',
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 88,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: TextField(
                  controller: _controller,
                  enabled: !_loading && !_saving,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  decoration: const InputDecoration(suffixText: '%'),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _loading || _saving ? null : () => _save(isArabic),
              child: Text(isArabic ? 'حفظ' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
