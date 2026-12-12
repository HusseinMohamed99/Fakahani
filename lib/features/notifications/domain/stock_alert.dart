import 'package:fakahani/core/entities/product_entity.dart';

/// Back-in-stock alert (Stage 4): the customer asked to be
/// told when an out-of-stock product returns. Stored per
/// user in Firestore `users/{uid}/stock_alerts/{productCode}`
/// with an on-device copy as the signed-out/offline fallback.
/// Pure model + trigger logic, unit-testable without Firebase.
class StockAlert {
  const StockAlert({
    required this.productCode,
    this.productNameAr = '',
    this.productNameEn = '',
    this.productName = '',
    required this.createdAt,
    this.notifiedAt,
  });

  factory StockAlert.forProduct(ProductEntity product, {DateTime? now}) {
    return StockAlert(
      productCode: product.code,
      productNameAr: product.nameAr ?? '',
      productNameEn: product.nameEn ?? '',
      productName: product.name,
      createdAt: now ?? DateTime.now(),
    );
  }

  factory StockAlert.fromJson(Map<String, dynamic> json) {
    return StockAlert(
      productCode: json['productCode']?.toString().trim() ?? '',
      productNameAr: json['productNameAr']?.toString() ?? '',
      productNameEn: json['productNameEn']?.toString() ?? '',
      productName: json['productName']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      notifiedAt: DateTime.tryParse(json['notifiedAt']?.toString() ?? ''),
    );
  }

  final String productCode;
  final String productNameAr;
  final String productNameEn;
  final String productName;
  final DateTime createdAt;

  /// Set once the back-in-stock notification was created;
  /// notified alerts are removed and never fire twice.
  final DateTime? notifiedAt;

  String nameFor({required bool isArabic}) {
    final primary = isArabic ? productNameAr : productNameEn;
    if (primary.isNotEmpty) return primary;
    final fallback = isArabic ? productNameEn : productNameAr;
    return fallback.isNotEmpty ? fallback : productName;
  }

  /// Deterministic in-app notification id for this alert, so
  /// re-checking the catalogue can never duplicate it.
  String get notificationId =>
      'stock_${productCode}_${createdAt.millisecondsSinceEpoch}';

  StockAlert copyWith({DateTime? notifiedAt}) {
    return StockAlert(
      productCode: productCode,
      productNameAr: productNameAr,
      productNameEn: productNameEn,
      productName: productName,
      createdAt: createdAt,
      notifiedAt: notifiedAt ?? this.notifiedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'productCode': productCode,
    'productNameAr': productNameAr,
    'productNameEn': productNameEn,
    'productName': productName,
    'createdAt': createdAt.toIso8601String(),
    if (notifiedAt != null) 'notifiedAt': notifiedAt!.toIso8601String(),
  };
}

/// A triggered alert paired with the live product that is
/// back in stock (current name/stock, not the stale snapshot).
class StockAlertTrigger {
  const StockAlertTrigger({required this.alert, required this.product});

  final StockAlert alert;
  final ProductEntity product;
}

/// Which alerts fire against the freshly loaded [catalog]:
/// the product exists, is active in the storefront and has
/// known stock above zero. Unknown stock never fires (we do
/// not claim a product is back when we do not know), and an
/// already-notified alert never fires again.
List<StockAlertTrigger> triggeredStockAlerts({
  required List<StockAlert> alerts,
  required List<ProductEntity> catalog,
}) {
  final byCode = <String, ProductEntity>{
    for (final product in catalog) product.code: product,
  };
  final triggers = <StockAlertTrigger>[];
  for (final alert in alerts) {
    if (alert.productCode.isEmpty || alert.notifiedAt != null) continue;
    final product = byCode[alert.productCode];
    if (product == null || !product.isActive) continue;
    final stock = product.stock;
    if (stock == null || stock <= 0) continue;
    triggers.add(StockAlertTrigger(alert: alert, product: product));
  }
  return triggers;
}
