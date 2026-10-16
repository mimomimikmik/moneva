import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/theme_presets.dart';

/// Tombol handwritten aesthetic dengan border sketchy
class HandwrittenButton extends StatefulWidget {
  final String label;
  final String? emoji;
  final IconData? icon;
  final VoidCallback? onPressed;
  final ThemePreset theme;
  final bool isPrimary;
  final bool isOutlined;
  final bool fullWidth;

  const HandwrittenButton({
    super.key,
    required this.label,
    required this.theme,
    this.emoji,
    this.icon,
    this.onPressed,
    this.isPrimary = true,
    this.isOutlined = false,
    this.fullWidth = true,
  });

  @override
  State<HandwrittenButton> createState() => _HandwrittenButtonState();
}

class _HandwrittenButtonState extends State<HandwrittenButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 120),
      vsync: this,
    );
    _scale = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.theme;

    Widget button = CustomPaint(
      painter: _SketchyBorderPainter(
        color: widget.isOutlined ? t.primaryDark : t.primaryDark,
        strokeWidth: 2.5,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          gradient: widget.isOutlined ? null : t.primaryGradient,
          color: widget.isOutlined ? Colors.transparent : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisSize: widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.emoji != null) ...[
              Text(widget.emoji!, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
            ],
            if (widget.icon != null) ...[
              Icon(
                widget.icon,
                color: widget.isOutlined ? t.primaryDark : Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
            ],
            Text(
              widget.label,
              style: t.headingFont(
                fontSize: 18,
                color: widget.isOutlined ? t.primaryDark : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );

    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onPressed,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) =>
            Transform.scale(scale: _scale.value, child: child),
        child: button,
      ),
    );
  }
}

/// Painter untuk border "sketchy" - tidak sempurna, seperti digambar tangan
class _SketchyBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  _SketchyBorderPainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final r = 18.0;
    final random = math.Random(42); // seed biar konsisten

    // Gambar 2 lapis border biar keliatan "sketchy"
    for (int layer = 0; layer < 2; layer++) {
      final path = Path();
      final offset = layer * 1.0;

      // Top edge (dengan sedikit wobble)
      path.moveTo(r + _jitter(random, 0), _jitter(random, 1) + offset);
      path.lineTo(
          size.width - r + _jitter(random, 2), _jitter(random, 3) + offset);

      // Top-right corner
      path.arcToPoint(
        Offset(size.width - _jitter(random, 4) - offset, r),
        radius: Radius.circular(r + _jitter(random, 5)),
      );

      // Right edge
      path.lineTo(size.width - _jitter(random, 6) - offset, size.height - r);

      // Bottom-right corner
      path.arcToPoint(
        Offset(size.width - r, size.height - _jitter(random, 7) - offset),
        radius: Radius.circular(r + _jitter(random, 8)),
      );

      // Bottom edge
      path.lineTo(
          r + _jitter(random, 9), size.height - _jitter(random, 10) - offset);

      // Bottom-left corner
      path.arcToPoint(
        Offset(_jitter(random, 11) + offset, size.height - r),
        radius: Radius.circular(r + _jitter(random, 12)),
      );

      // Left edge
      path.lineTo(_jitter(random, 13) + offset, r);

      // Top-left corner
      path.arcToPoint(
        Offset(r, _jitter(random, 14) + offset),
        radius: Radius.circular(r + _jitter(random, 15)),
      );

      canvas.drawPath(
          path, paint..color = color.withOpacity(0.5 - layer * 0.2));
    }
  }

  double _jitter(math.Random r, int seed) {
    return (r.nextDouble() - 0.5) * 1.5;
  }

  @override
  bool shouldRepaint(covariant _SketchyBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}
