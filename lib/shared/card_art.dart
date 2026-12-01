import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app_colors.dart' show AppColors;
import '../features/cards/models/credit_card.dart';
import 'app_network_image.dart';

/// Card artwork: the server image ([imageUrl]) when there is one,
/// otherwise drawn in code (gradient + pattern + gold chip).
/// Used for small thumbnails (44 x 28) and the bigger cards on Home.
class CardArt extends StatelessWidget {
  const CardArt({
    super.key,
    required this.design,
    this.imageUrl,
    this.width = 44,
    this.showShadow = false,
  });

  /// Shortcut for a [CreditCard].
  CardArt.of(
    CreditCard card, {
    Key? key,
    double width = 44,
    bool showShadow = false,
  }) : this(
         key: key,
         design: card.design,
         imageUrl: card.imageUrl,
         width: width,
         showShadow: showShadow,
       );

  final CardDesign design;
  final String? imageUrl;
  final double width;
  final bool showShadow;

  static const double ratio = 1.586; // real card ratio

  @override
  Widget build(BuildContext context) {
    final height = width / ratio;
    final radius = BorderRadius.circular(width * 0.09);
    final drawn = _drawn(height, radius);
    if (imageUrl == null) return drawn;
    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: showShadow ? _shadow : null,
      ),
      child: AppNetworkImage(
        url: imageUrl,
        width: width,
        height: height,
        borderRadius: width * 0.09,
        placeholder: drawn,
        errorWidget: drawn, // broken URL -> drawn card
      ),
    );
  }

  List<BoxShadow> get _shadow => [
    BoxShadow(
      color: AppColors.shadow.withAlpha(60),
      blurRadius: width * 0.12,
      offset: Offset(0, width * 0.05),
    ),
  ];

  Widget _drawn(double height, BorderRadius radius) {
    final chipW = width * 0.17;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: design.colors,
        ),
        boxShadow: showShadow ? _shadow : null,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _PatternPainter(design.pattern, design.accent),
              ),
            ),
            // Gold chip.
            Positioned(
              left: width * 0.1,
              top: height * 0.36,
              child: Container(
                width: chipW,
                height: chipW * 0.78,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(chipW * 0.18),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: AppColors.cardChipGradient,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter(this.pattern, this.accent);

  final CardPattern pattern;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(0.8, w * 0.012);

    switch (pattern) {
      case CardPattern.plain:
        return;
      case CardPattern.waves:
        for (var i = 0; i < 6; i++) {
          final y = h * (0.15 + i * 0.14);
          final path = Path()..moveTo(w * 0.25, y + h * 0.4);
          path.quadraticBezierTo(w * 0.6, y - h * 0.3, w * 1.1, y);
          canvas.drawPath(path, paint);
        }
      case CardPattern.arc:
        paint.strokeWidth = math.max(1, w * 0.03);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * 0.95, h * 0.05), radius: w * 0.5),
          0.6,
          1.9,
          false,
          paint,
        );
      case CardPattern.stripes:
        paint
          ..style = PaintingStyle.fill
          ..color = accent;
        for (var x = -h; x < w; x += w * 0.08) {
          final path = Path()
            ..moveTo(x, h)
            ..lineTo(x + w * 0.03, h)
            ..lineTo(x + h + w * 0.03, 0)
            ..lineTo(x + h, 0)
            ..close();
          canvas.drawPath(path, paint);
        }
      case CardPattern.lines:
        for (var i = 1; i < 5; i++) {
          canvas.drawLine(
            Offset(w * (0.45 + i * 0.12), 0),
            Offset(w * (0.2 + i * 0.12), h),
            paint,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) =>
      old.pattern != pattern || old.accent != accent;
}
