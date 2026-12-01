import 'package:flutter/material.dart';

import '../../../app/app_colors.dart' show AppColors, BrandColors;

/// Gmail "M" drawn in code inside a white circle / rounded square.
/// Swap for the official asset (assets/svg/gmail.svg) when available.
class GmailLogo extends StatelessWidget {
  const GmailLogo({super.key, this.size = 44, this.radius});

  final double size;
  final double? radius; // null = circle

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        shape: radius == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: radius == null ? null : BorderRadius.circular(radius!),
        border: radius == null
            ? null
            : Border.all(color: AppColors.borderColor),
      ),
      padding: EdgeInsets.all(size * 0.24),
      child: const CustomPaint(painter: _GmailPainter()),
    );
  }
}

class _GmailPainter extends CustomPainter {
  const _GmailPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height * 0.78;
    final top = (size.height - h) / 2;
    final stroke = w * 0.2;
    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final l = stroke / 2;
    final r = w - stroke / 2;
    final t = top + stroke / 2;
    final b = top + h - stroke / 2;
    final mid = Offset(w / 2, top + h * 0.55);

    canvas.drawLine(Offset(l, t), Offset(l, b), p(BrandColors.googleBlue));
    canvas.drawLine(Offset(r, t), Offset(r, b), p(BrandColors.googleGreen));
    canvas.drawLine(Offset(l, t), mid, p(BrandColors.googleRed));
    canvas.drawLine(mid, Offset(r, t), p(BrandColors.googleRed));
    canvas.drawCircle(
      Offset(r, t),
      stroke / 2,
      Paint()..color = BrandColors.googleYellow,
    );
    canvas.drawCircle(
      Offset(l, t),
      stroke / 2,
      Paint()..color = BrandColors.googleRedDark,
    );
  }

  @override
  bool shouldRepaint(_GmailPainter oldDelegate) => false;
}
