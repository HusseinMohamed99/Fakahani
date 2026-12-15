import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/features/admin/domain/admin_validation.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:fakahani/features/home/domain/entities/weekly_basket.dart';
import 'package:fakahani/features/subscription/presentation/admin_subscription_discount_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Admin weekly baskets in the Firestore `baskets`
/// collection, matching the PR3 WeeklyBasket model.
class AdminBasketsTab extends StatelessWidget {
  const AdminBasketsTab({super.key, required this.baskets});

  final List<WeeklyBasket> baskets;

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final bool isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      children: <Widget>[
        const AdminSubscriptionDiscountTile(),
        Expanded(
          child: baskets.isEmpty
              ? Center(child: Text(localization.admin_empty_baskets))
              : ListView.builder(
                  itemCount: baskets.length,
                  itemBuilder: (BuildContext context, int index) {
                    final WeeklyBasket basket = baskets[index];
                    return ListTile(
                      leading: Icon(
                        Icons.shopping_basket,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(
                        basket.nameFor(isArabic: isArabic) ?? basket.id,
                      ),
                      subtitle: Text(
                        '${basket.id} • ${basket.items.length} '
                        '${localization.admin_baskets}'
                        '${basket.price != null ? ' • '
                                  '${adminNumText(basket.price)} '
                                  '${localization.egp}' : ''}',
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (String action) =>
                            _onAction(context, basket, action),
                        itemBuilder: (BuildContext context) =>
                            <PopupMenuEntry<String>>[
                              PopupMenuItem<String>(
                                value: 'edit',
                                child: Text(localization.edit),
                              ),
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Text(localization.delete),
                              ),
                            ],
                      ),
                      onTap: () => _edit(context, basket),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: () => _edit(context, null),
            icon: const Icon(Icons.add),
            label: Text(localization.admin_add_basket),
          ),
        ),
      ],
    );
  }

  Future<void> _onAction(
    BuildContext context,
    WeeklyBasket basket,
    String action,
  ) async {
    if (action == 'edit') {
      await _edit(context, basket);
    } else if (action == 'delete') {
      final bool confirmed = await showAdminConfirm(
        context,
        title: context.localization.delete,
        message: '${basket.id}\n${context.localization.admin_delete_confirm}',
      );
      if (confirmed && context.mounted) {
        await context.read<AdminCubit>().deleteBasket(basket.id);
      }
    }
  }

  Future<void> _edit(BuildContext context, WeeklyBasket? existing) async {
    final WeeklyBasket? saved = await showDialog<WeeklyBasket>(
      context: context,
      builder: (_) => _BasketFormDialog(existing: existing),
    );
    if (saved == null || !context.mounted) return;
    await context.read<AdminCubit>().saveBasket(saved);
  }
}

class _BasketFormDialog extends StatefulWidget {
  const _BasketFormDialog({required this.existing});

  final WeeklyBasket? existing;

  @override
  State<_BasketFormDialog> createState() => _BasketFormDialogState();
}

class _BasketFormDialogState extends State<_BasketFormDialog> {
  late final TextEditingController _id;
  late final TextEditingController _nameAr;
  late final TextEditingController _nameEn;
  late final TextEditingController _price;
  late final TextEditingController _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    final WeeklyBasket? b = widget.existing;
    _id = TextEditingController(text: b?.id ?? '');
    _nameAr = TextEditingController(text: b?.nameAr ?? '');
    _nameEn = TextEditingController(text: b?.nameEn ?? '');
    _price = TextEditingController(text: adminNumText(b?.price));
    _items = TextEditingController(
      text: (b?.items ?? const <BasketItemSpec>[])
          .map(
            (BasketItemSpec item) => '${item.productCode} x ${item.quantity}',
          )
          .join('\n'),
    );
  }

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _id,
      _nameAr,
      _nameEn,
      _price,
      _items,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final BasketFormInput input = BasketFormInput(
      id: _id.text,
      nameAr: _nameAr.text,
      nameEn: _nameEn.text,
      itemsText: _items.text,
      price: _price.text.trim().isEmpty ? null : parseAdminDouble(_price.text),
    );
    final List<AdminFormError> errors = validateBasketForm(input);
    if (errors.isNotEmpty) {
      setState(() => _error = adminErrorText(context, errors.first));
      return;
    }
    String? optional(String text) => text.trim().isEmpty ? null : text.trim();
    Navigator.of(context).pop(
      WeeklyBasket(
        id: _id.text.trim(),
        nameAr: optional(_nameAr.text),
        nameEn: optional(_nameEn.text),
        name: widget.existing?.name,
        price: input.price,
        items: parseBasketItems(_items.text) ?? const <BasketItemSpec>[],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? localization.admin_add_basket
            : localization.admin_edit_basket,
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              adminField(
                _id,
                localization.admin_basket_id,
                enabled: widget.existing == null,
              ),
              adminField(_nameAr, localization.admin_name_ar),
              adminField(_nameEn, localization.admin_name_en),
              adminField(
                _price,
                localization.admin_basket_price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
              ),
              adminField(_items, localization.admin_basket_items, maxLines: 6),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(localization.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(localization.save_changes),
        ),
      ],
    );
  }
}
