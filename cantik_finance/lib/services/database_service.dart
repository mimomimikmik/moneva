import 'package:hive_flutter/hive_flutter.dart';

// ═══════════════════════════════════════════════════════════
// 💾 DATABASE SERVICE — Hive (Lokal, Offline)
// ═══════════════════════════════════════════════════════════
class DatabaseService {
  static const String boxTransactions = 'transactions';
  static const String boxSettings = 'settings';
  static const String boxPet = 'pet';

  // ═══ INIT ═══
  static Future<void> init() async {
    await Hive.initFlutter();

    // Buka box
    await Hive.openBox(boxTransactions);
    await Hive.openBox(boxSettings);
    await Hive.openBox(boxPet);

    // Set default settings
    final settings = Hive.box(boxSettings);
    if (!settings.containsKey('onboarding_done')) {
      await settings.put('onboarding_done', false);
    }
    if (!settings.containsKey('user_name')) {
      await settings.put('user_name', 'Cantik');
    }

    // Set default pet
    final pet = Hive.box(boxPet);
    if (!pet.containsKey('level')) {
      await pet.put('level', 1);
      await pet.put('xp', 0);
      await pet.put('name', 'Mochi');
      await pet.put('hunger', 100);
      await pet.put('streak', 0);
    }
  }

  // ═══ TRANSAKSI ═══
  static Box get transactions => Hive.box(boxTransactions);
  static Box get settings => Hive.box(boxSettings);
  static Box get pet => Hive.box(boxPet);

  /// Tambah transaksi
  static Future<void> addTransaction(Map<String, dynamic> data) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    await transactions.put(id, {
      'id': id,
      'title': data['title'],
      'amount': data['amount'],
      'category': data['category'],
      'emoji': data['emoji'],
      'wallet': data['wallet'],
      'isIncome': data['isIncome'],
      'date': data['date'].toIso8601String(),
    });

    // Update pet XP
    await addXp(10);
  }

  /// Hapus transaksi
  static Future<void> deleteTransaction(String id) async {
    await transactions.delete(id);
  }

  /// Edit transaksi
  static Future<void> updateTransaction(
      String id, Map<String, dynamic> data) async {
    await transactions.put(id, {
      ...data,
      'id': id,
      'date': data['date'] is String
          ? data['date']
          : data['date'].toIso8601String(),
    });
  }

  /// Ambil semua transaksi (sorted by date desc)
  static List<Map<String, dynamic>> getAllTransactions() {
    final list = transactions.values.map((e) {
      final map = Map<String, dynamic>.from(e);
      return map;
    }).toList();

    list.sort((a, b) {
      final dateA = DateTime.parse(a['date']);
      final dateB = DateTime.parse(b['date']);
      return dateB.compareTo(dateA);
    });

    return list;
  }

  /// Filter transaksi
  static List<Map<String, dynamic>> filterTransactions({
    String? kategori,
    String? wallet,
    DateTime? startDate,
    DateTime? endDate,
    bool? isIncome,
    String? search,
  }) {
    var list = getAllTransactions();

    if (kategori != null && kategori.isNotEmpty) {
      list = list.where((t) => t['category'] == kategori).toList();
    }
    if (wallet != null && wallet.isNotEmpty) {
      list = list.where((t) => t['wallet'] == wallet).toList();
    }
    if (isIncome != null) {
      list = list.where((t) => t['isIncome'] == isIncome).toList();
    }
    if (startDate != null) {
      list = list
          .where((t) => DateTime.parse(t['date']).isAfter(startDate))
          .toList();
    }
    if (endDate != null) {
      list = list
          .where((t) => DateTime.parse(t['date']).isBefore(endDate))
          .toList();
    }
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      list = list
          .where((t) =>
              t['title'].toString().toLowerCase().contains(q) ||
              t['category'].toString().toLowerCase().contains(q))
          .toList();
    }

    return list;
  }

  /// Total pemasukan
  static double getTotalIncome() {
    return getAllTransactions()
        .where((t) => t['isIncome'] == true)
        .fold(0.0, (sum, t) => sum + (t['amount'] as num).toDouble());
  }

  /// Total pengeluaran
  static double getTotalExpense() {
    return getAllTransactions()
        .where((t) => t['isIncome'] == false)
        .fold(0.0, (sum, t) => sum + (t['amount'] as num).toDouble());
  }

  /// Saldo
  static double getBalance() {
    return getTotalIncome() - getTotalExpense();
  }

  /// Pengeluaran per kategori
  static Map<String, double> getExpenseByCategory() {
    final map = <String, double>{};
    for (final t in getAllTransactions()) {
      if (t['isIncome'] == false) {
        final cat = t['category'] as String;
        map[cat] = (map[cat] ?? 0) + (t['amount'] as num).toDouble();
      }
    }
    return map;
  }

  // ═══ PET & GAMIFIKASI ═══
  static Future<void> addXp(int xp) async {
    final currentXp = (pet.get('xp') ?? 0) as int;
    final currentLevel = (pet.get('level') ?? 1) as int;
    final newXp = currentXp + xp;

    // Level up setiap 100 XP
    final newLevel = (newXp / 100).floor() + 1;

    await pet.put('xp', newXp);
    if (newLevel > currentLevel) {
      await pet.put('level', newLevel);
    }
  }

  static int getPetLevel() => (pet.get('level') ?? 1) as int;
  static int getPetXp() => (pet.get('xp') ?? 0) as int;
  static String getPetName() => (pet.get('name') ?? 'Mochi') as String;
  static int getStreak() => (pet.get('streak') ?? 0) as int;

  static Future<void> updateStreak() async {
    final lastDate = settings.get('last_transaction_date');
    final today = DateTime.now().toIso8601String().substring(0, 10);

    if (lastDate == null) {
      await pet.put('streak', 1);
    } else if (lastDate == today) {
      // Sudah catat hari ini, tidak perlu update streak
    } else {
      final last = DateTime.parse(lastDate);
      final diff = DateTime.now().difference(last).inDays;
      if (diff == 1) {
        final current = (pet.get('streak') ?? 0) as int;
        await pet.put('streak', current + 1);
      } else {
        await pet.put('streak', 1);
      }
    }

    await settings.put('last_transaction_date', today);
  }

  /// Ambil 1 transaksi by ID
  static Map<String, dynamic>? getTransactionById(String id) {
    final data = transactions.get(id);
    if (data == null) return null;
    return Map<String, dynamic>.from(data);
  }

  /// Group transaksi by tanggal
  static Map<String, List<Map<String, dynamic>>> groupByDate() {
    final all = getAllTransactions();
    final grouped = <String, List<Map<String, dynamic>>>{};

    for (final t in all) {
      final date = DateTime.parse(t['date']);
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(t);
    }

    return grouped;
  }

  /// Filter transaksi dengan banyak kriteria
  static List<Map<String, dynamic>> filterAdvanced({
    DateTime? startDate,
    DateTime? endDate,
    List<String>? categories,
    List<String>? wallets,
    bool? isIncome,
    double? minAmount,
    double? maxAmount,
    String? search,
    String sortBy = 'date_desc',
  }) {
    var list = getAllTransactions();

    // Filter tanggal
    if (startDate != null) {
      list = list.where((t) {
        final d = DateTime.parse(t['date']);
        return d.isAfter(startDate.subtract(const Duration(seconds: 1)));
      }).toList();
    }
    if (endDate != null) {
      list = list.where((t) {
        final d = DateTime.parse(t['date']);
        return d.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();
    }

    // Filter kategori
    if (categories != null && categories.isNotEmpty) {
      list = list.where((t) => categories.contains(t['category'])).toList();
    }

    // Filter wallet
    if (wallets != null && wallets.isNotEmpty) {
      list = list.where((t) => wallets.contains(t['wallet'])).toList();
    }

    // Filter tipe
    if (isIncome != null) {
      list = list.where((t) => t['isIncome'] == isIncome).toList();
    }

    // Filter nominal
    if (minAmount != null) {
      list = list.where((t) => (t['amount'] as num) >= minAmount).toList();
    }
    if (maxAmount != null) {
      list = list.where((t) => (t['amount'] as num) <= maxAmount).toList();
    }

    // Filter search
    if (search != null && search.isNotEmpty) {
      final q = search.toLowerCase();
      list = list
          .where((t) =>
              t['title'].toString().toLowerCase().contains(q) ||
              t['category'].toString().toLowerCase().contains(q) ||
              t['wallet'].toString().toLowerCase().contains(q))
          .toList();
    }

    // Sort
    switch (sortBy) {
      case 'date_desc':
        list.sort((a, b) =>
            DateTime.parse(b['date']).compareTo(DateTime.parse(a['date'])));
        break;
      case 'date_asc':
        list.sort((a, b) =>
            DateTime.parse(a['date']).compareTo(DateTime.parse(b['date'])));
        break;
      case 'amount_desc':
        list.sort((a, b) => (b['amount'] as num).compareTo(a['amount'] as num));
        break;
      case 'amount_asc':
        list.sort((a, b) => (a['amount'] as num).compareTo(b['amount'] as num));
        break;
    }

    return list;
  }

  /// Ambil daftar kategori unik yang pernah dipakai
  static List<String> getUsedCategories() {
    final set = <String>{};
    for (final t in getAllTransactions()) {
      set.add(t['category'] as String);
    }
    return set.toList()..sort();
  }

  /// Ambil daftar wallet unik yang pernah dipakai
  static List<String> getUsedWallets() {
    final set = <String>{};
    for (final t in getAllTransactions()) {
      set.add(t['wallet'] as String);
    }
    return set.toList()..sort();
  }

  // ═══════════════════════════════════════════════════════════
  // 🐱 PET SYSTEM
  // ═══════════════════════════════════════════════════════════

  /// XP yang dibutuhkan untuk naik level (formula: 100 * level)
  static int getXpForNextLevel() {
    final level = getPetLevel();
    return 100 * level;
  }

  /// Progress XP (0.0 - 1.0)
  static double getXpProgress() {
    final xp = getPetXp();
    final level = getPetLevel();
    final currentLevelStartXp = 100 * (level - 1) * level ~/ 2;
    final nextLevelXp = 100 * level * (level + 1) ~/ 2;
    final progress =
        (xp - currentLevelStartXp) / (nextLevelXp - currentLevelStartXp);
    return progress.clamp(0.0, 1.0);
  }

  /// XP remaining untuk naik level
  static int getXpRemaining() {
    final xp = getPetXp();
    final level = getPetLevel();
    final nextLevelXp = 100 * level * (level + 1) ~/ 2;
    return nextLevelXp - xp;
  }

  /// Set nama pet
  static Future<void> setPetName(String name) async {
    await pet.put('name', name);
  }

  /// Level up manual (untuk testing)
  static Future<void> debugLevelUp() async {
    await pet.put('level', getPetLevel() + 1);
  }

  /// Beri makan pet
  static Future<void> feedPet() async {
    final hunger = (pet.get('hunger') ?? 100) as int;
    final newHunger = (hunger + 20).clamp(0, 100);
    await pet.put('hunger', newHunger);
    await addXp(5);
  }

  /// Reset pet (untuk testing)
  static Future<void> resetPet() async {
    await pet.put('level', 1);
    await pet.put('xp', 0);
    await pet.put('streak', 0);
    await pet.put('hunger', 100);
    await pet.put('name', 'Mochi');
  }

  // ═══════════════════════════════════════════════════════════
  // 🏆 ACHIEVEMENT SYSTEM
  // ═══════════════════════════════════════════════════════════

  /// Cek achievement mana yang unlocked
  static Set<String> getUnlockedAchievements() {
    final unlocked =
        settings.get('unlocked_achievements', defaultValue: <String>[]) as List;
    return unlocked.map((e) => e.toString()).toSet();
  }

  /// Unlock achievement
  static Future<bool> unlockAchievement(String id) async {
    final current = getUnlockedAchievements();
    if (current.contains(id)) return false;

    current.add(id);
    await settings.put('unlocked_achievements', current.toList());
    return true;
  }

  /// Statistik untuk cek achievement
  static Map<String, dynamic> getStats() {
    final all = getAllTransactions();
    final income = getTotalIncome();
    final expense = getTotalExpense();
    final byCategory = getExpenseByCategory();

    // Kategori paling sering
    final catCount = <String, int>{};
    for (final t in all) {
      final cat = t['category'] as String;
      catCount[cat] = (catCount[cat] ?? 0) + 1;
    }
    final topCategory = catCount.entries.isEmpty
        ? null
        : catCount.entries.reduce((a, b) => a.value > b.value ? a : b).key;

    return {
      'totalTransactions': all.length,
      'totalIncome': income,
      'totalExpense': expense,
      'balance': income - expense,
      'byCategory': byCategory,
      'topCategory': topCategory,
      'streak': getStreak(),
      'petLevel': getPetLevel(),
      'petXp': getPetXp(),
    };
  }

  // ═══════════════════════════════════════════════════════════
  // 📊 CHART DATA
  // ═══════════════════════════════════════════════════════════

  /// Data pengeluaran 7 hari terakhir
  static List<Map<String, dynamic>> getLast7DaysExpense() {
    final result = <Map<String, dynamic>>[];
    final now = DateTime.now();

    for (int i = 6; i >= 0; i--) {
      final date =
          DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final nextDate = date.add(const Duration(days: 1));

      double total = 0;
      for (final t in getAllTransactions()) {
        final d = DateTime.parse(t['date']);
        if (d.isAfter(date) && d.isBefore(nextDate) && t['isIncome'] == false) {
          total += (t['amount'] as num).toDouble();
        }
      }

      result.add({
        'date': date,
        'label': _getDayLabel(date),
        'amount': total,
      });
    }

    return result;
  }

  static String _getDayLabel(DateTime date) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[date.weekday - 1];
  }

  // ═══════════════════════════════════════════════════════════
  // 🎓 ONBOARDING
  // ═══════════════════════════════════════════════════════════

  /// Cek apakah user sudah selesai onboarding
  static bool isOnboardingDone() {
    return settings.get('onboarding_done', defaultValue: false) as bool;
  }

  /// Tandai onboarding selesai
  static Future<void> setOnboardingDone() async {
    await settings.put('onboarding_done', true);
  }

  // ═══════════════════════════════════════════════════════════
  // 🎨 PREFERENSI TEMA
  // ═══════════════════════════════════════════════════════════

  /// Ambil tema aktif
  static String getThemeId() {
    return settings.get('theme_id', defaultValue: 'lavender_dream') as String;
  }

  /// Set tema
  static Future<void> setThemeId(String id) async {
    await settings.put('theme_id', id);
  }

  /// Ambil bahasa aktif
  static String getLanguage() {
    return settings.get('language', defaultValue: 'id') as String;
  }

  /// Set bahasa
  static Future<void> setLanguage(String lang) async {
    await settings.put('language', lang);
  }

  /// Ambil format angka (Rp / $)
  static String getCurrency() {
    return settings.get('currency', defaultValue: 'Rp') as String;
  }

  /// Set currency
  static Future<void> setCurrency(String curr) async {
    await settings.put('currency', curr);
  }

  /// Ambil font aktif
  static String getFont() {
    return settings.get('font', defaultValue: 'quicksand') as String;
  }

  /// Set font
  static Future<void> setFont(String font) async {
    await settings.put('font', font);
  }
}
