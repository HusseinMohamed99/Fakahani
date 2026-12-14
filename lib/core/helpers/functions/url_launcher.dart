import 'package:fakahani/core/helpers/extensions/snack_bar_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> urlLauncher(BuildContext context, String? url) async {
  if (url == null) return;
  final uri = Uri.parse(url);
  var launched = false;
  try {
    launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }
  if (!launched && context.mounted) {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    context.showSnackBar(
      isArabic
          ? 'ما قدرناش نفتح الرابط، نسخناه لك'
          : 'Could not open the link, we copied it for you',
    );
  }
}
