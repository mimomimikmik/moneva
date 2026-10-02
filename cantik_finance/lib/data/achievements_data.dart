import '../models/achievement.dart';

// ═══════════════════════════════════════════════════════════
// 🏆 DAFTAR ACHIEVEMENT
// ═══════════════════════════════════════════════════════════
const List<Achievement> allAchievements = [
  // ═══ TRANSAKSI ═══
  Achievement(
    id: 'first_transaction',
    title: 'Langkah Pertama',
    description: 'Catat transaksi pertamamu',
    emoji: '🌱',
    category: 'transaction',
    xpReward: 20,
  ),
  Achievement(
    id: 'ten_transactions',
    title: 'Rajin Mencatat',
    description: 'Catat 10 transaksi',
    emoji: '📝',
    category: 'transaction',
    xpReward: 50,
  ),
  Achievement(
    id: 'fifty_transactions',
    title: 'Sultan Catat',
    description: 'Catat 50 transaksi',
    emoji: '👑',
    category: 'transaction',
    xpReward: 200,
  ),
  Achievement(
    id: 'hundred_transactions',
    title: 'Ratu Keuangan',
    description: 'Catat 100 transaksi',
    emoji: '🏆',
    category: 'transaction',
    xpReward: 500,
  ),

  // ═══ PEMASUKAN ═══
  Achievement(
    id: 'first_income',
    title: 'Cuan Pertama',
    description: 'Catat pemasukan pertama',
    emoji: '💵',
    category: 'income',
    xpReward: 30,
  ),
  Achievement(
    id: 'million_club',
    title: 'Million Club',
    description: 'Total pemasukan mencapai Rp 1 juta',
    emoji: '💰',
    category: 'income',
    xpReward: 100,
  ),
  Achievement(
    id: 'ten_million_club',
    title: 'Ten Million Club',
    description: 'Total pemasukan mencapai Rp 10 juta',
    emoji: '💎',
    category: 'income',
    xpReward: 500,
  ),

  // ═══ STREAK ═══
  Achievement(
    id: 'streak_3',
    title: 'Streak 3 Hari',
    description: 'Catat 3 hari berturut-turut',
    emoji: '🔥',
    category: 'streak',
    xpReward: 50,
  ),
  Achievement(
    id: 'streak_7',
    title: 'Streak 7 Hari',
    description: 'Catat 7 hari berturut-turut',
    emoji: '🔥🔥',
    category: 'streak',
    xpReward: 150,
  ),
  Achievement(
    id: 'streak_30',
    title: 'Streak 30 Hari',
    description: 'Catat 30 hari berturut-turut',
    emoji: '🌟',
    category: 'streak',
    xpReward: 500,
  ),

  // ═══ PET ═══
  Achievement(
    id: 'pet_level_5',
    title: 'Pet Berkembang',
    description: 'Pet mencapai level 5',
    emoji: '🐱',
    category: 'pet',
    xpReward: 100,
  ),
  Achievement(
    id: 'pet_level_10',
    title: 'Pet Dewasa',
    description: 'Pet mencapai level 10',
    emoji: '🐈',
    category: 'pet',
    xpReward: 300,
  ),

  // ═══ SPECIAL ═══
  Achievement(
    id: 'top_makanan',
    title: 'Foodie',
    description: 'Kategori "Makanan" jadi top pengeluaran',
    emoji: '🍔',
    category: 'special',
    xpReward: 50,
  ),
  Achievement(
    id: 'first_edit',
    title: 'Rapi',
    description: 'Edit transaksi pertama',
    emoji: '✏️',
    category: 'special',
    xpReward: 30,
  ),
  Achievement(
    id: 'first_backdate',
    title: 'Time Traveler',
    description: 'Catat transaksi backdate',
    emoji: '⏪',
    category: 'special',
    xpReward: 40,
  ),
];

// ═══ CEK ACHIEVEMENT ═══
bool checkAchievement(String id, Map<String, dynamic> stats) {
  switch (id) {
    case 'first_transaction':
      return (stats['totalTransactions'] as int) >= 1;
    case 'ten_transactions':
      return (stats['totalTransactions'] as int) >= 10;
    case 'fifty_transactions':
      return (stats['totalTransactions'] as int) >= 50;
    case 'hundred_transactions':
      return (stats['totalTransactions'] as int) >= 100;
    case 'first_income':
      return (stats['totalIncome'] as double) > 0;
    case 'million_club':
      return (stats['totalIncome'] as double) >= 1000000;
    case 'ten_million_club':
      return (stats['totalIncome'] as double) >= 10000000;
    case 'streak_3':
      return (stats['streak'] as int) >= 3;
    case 'streak_7':
      return (stats['streak'] as int) >= 7;
    case 'streak_30':
      return (stats['streak'] as int) >= 30;
    case 'pet_level_5':
      return (stats['petLevel'] as int) >= 5;
    case 'pet_level_10':
      return (stats['petLevel'] as int) >= 10;
    case 'top_makanan':
      return (stats['topCategory'] as String?) == 'Makanan';
    default:
      return false;
  }
}
