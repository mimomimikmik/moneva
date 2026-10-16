import 'package:flutter/material.dart';
import '../theme/theme_presets.dart';

/// Kartu handwritten aesthetic dengan border titik-titik & washi tape
class CuteCard extends StatelessWidget {
  final Widget child;
  final ThemePreset theme;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final VoidCallback? onTap;
  final bool hasWashiTape; // selotip di atas kartu
  final bool hasSticker; // sticker emoji di sudut
  final String? stickerEmoji;
  final bool hasShadow;

  const CuteCard({
    super.key,
    required this.child,
    required this.theme,
    this.padding,
    this.margin,
    this.onTap,
    this.hasWashiTape = false,
    this.hasSticker = false,
    this.stickerEmoji,
    this.hasShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = CustomPaint(
      painter: _DottedBorderPainter(
        color: theme.primary.withOpacity(0.4),
        radius: theme.cardRadius,
        dashWidth: 5,
        dashSpace: 4,
      ),
      child: Container(
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.bgCard,
          borderRadius: BorderRadius.circular(theme.cardRadius),
          boxShadow: hasShadow
              ? [
                  BoxShadow(
                    color: theme.primary.withOpacity(0.10),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: child,
      ),
    );

    // Washi tape di atas
    if (hasWashiTape) {
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          content,
          Positioned(
            top: -8,
            left: 20,
            right: 20,
            child: Container(
              height: 18,
              decoration: BoxDecoration(
                color: theme.accent.withOpacity(0.7),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ],
      );
    }

    // Sticker emoji
    if (hasSticker && stickerEmoji != null) {
      content = Stack(
        clipBehavior: Clip.none,
        children: [
          content,
          Positioned(
            top: -10,
            right: -6,
            child: Transform.rotate(
              angle: 0.3,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.primaryLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child:
                    Text(stickerEmoji!, style: const TextStyle(fontSize: 18)),
              ),
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: margin ?? const EdgeInsets.only(bottom: 12),
        child: content,
      ),
    );
  }
}

/// Painter untuk border titik-titik (dotted border)
class _DottedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double dashWidth;
  final double dashSpace;

  _DottedBorderPainter({
    required this.color,
    required this.radius,
    required this.dashWidth,
    required this.dashSpace,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Radius.circular(radius),
      ));

    // Draw dashed path
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final nextDistance = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, nextDistance.clamp(0, metric.length)),
          paint,
        );
        distance = nextDistance + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DottedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
