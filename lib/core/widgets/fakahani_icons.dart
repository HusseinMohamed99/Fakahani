import 'dart:math' as math;

import 'package:fakahani/core/theming/app_colors.dart';
import 'package:flutter/material.dart';

/// Fakahani's own creative-and-catchy icon set (redesign phase).
///
/// One consistent identity-led style drawn with [CustomPainter]:
/// rounded plum/magenta strokes, a yellow accent dot/leaf in every
/// glyph (echoing the ف monogram), no emoji, no cartoon characters,
/// no generic stock look. Colors default to theme tokens; callers
/// may override [color]/[accentColor] for dark or on-primary use.
enum FakahaniIconKind {
  home,
  categories,
  cart,
  wishlist,
  orders,
  profile,
  search,
  delivery,
  coupon,
  loyalty,
  admin,
  settings,
  mail,
  lock,
  user,
  location,
  check,
  info,
  warning,
  error,
  leaf,
}

class FakahaniIcon extends StatelessWidget {
  const FakahaniIcon(
    this.kind, {
    super.key,
    this.size = 24,
    this.color,
    this.accentColor,
    this.semanticLabel,
  });

  final FakahaniIconKind kind;
  final double size;
  final Color? color;
  final Color? accentColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: semanticLabel,
      child: CustomPaint(
        size: Size.square(size),
        painter: _FakahaniIconPainter(
          kind: kind,
          color: color ?? colors.primary,
          accent: accentColor ?? colors.accent,
        ),
      ),
    );
  }
}

/// The ف monogram badge used on auth/account heroes: plum rounded
/// square, white ف, yellow dot.
class FakahaniMonogram extends StatelessWidget {
  const FakahaniMonogram({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [colors.primary, const Color(0xFF4A044E)],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            'ف',
            style: TextStyle(
              fontSize: size * 0.52,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1,
            ),
          ),
          Positioned(
            top: size * 0.16,
            child: Container(
              width: size * 0.13,
              height: size * 0.13,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FakahaniIconPainter extends CustomPainter {
  const _FakahaniIconPainter({
    required this.kind,
    required this.color,
    required this.accent,
  });

  final FakahaniIconKind kind;
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    final accentFill = Paint()..color = accent;

    void dot(double x, double y, [double r = 1.7]) =>
        canvas.drawCircle(Offset(x, y), r, accentFill);
    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), stroke);
    void rrect(double x, double y, double w, double h, double r) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        stroke,
      );
    }

    switch (kind) {
      case FakahaniIconKind.home:
        final p = Path()
          ..moveTo(4, 11)
          ..lineTo(12, 4)
          ..lineTo(20, 11)
          ..moveTo(6, 9.5)
          ..lineTo(6, 20)
          ..lineTo(18, 20)
          ..lineTo(18, 9.5);
        canvas.drawPath(p, stroke);
        dot(12, 15.5, 2);
      case FakahaniIconKind.categories:
        rrect(4, 4, 7, 7, 2.4);
        rrect(13, 4, 7, 7, 2.4);
        rrect(4, 13, 7, 7, 2.4);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(13, 13, 7, 7),
            const Radius.circular(2.4),
          ),
          accentFill,
        );
      case FakahaniIconKind.cart:
        final p = Path()
          ..moveTo(3, 5)
          ..lineTo(5.5, 5)
          ..lineTo(8, 16)
          ..lineTo(19, 16)
          ..lineTo(20.5, 8)
          ..lineTo(6.5, 8);
        canvas.drawPath(p, stroke);
        canvas.drawCircle(const Offset(9, 20), 1.8, fill);
        dot(17.5, 20, 1.8);
      case FakahaniIconKind.wishlist:
        final p = Path()
          ..moveTo(12, 20)
          ..cubicTo(5, 15.5, 3.5, 11.5, 5.2, 8.2)
          ..cubicTo(6.6, 5.6, 10.4, 5.4, 12, 8)
          ..cubicTo(13.6, 5.4, 17.4, 5.6, 18.8, 8.2)
          ..cubicTo(20.5, 11.5, 19, 15.5, 12, 20);
        canvas.drawPath(p, stroke);
        dot(12, 12.5, 1.6);
      case FakahaniIconKind.orders:
        final p = Path()
          ..moveTo(12, 3.5)
          ..lineTo(20, 7.5)
          ..lineTo(20, 16.5)
          ..lineTo(12, 20.5)
          ..lineTo(4, 16.5)
          ..lineTo(4, 7.5)
          ..close()
          ..moveTo(4, 7.5)
          ..lineTo(12, 11.5)
          ..lineTo(20, 7.5)
          ..moveTo(12, 11.5)
          ..lineTo(12, 20.5);
        canvas.drawPath(p, stroke);
        dot(16.5, 5.2, 1.6);
      case FakahaniIconKind.profile:
      case FakahaniIconKind.user:
        canvas.drawCircle(const Offset(12, 8.5), 4, stroke);
        final p = Path()
          ..moveTo(4.5, 20.5)
          ..cubicTo(6, 16, 9, 14.5, 12, 14.5)
          ..cubicTo(15, 14.5, 18, 16, 19.5, 20.5);
        canvas.drawPath(p, stroke);
        dot(18.6, 5.4, 1.7);
      case FakahaniIconKind.search:
        canvas.drawCircle(const Offset(10.5, 10.5), 6.5, stroke);
        line(15.5, 15.5, 20.5, 20.5);
        dot(10.5, 10.5, 1.8);
      case FakahaniIconKind.delivery:
        // Inset glyph: nothing touches the canvas edge, and
        // the wheels sit on the body line (not detached below
        // it, which read as clipped in the delivery strip).
        rrect(2.8, 6.2, 10.4, 8.6, 1.6);
        final p = Path()
          ..moveTo(13.2, 9.4)
          ..lineTo(16.6, 9.4)
          ..lineTo(20.2, 12.8)
          ..lineTo(20.2, 14.8)
          ..lineTo(13.2, 14.8);
        canvas.drawPath(p, stroke);
        line(2.8, 16.6, 20.2, 16.6);
        canvas.drawCircle(const Offset(6.6, 16.9), 2, fill);
        dot(16.8, 16.9, 2);
      case FakahaniIconKind.coupon:
        final p = Path()
          ..moveTo(4, 8)
          ..lineTo(20, 8)
          ..lineTo(20, 11)
          ..arcToPoint(
            const Offset(20, 14),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(20, 17)
          ..lineTo(4, 17)
          ..lineTo(4, 14)
          ..arcToPoint(
            const Offset(4, 11),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..close();
        canvas.drawPath(p, stroke);
        line(9, 10.5, 9, 11.5);
        line(9, 13.5, 9, 14.5);
        dot(15, 12.5, 1.8);
      case FakahaniIconKind.loyalty:
        final p = Path();
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? 8.2 : 3.6;
          final a = -math.pi / 2 + i * math.pi / 5;
          final x = 12 + r * math.cos(a);
          final y = 12 + r * math.sin(a);
          if (i == 0) {
            p.moveTo(x, y);
          } else {
            p.lineTo(x, y);
          }
        }
        p.close();
        canvas.drawPath(p, stroke);
        dot(12, 12, 1.7);
      case FakahaniIconKind.admin:
        final p = Path()
          ..moveTo(12, 3.5)
          ..lineTo(19, 6)
          ..lineTo(19, 12)
          ..cubicTo(19, 16.5, 16, 19.2, 12, 20.5)
          ..cubicTo(8, 19.2, 5, 16.5, 5, 12)
          ..lineTo(5, 6)
          ..close();
        canvas.drawPath(p, stroke);
        dot(12, 11.5, 2);
      case FakahaniIconKind.settings:
        line(5, 7, 19, 7);
        line(5, 12, 19, 12);
        line(5, 17, 19, 17);
        canvas.drawCircle(const Offset(9, 7), 2.2, fill);
        dot(15, 12, 2.2);
        canvas.drawCircle(const Offset(8, 17), 2.2, fill);
      case FakahaniIconKind.mail:
        rrect(3.5, 6, 17, 12.5, 2.4);
        final p = Path()
          ..moveTo(4.5, 7.5)
          ..lineTo(12, 13)
          ..lineTo(19.5, 7.5);
        canvas.drawPath(p, stroke);
        dot(19, 5, 1.6);
      case FakahaniIconKind.lock:
        rrect(5.5, 10.5, 13, 9.5, 2.4);
        final p = Path()
          ..moveTo(8.5, 10.5)
          ..lineTo(8.5, 8)
          ..arcToPoint(
            const Offset(15.5, 8),
            radius: const Radius.circular(3.5),
          )
          ..lineTo(15.5, 10.5);
        canvas.drawPath(p, stroke);
        dot(12, 15.2, 1.8);
      case FakahaniIconKind.location:
        final p = Path()
          ..moveTo(12, 21)
          ..cubicTo(7, 16.5, 5, 13.2, 5, 10)
          ..arcToPoint(
            const Offset(19, 10),
            radius: const Radius.circular(7),
            clockwise: true,
          )
          ..cubicTo(19, 13.2, 17, 16.5, 12, 21);
        canvas.drawPath(p, stroke);
        dot(12, 10, 2.1);
      case FakahaniIconKind.check:
        canvas.drawCircle(const Offset(12, 12), 8.5, stroke);
        final p = Path()
          ..moveTo(8, 12.5)
          ..lineTo(11, 15.5)
          ..lineTo(16.5, 9);
        canvas.drawPath(p, stroke);
        dot(18.8, 5.2, 1.5);
      case FakahaniIconKind.info:
        canvas.drawCircle(const Offset(12, 12), 8.5, stroke);
        line(12, 11, 12, 16);
        dot(12, 7.8, 1.7);
      case FakahaniIconKind.warning:
        final p = Path()
          ..moveTo(12, 4)
          ..lineTo(21, 19.5)
          ..lineTo(3, 19.5)
          ..close();
        canvas.drawPath(p, stroke);
        line(12, 10, 12, 14.5);
        dot(12, 17.2, 1.5);
      case FakahaniIconKind.error:
        canvas.drawCircle(const Offset(12, 12), 8.5, stroke);
        line(9, 9, 15, 15);
        line(15, 9, 9, 15);
        dot(18.8, 5.2, 1.5);
      case FakahaniIconKind.leaf:
        final p = Path()
          ..moveTo(5, 19)
          ..cubicTo(5, 10, 10, 5, 19.5, 4.5)
          ..cubicTo(19.5, 14, 14.5, 19.5, 5, 19)
          ..moveTo(5, 19)
          ..cubicTo(9, 14, 13, 10, 17.5, 6.5);
        canvas.drawPath(p, stroke);
        dot(18.5, 18.5, 1.6);
    }
  }

  @override
  bool shouldRepaint(_FakahaniIconPainter old) =>
      old.kind != kind || old.color != color || old.accent != accent;
}
