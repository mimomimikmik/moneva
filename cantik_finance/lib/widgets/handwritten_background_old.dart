import 'package:flutter/material.dart';
import '../theme/theme_presets.dart';

/// Background handwritten aesthetic:
/// - Gradient lembut
/// - Garis buku tulis (opsional)
/// - Doodle emoji samar
/// - Blob organik
class HandwrittenBackground extends StatelessWidget {
  final Widget child;
  final ThemePreset theme;

  const HandwrittenBackground({
    super.key,
    required this.child,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Layer 1: Gradient
        Container(decoration: BoxDecoration(gradient: theme.bgGradient)),

        // Layer 2: Garis buku tulis (kalau enabled)
        if (theme.hasNotebookLines)
          Positioned.fill(
            child: CustomPaint(
              painter: NotebookLinesPainter(
                lineColor: theme.decorationInkColor.withOpacity(0.15),
                marginColor: theme.primary.withOpacity(0.2),
              ),
            ),
          ),

        // Layer 3: Doodle emoji samar
        Positioned.fill(
          child: CustomPaint(
            painter: DoodlePatternPainter(
              emoji: theme.bgDoodleEmoji,
              color: theme.primary.withOpacity(0.06),
            ),
          ),
        ),

        // Layer 4: Blob shapes
        Positioned(
          top: -60,
          right: -50,
          child: _blob(theme.primary.withOpacity(0.12), 180),
        ),
        Positioned(
          bottom: 120,
          left: -80,
          child: _blob(theme.accent.withOpacity(0.10), 160),
        ),

        // Layer 5: Konten
        child,
      ],
    );
  }

  Widget _blob(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color, blurRadius: 50, spreadRadius: 15),
        ],
      ),
    );
  }
}

/// Garis buku tulis horizontal + margin merah di kiri
class NotebookLinesPainter extends CustomPainter {
  final Color lineColor;
  final Color marginColor;

  NotebookLinesPainter({required this.lineColor, required this.marginColor});

  @override
  void paint(Canvas canvas, Size size) {
    // Garis horizontal
    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;
    const lineHeight = 32.0;
    for (double y = lineHeight; y < size.height; y += lineHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Margin merah di kiri
    final marginPaint = Paint()
      ..color = marginColor
      ..strokeWidth = 2.0;
    canvas.drawLine(const Offset(40, 0), Offset(40, size.height), marginPaint);
  }

  @override
  bool shouldRepaint(covariant NotebookLinesPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

/// Pattern doodle emoji
class DoodlePatternPainter extends CustomPainter {
  final String emoji;
  final Color color;

  DoodlePatternPainter({required this.emoji, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(textDirection: TextDirection.ltr);
    const spacing = 100.0;
    for (double y = 0; y < size.height; y += spacing) {
      for (double x = 0; x < size.width; x += spacing) {
        final offsetX = (y / spacing).round().isEven ? 0.0 : spacing / 2;
        tp.text = TextSpan(
          text: emoji,
          style: TextStyle(fontSize: 22, color: color),
        );
        tp.layout();
        tp.paint(canvas, Offset(x + offsetX, y));
      }
    }
  }

  @override
  bool shouldRepaint(covariant DoodlePatternPainter oldDelegate) =>
      oldDelegate.emoji != emoji;
}
