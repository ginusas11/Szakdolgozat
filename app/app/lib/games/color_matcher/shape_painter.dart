import 'dart:math';
import 'package:flutter/material.dart';
import 'color_matcher_models.dart';

/// Húzható alakzat vizuális megjelenítése
class ShapeVisual extends StatelessWidget {
  final Shape shape;
  final double size;

  const ShapeVisual({
    super.key,
    required this.shape,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        size: Size(size, size),
        painter: _ShapeArtPainter(shape: shape),
      ),
    );
  }
}

class _ShapeArtPainter extends CustomPainter {
  final Shape shape;

  const _ShapeArtPainter({required this.shape});

  Color _darkenShade(Color baseColor, {double amount = 0.16}) {
    final hsl = HSLColor.fromColor(baseColor);
    final darkenedLightness = (hsl.lightness - amount).clamp(0.0, 1.0);
    return hsl.withLightness(darkenedLightness).toColor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bodyFill = shape.color == Colors.white ? Colors.grey.shade100 : shape.color;
    final outlineColor = shape.color == Colors.white
        ? Colors.grey.shade400
        : _darkenShade(shape.color, amount: 0.18);

    final fillPaint = Paint()
      ..color = bodyFill
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final strokePaint = Paint()
      ..color = outlineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.025).clamp(1.5, 4.0)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    switch (shape.artType) {
      case ShapeArtType.apple:
        _paintApple(canvas, w, h, fillPaint, strokePaint);
        break;
      case ShapeArtType.orangeFruit:
        _paintOrange(canvas, w, h, fillPaint, strokePaint);
        break;
      case ShapeArtType.star:
        _paintStar(canvas, w, h, fillPaint, strokePaint);
        break;
      case ShapeArtType.moon:
        _paintMoon(canvas, w, h, fillPaint, strokePaint);
        break;
    }
  }

  void _paintApple(
    Canvas canvas,
    double w,
    double h,
    Paint fillPaint,
    Paint strokePaint,
  ) {
    final applePath = Path()
      ..moveTo(w * 0.50, h * 0.28)
      ..cubicTo(w * 0.34, h * 0.16, w * 0.12, h * 0.25, w * 0.16, h * 0.54)
      ..cubicTo(w * 0.19, h * 0.77, w * 0.35, h * 0.90, w * 0.44, h * 0.89)
      ..quadraticBezierTo(w * 0.50, h * 0.87, w * 0.56, h * 0.89)
      ..cubicTo(w * 0.65, h * 0.90, w * 0.81, h * 0.77, w * 0.84, h * 0.54)
      ..cubicTo(w * 0.88, h * 0.25, w * 0.66, h * 0.16, w * 0.50, h * 0.28)
      ..close();

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.drawPath(applePath, fillPaint);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.32, h * 0.44),
        width: w * 0.11,
        height: h * 0.22,
      ),
      highlightPaint,
    );
    canvas.drawPath(applePath, strokePaint);

    final stemPaint = Paint()
      ..color = const Color(0xFF6D4C41)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.055).clamp(2.5, 7.0)
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    final stemPath = Path()
      ..moveTo(w * 0.50, h * 0.28)
      ..quadraticBezierTo(w * 0.52, h * 0.14, w * 0.58, h * 0.10);
    canvas.drawPath(stemPath, stemPaint);

    final leafPaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final leafPath = Path()
      ..moveTo(w * 0.51, h * 0.22)
      ..quadraticBezierTo(w * 0.68, h * 0.12, w * 0.76, h * 0.22)
      ..quadraticBezierTo(w * 0.64, h * 0.31, w * 0.51, h * 0.22)
      ..close();

    canvas.drawPath(leafPath, leafPaint);
  }

  void _paintOrange(
    Canvas canvas,
    double w,
    double h,
    Paint fillPaint,
    Paint strokePaint,
  ) {
    final center = Offset(w * 0.50, h * 0.56);
    final radius = min(w, h) * 0.34;

    canvas.drawCircle(center, radius, fillPaint);

    final dotPaint = Paint()
      ..color = _darkenShade(shape.color, amount: 0.24).withValues(alpha: 0.35)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final dots = [
      Offset(w * 0.36, h * 0.48),
      Offset(w * 0.44, h * 0.64),
      Offset(w * 0.60, h * 0.52),
      Offset(w * 0.55, h * 0.72),
      Offset(w * 0.66, h * 0.65),
    ];
    for (final d in dots) {
      canvas.drawCircle(d, (w * 0.014).clamp(1.0, 2.5), dotPaint);
    }

    canvas.drawCircle(center, radius, strokePaint);

    final stemPaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.045).clamp(2.0, 6.0)
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawLine(
      Offset(w * 0.50, h * 0.23),
      Offset(w * 0.52, h * 0.14),
      stemPaint,
    );

    final leafPaint = Paint()
      ..color = const Color(0xFF388E3C)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final leafPath = Path()
      ..moveTo(w * 0.51, h * 0.20)
      ..quadraticBezierTo(w * 0.67, h * 0.13, w * 0.73, h * 0.23)
      ..quadraticBezierTo(w * 0.61, h * 0.29, w * 0.51, h * 0.20)
      ..close();

    canvas.drawPath(leafPath, leafPaint);
  }

  void _paintStar(
    Canvas canvas,
    double w,
    double h,
    Paint fillPaint,
    Paint strokePaint,
  ) {
    final center = Offset(w * 0.50, h * 0.52);
    final outerR = min(w, h) * 0.42;
    final innerR = outerR * 0.45;
    const points = 5;

    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final angle = -pi / 2 + (i * pi / points);
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, strokePaint);
  }

  void _paintMoon(
    Canvas canvas,
    double w,
    double h,
    Paint fillPaint,
    Paint strokePaint,
  ) {
    final center = Offset(w * 0.50, h * 0.50);
    final radius = min(w, h) * 0.38;

    final outerCircle = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final innerCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(center.dx + radius * 0.42, center.dy - radius * 0.16),
          radius: radius * 0.82,
        ),
      );

    final crescent = Path.combine(PathOperation.difference, outerCircle, innerCircle);
    canvas.drawPath(crescent, fillPaint);
    canvas.drawPath(crescent, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _ShapeArtPainter oldDelegate) {
    return oldDelegate.shape != shape;
  }
}

/// Célpont színkör vizuális megjelenítése
class ColorCircleVisual extends StatelessWidget {
  final ColorCircle circle;
  final double size;
  final bool highlighted;

  const ColorCircleVisual({
    super.key,
    required this.circle,
    this.size = 185,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: circle.color,
        shape: BoxShape.circle,
        border: Border.all(
          color: highlighted ? Colors.greenAccent : Colors.black26,
          width: highlighted ? 5 : 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
    );
  }
}

/// GPU-gyorsított szaggatott nyíl rajzoló
class DashedArrowPainter extends CustomPainter {
  final Color color;

  const DashedArrowPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = (size.height * 0.1).clamp(3.0, 6.0)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final startY = size.height / 2;
    const dashWidth = 7.0;
    const dashSpace = 7.0;
    final endX = max(0.0, size.width - 12);

    double currentX = 0;
    while (currentX < endX) {
      final nextX = min(currentX + dashWidth, endX);
      canvas.drawLine(
        Offset(currentX, startY),
        Offset(nextX, startY),
        paint,
      );
      currentX += dashWidth + dashSpace;
    }

    final headSize = min(10.0, size.height * 0.22);
    final arrowPath = Path()
      ..moveTo(size.width - headSize - 6, startY - headSize)
      ..lineTo(size.width - 4, startY)
      ..lineTo(size.width - headSize - 6, startY + headSize);

    canvas.drawPath(arrowPath, paint);
  }

  @override
  bool shouldRepaint(covariant DashedArrowPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Kontúros felirat megjelenítése
class OutlinedLabelText extends StatelessWidget {
  final String text;
  final Color fillColor;
  final Color strokeColor;
  final double fontSize;

  const OutlinedLabelText({
    super.key,
    required this.text,
    required this.fillColor,
    required this.strokeColor,
    required this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = (fontSize * 0.18).clamp(2.5, 4.5)
              ..color = strokeColor,
          ),
        ),
        Text(
          text,
          maxLines: 1,
          softWrap: false,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.0,
            color: fillColor,
          ),
        ),
      ],
    );
  }
}