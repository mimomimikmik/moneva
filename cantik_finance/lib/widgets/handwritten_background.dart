import 'package:flutter/material.dart';
import '../theme/theme_presets.dart';
import 'handwritten_widgets.dart';

class HandwrittenBackground extends StatelessWidget {
  final Widget child;
  final ThemePreset theme;
  final bool showBlobs;
  final bool showDoodle;

  const HandwrittenBackground({
    super.key,
    required this.child,
    required this.theme,
    this.showBlobs = true,
    this.showDoodle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(decoration: BoxDecoration(gradient: theme.bgGradient)),
        if (showBlobs) ...[
          Positioned(
            top: -80,
            right: -60,
            child: _blob(theme.accent.withOpacity(0.30), 200),
          ),
          Positioned(
            bottom: 100,
            left: -80,
            child: _blob(theme.primaryLight.withOpacity(0.45), 220),
          ),
        ],
        if (showDoodle)
          Positioned.fill(
            child: CustomPaint(
              painter: DoodlePatternPainter(
                emoji: theme.bgDoodleEmoji,
                color: theme.primary.withOpacity(0.10),
              ),
            ),
          ),
        child,
      ],
    );
  }

  Widget _blob(Color color, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withOpacity(0)],
          ),
        ),
      );
}
