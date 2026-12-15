import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:fakahani/core/theming/app_spacing.dart';
import 'package:fakahani/core/theming/app_text_styles.dart';
import 'package:fakahani/core/widgets/fakahani_icons.dart';
import 'package:fakahani/features/checkout/domain/entities/order_preview_entity.dart';
import 'package:fakahani/features/checkout/domain/entities/order_status.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Live tracking card (Stage 5): courier name/phone/status/
/// ETA exactly as admin set them, with call + external maps
/// actions. No maps package is approved, so the map opens
/// in the device's maps app via the existing url_launcher —
/// and an unassigned order honestly says it is waiting.
class CourierTrackingCard extends StatelessWidget {
  const CourierTrackingCard({super.key, required this.order});

  final OrderPreviewEntity order;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final colors = context.colors;
    final courier = order.courier;
    final etaMinutes = courier.minutesUntilEta(DateTime.now());
    final address = order.shippingAddress?.summary.trim() ?? '';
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
              const FakahaniIcon(FakahaniIconKind.delivery, size: 30),
              Gaps.w12,
              Expanded(
                child: Text(
                  isArabic ? 'تتبع المندوب' : 'Courier tracking',
                  style: context.textStyles.titleMedium,
                ),
              ),
              if (etaMinutes != null &&
                  order.orderStatus == OrderStatus.onTheWay)
                Chip(
                  label: Text(
                    etaMinutes <= 0
                        ? (isArabic ? 'وصل تقريبًا' : 'Arriving now')
                        : (isArabic
                              ? 'بعد $etaMinutes دقيقة'
                              : 'In $etaMinutes min'),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          Gaps.h8,
          if (!courier.isAssigned)
            Text(
              order.orderStatus.isTerminal
                  ? courier.status.labelFor(isArabic: isArabic)
                  : (isArabic
                        ? 'طلبك مستني تعيين مندوب — أول ما يتعين هتشوف اسمه '
                              'وميعاد الوصول هنا'
                        : 'Your order is waiting for a courier — name and ETA '
                              'will appear here once assigned'),
              style: context.textStyles.bodyMedium,
            )
          else ...[
            Text(
              courier.status.labelFor(isArabic: isArabic),
              style: context.textStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Gaps.h4,
            Text(
              <String>[
                if ((courier.name ?? '').isNotEmpty) courier.name!,
                if ((courier.phone ?? '').isNotEmpty) courier.phone!,
                if (courier.etaAt != null)
                  '${isArabic ? 'الوصول المتوقع' : 'ETA'} '
                      '${courier.etaAt!.hour.toString().padLeft(2, '0')}:'
                      '${courier.etaAt!.minute.toString().padLeft(2, '0')}',
              ].join(' · '),
              style: context.textStyles.bodyMedium,
            ),
          ],
          Gaps.h12,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                if ((courier.phone ?? '').isNotEmpty)
                  FilledButton.tonalIcon(
                    onPressed: () => _launch(
                      context,
                      Uri(scheme: 'tel', path: courier.phone),
                      isArabic,
                    ),
                    icon: const Icon(Icons.call_outlined),
                    label: Text(isArabic ? 'كلم المندوب' : 'Call courier'),
                  ),
                if ((courier.phone ?? '').isNotEmpty) Gaps.w8,
                if (address.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => _launch(
                      context,
                      Uri.https('www.google.com', '/maps/search/', {
                        'api': '1',
                        'query': address,
                      }),
                      isArabic,
                    ),
                    icon: const Icon(Icons.map_outlined),
                    label: Text(
                      isArabic ? 'العنوان على الخريطة' : 'Address on map',
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launch(BuildContext context, Uri uri, bool isArabic) async {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    ).catchError((_) => false);
    if (!launched && context.mounted) {
      context.showErrorSnackBar(
        isArabic ? 'ما عرفناش نفتح الرابط' : 'Could not open the link',
      );
    }
  }
}
