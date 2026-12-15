import 'dart:async';

import 'package:fakahani/core/di/dependency_injection.dart';
import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/helpers/functions/get_user.dart';
import 'package:fakahani/core/networking/firebase/database_service.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/home/presentation/logic/cart_cubit/cart_cubit.dart';
import 'package:fakahani/features/shared_cart/data/shared_cart_store.dart';
import 'package:fakahani/features/shared_cart/domain/shared_cart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Family shared cart card on the cart screen (Stage 5):
/// create a share code, join by code/link text, sync the
/// personal cart into the shared one, pull shared items
/// back, leave/delete. Signed-out users see an honest
/// sign-in note instead of a broken action.
class SharedCartSection extends StatefulWidget {
  const SharedCartSection({super.key});

  @override
  State<SharedCartSection> createState() => _SharedCartSectionState();
}

class _SharedCartSectionState extends State<SharedCartSection> {
  SharedCartStore? _store;
  SharedCart? _cart;
  StreamSubscription<SharedCart?>? _subscription;
  bool _busy = false;
  final TextEditingController _codeController = TextEditingController();

  bool get _isArabic => Localizations.localeOf(context).languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    if (getIt.isRegistered<DatabaseServices>()) {
      _store = SharedCartStore(getIt<DatabaseServices>());
      final last = _store!.lastCode;
      final user = tryGetUser();
      if (last != null && user != null) {
        unawaited(_restore(last));
      }
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _restore(String code) async {
    try {
      final cart = await _store!.load(code);
      final user = tryGetUser();
      if (!mounted || cart == null || user == null) return;
      if (!cart.isMember(user.uId)) return;
      _attach(cart);
    } catch (_) {
      // Stale code / rules not published yet: stay quiet,
      // the create/join actions explain on demand.
    }
  }

  void _attach(SharedCart cart) {
    setState(() => _cart = cart);
    _subscription?.cancel();
    _subscription = _store!.watch(cart.code).listen((updated) {
      if (!mounted) return;
      setState(() => _cart = updated);
    }, onError: (_) {});
  }

  void _error(String ar, String en) {
    if (mounted) context.showErrorSnackBar(_isArabic ? ar : en);
  }

  void _success(String ar, String en) {
    if (mounted) context.showSuccessSnackBar(_isArabic ? ar : en);
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      _error(
        'ما تمتش — اتأكد من النت وإن قواعد قاعدة البيانات منشورة',
        'It did not go through — check connection and published Firestore '
            'rules',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _create() async {
    final user = tryGetUser();
    if (user == null || _store == null) return;
    await _run(() async {
      final cart = await _store!.create(
        ownerId: user.uId,
        ownerName: user.name,
        initialItems: context.read<CartCubit>().cartEntity.cartItems,
      );
      if (!mounted) return;
      _attach(cart);
      _success(
        'اتعملت سلة العيلة، شارك الكود',
        'Family cart created — share the code',
      );
    });
  }

  Future<void> _join() async {
    final user = tryGetUser();
    if (user == null || _store == null) return;
    final code = parseSharedCartCode(_codeController.text);
    if (code == null) {
      _error('الكود مش مظبوط، راجعه', 'That code does not look right');
      return;
    }
    await _run(() async {
      final cart = await _store!.join(code: code, userId: user.uId);
      if (!mounted) return;
      if (cart == null) {
        _error('السلة دي مش موجودة', 'That shared cart was not found');
        return;
      }
      _attach(cart);
      _success('دخلت سلة العيلة', 'You joined the family cart');
    });
  }

  Future<void> _pushMine() async {
    final cart = _cart;
    if (cart == null || _store == null) return;
    await _run(() async {
      final mine = context.read<CartCubit>().cartEntity.cartItems;
      final merged = mergeSharedCartItems(current: cart.items, incoming: mine);
      final updated = await _store!.saveItems(cart, merged);
      if (!mounted) return;
      setState(() => _cart = updated);
      _success(
        'اتضافت حاجتك لسلة العيلة',
        'Your items were added to the family cart',
      );
    });
  }

  Future<void> _pullShared() async {
    final cart = _cart;
    if (cart == null) return;
    final added = await context.read<CartCubit>().mergeItems(cart.items);
    if (!mounted) return;
    if (added <= 0) {
      _error('مفيش حاجة جديدة تتضاف', 'Nothing new to add');
    } else {
      _success('اتضافت حاجة العيلة لسلتك', 'Family items added to your cart');
    }
  }

  Future<void> _leaveOrDelete() async {
    final cart = _cart;
    final user = tryGetUser();
    if (cart == null || user == null || _store == null) return;
    await _run(() async {
      if (cart.isOwner(user.uId)) {
        await _store!.delete(cart);
      } else {
        await _store!.leave(cart: cart, userId: user.uId);
      }
      if (!mounted) return;
      await _subscription?.cancel();
      setState(() => _cart = null);
      _success('خلصنا', 'Done');
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final user = tryGetUser();
    final cart = _cart;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FakahaniIcon(FakahaniIconKind.profile, size: 28),
              Gaps.w12,
              Expanded(
                child: Text(
                  _isArabic ? 'سلة العيلة المشتركة' : 'Shared family cart',
                  style: context.textStyles.titleMedium,
                ),
              ),
              if (_busy)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          Gaps.h8,
          if (user == null)
            Text(
              _isArabic
                  ? 'سجل دخولك عشان تعمل سلة مشتركة مع العيلة'
                  : 'Sign in to build a shared cart with your family',
              style: context.textStyles.bodyMedium,
            )
          else if (cart == null) ...[
            Text(
              _isArabic
                  ? 'اعمل سلة وشارك الكود، أو ادخل كود جالك من العيلة'
                  : 'Create a cart and share its code, or enter a code you '
                        'received',
              style: context.textStyles.bodyMedium,
            ),
            Gaps.h12,
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _busy ? null : _create,
                    child: Text(
                      _isArabic ? 'اعمل سلة عيلة' : 'Create family cart',
                    ),
                  ),
                ),
              ],
            ),
            Gaps.h12,
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: InputDecoration(
                      hintText: _isArabic ? 'الكود أو اللينك' : 'Code or link',
                      border: const OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                Gaps.w12,
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(88, 48),
                  ),
                  onPressed: _busy ? null : _join,
                  child: Text(_isArabic ? 'ادخل' : 'Join'),
                ),
              ],
            ),
          ] else ...[
            Text(
              _isArabic
                  ? 'الكود: ${cart.code} · ${cart.memberIds.length} أعضاء · '
                        '${cart.totalQuantity} منتج'
                  : 'Code: ${cart.code} · ${cart.memberIds.length} members · '
                        '${cart.totalQuantity} items',
              style: context.textStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Gaps.h4,
            Text(
              cart.items.isEmpty
                  ? (_isArabic
                        ? 'السلة المشتركة فاضية لسه'
                        : 'The shared cart is still empty')
                  : cart.items
                        .map((item) {
                          final name = item.productEntity.nameFor(
                            isArabic: _isArabic,
                          );
                          return '$name x${item.quantity}';
                        })
                        .join(' · '),
              style: context.textStyles.bodyMedium,
            ),
            Gaps.h12,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilledButton.tonal(
                    onPressed: _busy
                        ? null
                        : () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: cart.shareText(isArabic: _isArabic),
                              ),
                            );
                            _success('اتنسخ نص المشاركة', 'Share text copied');
                          },
                    child: Text(
                      _isArabic ? 'انسخ المشاركة' : 'Copy share text',
                    ),
                  ),
                  Gaps.w8,
                  FilledButton.tonal(
                    onPressed: _busy ? null : _pushMine,
                    child: Text(_isArabic ? 'ضيف سلتي' : 'Add my cart'),
                  ),
                  Gaps.w8,
                  FilledButton.tonal(
                    onPressed: _busy ? null : _pullShared,
                    child: Text(
                      _isArabic ? 'هات حاجة العيلة' : 'Pull family items',
                    ),
                  ),
                  Gaps.w8,
                  OutlinedButton(
                    onPressed: _busy ? null : _leaveOrDelete,
                    child: Text(
                      cart.isOwner(user.uId)
                          ? (_isArabic ? 'امسح السلة' : 'Delete cart')
                          : (_isArabic ? 'اخرج' : 'Leave'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
