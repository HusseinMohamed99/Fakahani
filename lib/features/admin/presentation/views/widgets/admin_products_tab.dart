import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/entities/product_options.dart';
import 'package:fakahani/core/helpers/extensions/localization_extension.dart';
import 'package:fakahani/core/logic/search_normalization/search_normalization.dart';
import 'package:fakahani/core/widgets/product_labels.dart' show isArabicLocale;
import 'package:fakahani/features/admin/domain/admin_validation.dart';
import 'package:fakahani/features/admin/presentation/logic/admin_cubit.dart';
import 'package:fakahani/features/admin/presentation/views/widgets/admin_form_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Admin products: search, add, edit (price/stock/fields),
/// toggle active/featured, delete with confirmation. Writes
/// go to the existing Firestore `products` collection.
class AdminProductsTab extends StatefulWidget {
  const AdminProductsTab({super.key, required this.products});

  final List<ProductEntity> products;

  @override
  State<AdminProductsTab> createState() => _AdminProductsTabState();
}

class _AdminProductsTabState extends State<AdminProductsTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    final List<ProductEntity> visible = widget.products
        .where(
          (ProductEntity product) => anySearchFieldMatches([
            product.name,
            product.nameAr,
            product.nameEn,
            product.code,
          ], _query),
        )
        .toList();
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            onChanged: (String value) => setState(() => _query = value),
            decoration: InputDecoration(
              labelText: localization.admin_search_products,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        Expanded(
          child: visible.isEmpty
              ? _emptyState(context)
              : ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (BuildContext context, int index) {
                    final ProductEntity product = visible[index];
                    return ListTile(
                      leading: Icon(
                        product.isActive
                            ? Icons.inventory_2
                            : Icons.visibility_off,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      title: Text(
                        product.nameFor(isArabic: isArabicLocale(context)),
                      ),
                      subtitle: Text(() {
                        final stockText = product.stock != null
                            ? ' • ${localization.admin_stock_list}: '
                                  '${product.stock}'
                            : '';
                        final activeText = product.isActive
                            ? ''
                            : ' • ${localization.admin_inactive}';
                        final featuredText = product.isFeaturedItem
                            ? ' • ${localization.admin_featured}'
                            : '';
                        return '${product.code} • '
                            '${adminNumText(product.price)} '
                            '${localization.egp}'
                            '$stockText$activeText$featuredText';
                      }()),
                      trailing: PopupMenuButton<String>(
                        onSelected: (String action) =>
                            _onAction(context, product, action),
                        itemBuilder: (BuildContext context) =>
                            <PopupMenuEntry<String>>[
                              PopupMenuItem<String>(
                                value: 'edit',
                                child: Text(localization.edit),
                              ),
                              PopupMenuItem<String>(
                                value: 'toggleActive',
                                child: Text(
                                  product.isActive
                                      ? localization.admin_inactive
                                      : localization.admin_active,
                                ),
                              ),
                              PopupMenuItem<String>(
                                value: 'toggleFeatured',
                                child: Text(localization.admin_featured),
                              ),
                              PopupMenuItem<String>(
                                value: 'delete',
                                child: Text(localization.delete),
                              ),
                            ],
                      ),
                      onTap: () => _edit(context, product),
                    );
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _seedCategories(context),
                  icon: const Icon(Icons.category_outlined),
                  label: Text(localization.admin_seed_categories),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _edit(context, null),
                  icon: const Icon(Icons.add),
                  label: Text(localization.admin_add_product),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Guided first-run state when the catalogue is truly
  /// empty (not just filtered): seed categories, then add
  /// the first real product. A search with no hits keeps the
  /// plain message.
  Widget _emptyState(BuildContext context) {
    final localization = context.localization;
    if (widget.products.isNotEmpty) {
      return Center(child: Text(localization.admin_empty_products));
    }
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.storefront_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              localization.admin_empty_products,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(localization.admin_empty_guided, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Future<void> _seedCategories(BuildContext context) async {
    final localization = context.localization;
    final added = await context.read<AdminCubit>().seedCategories();
    if (added == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${localization.admin_seed_done_prefix} $added '
          '${localization.admin_seed_done_suffix}',
        ),
      ),
    );
  }

  Future<void> _onAction(
    BuildContext context,
    ProductEntity product,
    String action,
  ) async {
    final AdminCubit cubit = context.read<AdminCubit>();
    switch (action) {
      case 'edit':
        await _edit(context, product);
      case 'toggleActive':
        await cubit.saveProduct(
          product.copyWith(isActive: !product.isActive),
          isNew: false,
        );
      case 'toggleFeatured':
        await cubit.saveProduct(
          product.copyWith(isFeaturedItem: !product.isFeaturedItem),
          isNew: false,
        );
      case 'delete':
        final bool confirmed = await showAdminConfirm(
          context,
          title: context.localization.delete,
          message:
              '${product.nameFor(isArabic: isArabicLocale(context))}\n'
              '${context.localization.admin_delete_confirm}',
        );
        if (confirmed) await cubit.deleteProduct(product);
    }
  }

  Future<void> _edit(BuildContext context, ProductEntity? existing) async {
    final ProductEntity? saved = await showDialog<ProductEntity>(
      context: context,
      builder: (_) => _ProductFormDialog(existing: existing),
    );
    if (saved == null || !context.mounted) return;
    await context.read<AdminCubit>().saveProduct(
      saved,
      isNew: existing == null,
    );
  }
}

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({required this.existing});

  final ProductEntity? existing;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  late final TextEditingController _name;
  late final TextEditingController _nameAr;
  late final TextEditingController _nameEn;
  late final TextEditingController _code;
  late final TextEditingController _price;
  late final TextEditingController _imageUrl;
  late final TextEditingController _stock;
  late final TextEditingController _description;
  late final TextEditingController _pricePerKg;
  late final TextEditingController _pricePerPiece;
  late final TextEditingController _offerPrice;
  late final TextEditingController _offerEnds;
  late final TextEditingController _harvestDate;
  late final TextEditingController _originAr;
  late final TextEditingController _originEn;
  ProductUnit? _unit;
  bool _featured = false;
  bool _active = true;
  bool _organic = false;
  bool _seasonal = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final ProductEntity? p = widget.existing;
    _name = TextEditingController(text: p?.name ?? '');
    _nameAr = TextEditingController(text: p?.nameAr ?? '');
    _nameEn = TextEditingController(text: p?.nameEn ?? '');
    _code = TextEditingController(text: p?.code ?? '');
    _price = TextEditingController(text: adminNumText(p?.price));
    _imageUrl = TextEditingController(text: p?.imageURL ?? '');
    _stock = TextEditingController(text: p?.stock?.toString() ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _pricePerKg = TextEditingController(text: adminNumText(p?.pricePerKg));
    _pricePerPiece = TextEditingController(
      text: adminNumText(p?.pricePerPiece),
    );
    _offerPrice = TextEditingController(text: adminNumText(p?.offerPrice));
    _offerEnds = TextEditingController(
      text: p?.offerEndsAt?.toIso8601String().split('T').first ?? '',
    );
    _harvestDate = TextEditingController(
      text: p?.harvestDate?.toIso8601String().split('T').first ?? '',
    );
    _originAr = TextEditingController(text: p?.originAr ?? '');
    _originEn = TextEditingController(text: p?.originEn ?? '');
    _unit = p?.unit;
    _featured = p?.isFeaturedItem ?? false;
    _active = p?.isActive ?? true;
    _organic = p?.isOrganic ?? false;
    _seasonal = p?.isSeasonalOffer ?? false;
  }

  @override
  void dispose() {
    for (final TextEditingController controller in <TextEditingController>[
      _name,
      _nameAr,
      _nameEn,
      _code,
      _price,
      _imageUrl,
      _stock,
      _description,
      _pricePerKg,
      _pricePerPiece,
      _offerPrice,
      _offerEnds,
      _harvestDate,
      _originAr,
      _originEn,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _optionalText(TextEditingController controller) {
    final String text = controller.text.trim();
    return text.isEmpty ? null : text;
  }

  void _submit() {
    final ProductFormInput input = ProductFormInput(
      name: _name.text,
      code: _code.text,
      price: parseAdminDouble(_price.text),
      stock: _stock.text.trim().isEmpty ? null : parseAdminInt(_stock.text),
      imageUrl: _imageUrl.text,
      offerPrice: _offerPrice.text.trim().isEmpty
          ? null
          : parseAdminDouble(_offerPrice.text),
      harvestDateText: _harvestDate.text,
      offerEndsAtText: _offerEnds.text,
    );
    final List<AdminFormError> errors = validateProductForm(input);
    if (_stock.text.trim().isNotEmpty && input.stock == null) {
      errors.add(AdminFormError.stockInvalid);
    }
    if (errors.isNotEmpty) {
      setState(() => _error = adminErrorText(context, errors.first));
      return;
    }
    final ProductEntity? p = widget.existing;
    final String code = _code.text.trim();
    Navigator.of(context).pop(
      ProductEntity(
        name: _name.text.trim(),
        id: p?.id.isNotEmpty == true ? p!.id : code,
        code: code,
        description: _description.text.trim(),
        price: input.price!,
        isFeaturedItem: _featured,
        imageURL: _optionalText(_imageUrl),
        expiryMonth: p?.expiryMonth ?? 0,
        numberOfCalories: p?.numberOfCalories ?? 0,
        uintAmount: p?.uintAmount ?? 1,
        isOrganic: _organic,
        avgRating: p?.avgRating ?? 0,
        ratingCount: p?.ratingCount ?? 0,
        reviews: p?.reviews ?? const [],
        isFavorite: p?.isFavorite ?? false,
        harvestDate: DateTime.tryParse(_harvestDate.text.trim()),
        originAr: _optionalText(_originAr),
        originEn: _optionalText(_originEn),
        origin: p?.origin,
        ripenessTipAr: p?.ripenessTipAr,
        ripenessTipEn: p?.ripenessTipEn,
        ripenessTip: p?.ripenessTip,
        storageTipAr: p?.storageTipAr,
        storageTipEn: p?.storageTipEn,
        storageTip: p?.storageTip,
        unit: _unit,
        pricePerKg: parseAdminDouble(_pricePerKg.text),
        pricePerPiece: parseAdminDouble(_pricePerPiece.text),
        offerPrice: input.offerPrice,
        offerEndsAt: DateTime.tryParse(_offerEnds.text.trim()),
        isSeasonalOffer: _seasonal,
        nameAr: _optionalText(_nameAr),
        nameEn: _optionalText(_nameEn),
        stock: input.stock,
        isActive: _active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localization = context.localization;
    const TextInputType number = TextInputType.numberWithOptions(decimal: true);
    return AlertDialog(
      title: Text(
        widget.existing == null
            ? localization.admin_add_product
            : localization.admin_edit_product,
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              adminField(_name, localization.admin_name),
              adminField(_nameAr, localization.admin_name_ar),
              adminField(_nameEn, localization.admin_name_en),
              adminField(
                _code,
                localization.admin_code,
                enabled: widget.existing == null,
              ),
              adminField(
                _price,
                localization.admin_price,
                keyboardType: number,
              ),
              adminField(_imageUrl, localization.admin_image_url),
              adminField(
                _stock,
                localization.admin_stock,
                keyboardType: TextInputType.number,
              ),
              adminField(
                _description,
                localization.admin_description,
                maxLines: 3,
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DropdownButtonFormField<ProductUnit?>(
                  initialValue: _unit,
                  decoration: InputDecoration(
                    labelText: localization.admin_unit,
                    border: const OutlineInputBorder(),
                  ),
                  items: <DropdownMenuItem<ProductUnit?>>[
                    DropdownMenuItem<ProductUnit?>(
                      child: Text(localization.admin_unit_none),
                    ),
                    DropdownMenuItem<ProductUnit?>(
                      value: ProductUnit.kg,
                      child: Text(localization.admin_unit_kg),
                    ),
                    DropdownMenuItem<ProductUnit?>(
                      value: ProductUnit.piece,
                      child: Text(localization.admin_unit_piece),
                    ),
                  ],
                  onChanged: (ProductUnit? value) =>
                      setState(() => _unit = value),
                ),
              ),
              adminField(
                _pricePerKg,
                localization.admin_price_per_kg,
                keyboardType: number,
              ),
              adminField(
                _pricePerPiece,
                localization.admin_price_per_piece,
                keyboardType: number,
              ),
              adminField(
                _offerPrice,
                localization.admin_offer_price,
                keyboardType: number,
              ),
              adminField(_offerEnds, localization.admin_offer_ends),
              adminField(_harvestDate, localization.admin_harvest_date),
              adminField(_originAr, localization.admin_origin_ar),
              adminField(_originEn, localization.admin_origin_en),
              SwitchListTile(
                title: Text(localization.admin_active),
                value: _active,
                onChanged: (bool value) => setState(() => _active = value),
              ),
              SwitchListTile(
                title: Text(localization.admin_featured),
                value: _featured,
                onChanged: (bool value) => setState(() => _featured = value),
              ),
              SwitchListTile(
                title: Text(localization.admin_organic),
                value: _organic,
                onChanged: (bool value) => setState(() => _organic = value),
              ),
              SwitchListTile(
                title: Text(localization.admin_seasonal_offer),
                value: _seasonal,
                onChanged: (bool value) => setState(() => _seasonal = value),
              ),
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
