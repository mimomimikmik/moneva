import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════
// 💰 MODEL TRANSAKSI
// ═══════════════════════════════════════════════════════════
class Transaction {
  final String id;
  final String title;
  final double amount;
  final String category;
  final String emoji;
  final DateTime date;
  final String wallet;
  final bool isIncome;

  Transaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.emoji,
    required this.date,
    required this.wallet,
    this.isIncome = false,
  });
}

// ═══════════════════════════════════════════════════════════
// 🏷️ KATEGORI DENGAN EMOJI
// ═══════════════════════════════════════════════════════════
class Categories {
  static const List<Map<String, dynamic>> expense = [
    {'name': 'Makanan', 'emoji': '🍔', 'color': Color(0xFFFFCC80)},
    {'name': 'Minuman', 'emoji': '🧋', 'color': Color(0xFFFFB6C1)},
    {'name': 'Transport', 'emoji': '🚗', 'color': Color(0xFFB8A9D9)},
    {'name': 'Belanja', 'emoji': '🛍️', 'color': Color(0xFFFFB6C1)},
    {'name': 'Beauty', 'emoji': '💄', 'color': Color(0xFFFF8FA3)},
    {'name': 'Kesehatan', 'emoji': '💊', 'color': Color(0xFFA8E6CF)},
    {'name': 'Hiburan', 'emoji': '🎬', 'color': Color(0xFFD4C5F0)},
    {'name': 'Pendidikan', 'emoji': '📚', 'color': Color(0xFFB8A9D9)},
    {'name': 'Rumah', 'emoji': '🏠', 'color': Color(0xFFFFCC80)},
    {'name': 'Tagihan', 'emoji': '🧾', 'color': Color(0xFFFFB6C1)},
    {'name': 'Listrik', 'emoji': '⚡', 'color': Color(0xFFFFD700)},
    {'name': 'Pulsa', 'emoji': '📱', 'color': Color(0xFFB8A9D9)},
    {'name': 'Lainnya', 'emoji': '📦', 'color': Color(0xFFB0A8BD)},
  ];

  static const List<Map<String, dynamic>> income = [
    {'name': 'Gaji', 'emoji': '💰', 'color': Color(0xFFA8E6CF)},
    {'name': 'Bonus', 'emoji': '🎁', 'color': Color(0xFFFFD700)},
    {'name': 'Investasi', 'emoji': '📈', 'color': Color(0xFF7DCEA0)},
    {'name': 'Hadiah', 'emoji': '💝', 'color': Color(0xFFFFB6C1)},
    {'name': 'Lainnya', 'emoji': '📦', 'color': Color(0xFFB0A8BD)},
  ];

  static const List<Map<String, dynamic>> wallets = [
    {'name': 'Cash', 'emoji': '💵'},
    {'name': 'BCA', 'emoji': '🏦'},
    {'name': 'GoPay', 'emoji': '💙'},
    {'name': 'OVO', 'emoji': '💜'},
    {'name': 'Dana', 'emoji': '💚'},
    {'name': 'ShopeePay', 'emoji': '🧡'},
  ];
}
