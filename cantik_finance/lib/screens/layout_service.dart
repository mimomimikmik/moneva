import 'package:hive_flutter/hive_flutter.dart';
import '../services/database_service.dart';

/// Daftar layout yang tersedia
enum AppLayout {
  stickerStack,
  washiJournal,
  polaroidGrid,
  notebookPage,
  bubbleKawaii,
}

extension AppLayoutInfo on AppLayout {
  String get id => name;

  String get title {
    switch (this) {
      case AppLayout.stickerStack:
        return 'Sticker Stack';
      case AppLayout.washiJournal:
        return 'Washi Journal';
      case AppLayout.polaroidGrid:
        return 'Polaroid Grid';
      case AppLayout.notebookPage:
        return 'Notebook Page';
      case AppLayout.bubbleKawaii:
        return 'Bubble Kawaii';
    }
  }

  String get subtitle {
    switch (this) {
      case AppLayout.stickerStack:
        return 'Kartu putih + sticker + FAB';
      case AppLayout.washiJournal:
        return 'Washi tape + timeline aesthetic';
      case AppLayout.polaroidGrid:
        return 'Scrapbook polaroid + grid 2 kolom';
      case AppLayout.notebookPage:
        return 'Buku tulis + garis + tab warna';
      case AppLayout.bubbleKawaii:
        return 'Chat bubble + sticker playful';
    }
  }

  String get emoji {
    switch (this) {
      case AppLayout.stickerStack:
        return '🍓';
      case AppLayout.washiJournal:
        return '🎀';
      case AppLayout.polaroidGrid:
        return '📷';
      case AppLayout.notebookPage:
        return '📓';
      case AppLayout.bubbleKawaii:
        return '💬';
    }
  }
}

class LayoutService {
  static const String _key = 'selected_layout';

  /// Ambil layout yang sedang aktif
  static AppLayout getCurrentLayout() {
    final saved = DatabaseService.settings.get(_key);
    if (saved == null) return AppLayout.stickerStack;
    return AppLayout.values.firstWhere(
      (l) => l.id == saved,
      orElse: () => AppLayout.stickerStack,
    );
  }

  /// Simpan layout pilihan user
  static Future<void> setLayout(AppLayout layout) async {
    await DatabaseService.settings.put(_key, layout.id);
  }
}
