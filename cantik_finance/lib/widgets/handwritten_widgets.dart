import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/theme_presets.dart';

// ═══════════════════════════════════════════════════════════
// 1. DASHED BORDER PAINTER (untuk kartu & tombol)
// ═══════════════════════════════════════════════════════════
class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  DashedBorderPainter({
    required this.color,
    this.radius = 20,
    this.dashWidth = 6,
    this.dashSpace = 4,
    this.strokeWidth = 1.8,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(radius),
      ));
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        final n = d + dashWidth;
        canvas.drawPath(
            metric.extractPath(d, n.clamp(0, metric.length)), paint);
        d = n + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant DashedBorderPainter old) => false;
}

// ═══════════════════════════════════════════════════════════
// 2. DASHED HORIZONTAL LINE
// ═══════════════════════════════════════════════════════════
class DashedLinePainter extends CustomPainter {
  final Color color;
  DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + 4).clamp(0, size.width), size.height / 2),
        paint,
      );
      x += 8;
    }
  }

  @override
  bool shouldRepaint(covariant DashedLinePainter old) => false;
}

// ═══════════════════════════════════════════════════════════
// 3. STICKER BADGE (emoji di sudut kartu)
// ═══════════════════════════════════════════════════════════
class StickerBadge extends StatelessWidget {
  final String emoji;
  final ThemePreset theme;
  final double size;
  final double angle;

  const StickerBadge({
    super.key,
    required this.emoji,
    required this.theme,
    this.size = 36,
    this.angle = 0.2,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: theme.primaryLight,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: theme.primary.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(emoji, style: TextStyle(fontSize: size * 0.55)),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 4. HANDWRITTEN CARD (kartu putih dashed)
// ═══════════════════════════════════════════════════════════
class HandwrittenCard extends StatelessWidget {
  final Widget child;
  final ThemePreset theme;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final String? stickerEmoji;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final double radius;

  const HandwrittenCard({
    super.key,
    required this.child,
    required this.theme,
    this.padding,
    this.margin,
    this.stickerEmoji,
    this.onTap,
    this.backgroundColor,
    this.radius = 22,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin ?? EdgeInsets.zero,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CustomPaint(
              painter: DashedBorderPainter(
                color: theme.primary.withOpacity(0.35),
                radius: radius,
              ),
              child: Container(
                padding: padding ?? const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: backgroundColor ?? theme.bgCard,
                  borderRadius: BorderRadius.circular(radius),
                ),
                child: child,
              ),
            ),
            if (stickerEmoji != null)
              Positioned(
                top: -8,
                right: -4,
                child: StickerBadge(emoji: stickerEmoji!, theme: theme),
              ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 5. WASHI TAPE (selotip dekoratif)
// ═══════════════════════════════════════════════════════════
class WashiTape extends StatelessWidget {
  final Color color;
  final double width;
  final double height;
  final double angle;

  const WashiTape({
    super.key,
    required this.color,
    this.width = 80,
    this.height = 22,
    this.angle = -0.05,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color.withOpacity(0.75),
          borderRadius: BorderRadius.circular(2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 6. DOODLE PATTERN PAINTER (background emoji)
// ═══════════════════════════════════════════════════════════
class DoodlePatternPainter extends CustomPainter {
  final String emoji;
  final Color color;
  DoodlePatternPainter({required this.emoji, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(textDirection: TextDirection.ltr);
    const sp = 90.0;
    for (double y = 60; y < size.height; y += sp) {
      for (double x = 20; x < size.width; x += sp) {
        final ox = (y / sp).round().isEven ? 0.0 : sp / 2;
        tp.text = TextSpan(
          text: emoji,
          style: TextStyle(fontSize: 20, color: color),
        );
        tp.layout();
        tp.paint(canvas, Offset(x + ox, y));
      }
    }
  }

  @override
  bool shouldRepaint(covariant DoodlePatternPainter old) => false;
}

// ═══════════════════════════════════════════════════════════
// 7. NOTEBOOK LINES PAINTER (garis buku tulis)
// ═══════════════════════════════════════════════════════════
class NotebookLinesPainter extends CustomPainter {
  final Color lineColor;
  final Color marginColor;
  NotebookLinesPainter({
    required this.lineColor,
    required this.marginColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;
    for (double y = 32; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }
    final marginPaint = Paint()
      ..color = marginColor
      ..strokeWidth = 2.0;
    canvas.drawLine(const Offset(40, 0), Offset(40, size.height), marginPaint);
  }

  @override
  bool shouldRepaint(covariant NotebookLinesPainter old) => false;
}
