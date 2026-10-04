import 'package:flutter/material.dart';
import '../theme/color_themes.dart';
import '../theme/app_theme.dart';
import '../theme/theme_manager.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNav({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          decoration: BoxDecoration(
            color: theme.bgCard,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
            boxShadow: [
              BoxShadow(
                color: theme.primary.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded, 'Home', theme),
              _navItem(1, Icons.add_circle_rounded, 'Catat', theme),
              _navItem(2, Icons.bar_chart_rounded, 'Stats', theme),
              _navItem(3, Icons.person_rounded, 'Profil', theme),
            ],
          ),
        );
      },
    );
  }

  Widget _navItem(int index, IconData icon, String label, dynamic theme) {
    final active = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: active ? 20 : 12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: active ? theme.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: active ? theme.primaryDark : theme.textLight,
              size: 24,
            ),
            if (active) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.bodyBold.copyWith(
                  color: theme.primaryDark,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
