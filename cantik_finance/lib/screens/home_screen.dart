import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:moneva/screens/layout_service.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../screens/layout_service.dart';
import '../theme/color_themes.dart' hide AppColors;
import 'layouts/sticker_stack_layout.dart';
import 'layouts/washi_journal_layout.dart';
import 'layouts/polaroid_grid_layout.dart';
import 'layouts/notebook_page_layout.dart';
import 'layouts/bubble_kawaii_layout.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ValueListenableBuilder(
          // listen ke settings → auto rebuild saat layout diganti
          valueListenable: DatabaseService.settings.listenable(),
          builder: (context, _, __) {
            final layout = LayoutService.getCurrentLayout();

            switch (layout) {
              case AppLayout.stickerStack:
                return const StickerStackLayout();
              case AppLayout.washiJournal:
                return const WashiJournalLayout();
              case AppLayout.polaroidGrid:
                return const PolaroidGridLayout();
              case AppLayout.notebookPage:
                return const NotebookPageLayout();
              case AppLayout.bubbleKawaii:
                return const BubbleKawaiiLayout();
            }
          },
        ),
      ),
    );
  }
}
