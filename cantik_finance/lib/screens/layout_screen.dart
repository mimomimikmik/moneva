import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:moneva/screens/layout_service.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../theme/color_themes.dart' hide AppColors;

class LayoutScreen extends StatelessWidget {
  const LayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('🎨 Pilih Layout'),
        backgroundColor: AppColors.bg,
      ),
      body: ValueListenableBuilder(
        valueListenable: DatabaseService.settings.listenable(),
        builder: (context, box, _) {
          final current = LayoutService.getCurrentLayout();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: AppLayout.values.map((layout) {
              final isSelected = layout == current;
              return _buildLayoutCard(context, layout, isSelected);
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildLayoutCard(
      BuildContext context, AppLayout layout, bool isSelected) {
    return GestureDetector(
      onTap: () async {
        await LayoutService.setLayout(layout);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('✅ Layout diganti ke "${layout.title}"'),
              backgroundColor: AppColors.success,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: Text(layout.emoji, style: const TextStyle(fontSize: 30)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(layout.title, style: AppTextStyles.bodyBold),
                      if (isSelected) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Aktif',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(layout.subtitle, style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: AppColors.textLight, size: 14),
          ],
        ),
      ),
    );
  }
}
