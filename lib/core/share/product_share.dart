import 'dart:ui' as ui;

import 'package:fakahani/core/entities/product_entity.dart';
import 'package:fakahani/core/theming/color_manager/color_manager.dart';
import 'package:fakahani/core/widgets/fruit_image_assets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Product deep links + identity share card, implemented with a
/// native MethodChannel so no new package is needed.
/// Links: fakahani://product/<CODE> opens the product in-app;
/// the landing link is the human fallback when the app is absent.
class ProductLinks {
  const ProductLinks._();

  static String deepLink(String code) =>
      'fakahani://product/${Uri.encodeComponent(code.trim())}';

  static String landingLink(String code) =>
      'https://husseinmohamed99.github.io/Fakahani/'
      '?product=${Uri.encodeComponent(code.trim())}';

  /// Parses a route name / incoming URI into a product code, or
  /// null when it is not a product link. Accepts:
  /// fakahani://product/FAK-001, /product/FAK-001,
  /// https://husseinmohamed99.github.io/Fakahani/product/FAK-001
  static String? productCodeFrom(String? name) {
    if (name == null || name.isEmpty) return null;
    final uri = Uri.tryParse(name);
    if (uri == null) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (uri.scheme == 'fakahani' && uri.host == 'product') {
      return segments.isEmpty ? null : Uri.decodeComponent(segments.first);
    }
    final i = segments.indexOf('product');
    if (i >= 0 && i + 1 < segments.length) {
      return Uri.decodeComponent(segments[i + 1]);
    }
    return null;
  }
}

class ProductShare {
  const ProductShare._();

  static const _channel = MethodChannel('fakahani/share');

  static String shareText(ProductEntity product, {required bool isArabic}) {
    final name = product.nameFor(isArabic: isArabic);
    final price = product.price.toStringAsFixed(product.price % 1 == 0 ? 0 : 2);
    final code = product.code.isNotEmpty ? product.code : product.id;
    if (isArabic) {
      return '$name بـ $price جنيه على فاكهاني 🍓\n'
          'افتحه في التطبيق: ${ProductLinks.deepLink(code)}\n'
          'أو من الموقع: ${ProductLinks.landingLink(code)}';
    }
    return '$name for $price EGP on Fakahani 🍓\n'
        'Open in app: ${ProductLinks.deepLink(code)}\n'
        'Or on the web: ${ProductLinks.landingLink(code)}';
  }

  /// Renders the identity card off-screen, captures it as PNG and
  /// hands image + text to the native share sheet. Falls back to
  /// text-only sharing if capture or the channel fails.
  static Future<void> share(
    BuildContext context,
    ProductEntity product, {
    required bool isArabic,
  }) async {
    final text = shareText(product, isArabic: isArabic);
    Uint8List? png;
    try {
      png = await _captureCard(context, product, isArabic: isArabic);
    } catch (_) {
      png = null;
    }
    try {
      await _channel.invokeMethod<void>('share', {
        'text': text,
        'imagePng': png,
        'fileName':
            'fakahani-'
            '${product.code.isNotEmpty ? product.code : product.id}.png',
      });
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  static Future<Uint8List?> _captureCard(
    BuildContext context,
    ProductEntity product, {
    required bool isArabic,
  }) async {
    final boundaryKey = GlobalKey();
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -2000,
        top: 0,
        child: RepaintBoundary(
          key: boundaryKey,
          child: ProductShareCard(product: product, isArabic: isArabic),
        ),
      ),
    );
    overlay.insert(entry);
    try {
      // Let the card (and its fruit asset) paint before capture.
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 350));
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes?.buffer.asUint8List();
    } finally {
      entry.remove();
    }
  }
}

/// 1080x1080-ish identity card: plum/magenta gradient, yellow dot,
/// transparent fruit cutout, name + price + app name.
class ProductShareCard extends StatelessWidget {
  const ProductShareCard({
    super.key,
    required this.product,
    required this.isArabic,
  });

  final ProductEntity product;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final asset =
        FruitImageAssets.forCode(product.code) ??
        FruitImageAssets.forUrl(product.imageURL) ??
        FruitImageAssets.forCategory(product.categoryId);
    final price = product.price.toStringAsFixed(product.price % 1 == 0 ? 0 : 2);
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        width: 540,
        height: 540,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [ColorManager.magenta, ColorManager.deepPlum],
          ),
        ),
        padding: const EdgeInsets.all(36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'فاكهاني',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: ColorManager.accentYellow,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: asset == null
                    ? const Icon(
                        Icons.eco,
                        size: 180,
                        color: ColorManager.accentYellow,
                      )
                    : Image.asset(asset, fit: BoxFit.contain),
              ),
            ),
            Text(
              product.nameFor(isArabic: isArabic),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 40,
                fontWeight: FontWeight.w800,
                fontFamily: 'Cairo',
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: ColorManager.accentYellow,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                isArabic ? '$price جنيه' : '$price EGP',
                style: const TextStyle(
                  color: ColorManager.deepPlum,
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Cairo',
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isArabic
                  ? 'فاكهة طازة لحد بابك — الدفع عند الاستلام'
                  : 'Fresh fruit to your door — cash on delivery',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 20,
                fontFamily: 'Cairo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
