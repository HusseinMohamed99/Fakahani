import 'package:cached_network_image/cached_network_image.dart';
import 'package:fakahani/core/theming/app_colors.dart';
import 'package:flutter/material.dart';

/// User avatar that never shows a broken-image symbol: with a
/// photo URL it shows the photo, and when the photo is missing,
/// empty, or fails to load it falls back to an initials disc in
/// the Fakahani identity (magenta/plum with a yellow ring).
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 52,
    this.ringColor,
  });

  final String name;
  final String? imageUrl;
  final double size;
  final Color? ringColor;

  /// Up to two initials from the display name; falls back to the
  /// ف monogram letter when the name is empty.
  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'ف';
    if (parts.length == 1) return parts.first.characters.first;
    return '${parts.first.characters.first}'
        '${parts.last.characters.first}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final url = imageUrl?.trim() ?? '';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ringColor ?? colors.accent, width: 2.5),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFA21CAF), Color(0xFF4A044E)],
        ),
      ),
      child: ClipOval(
        child: url.isEmpty
            ? _initialsDisc(context)
            : CachedNetworkImage(
                imageUrl: url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                memCacheWidth: (size * 3).round(),
                placeholder: (context, _) => _initialsDisc(context),
                errorWidget: (context, _, __) => _initialsDisc(context),
              ),
      ),
    );
  }

  Widget _initialsDisc(BuildContext context) {
    return Center(
      child: Text(
        initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.36,
          fontWeight: FontWeight.w900,
          height: 1,
        ),
      ),
    );
  }
}
