// ═══════════════════════════════════════════════════════════
// 🍓 CUTE ICONS — Ikon hand-drawn untuk kategori & UI
// ═══════════════════════════════════════════════════════════
class CuteIcons {
  // 🏷️ Kategori pengeluaran
  static const Map<String, String> expense = {
    'Makanan': '🍓', // strawberry = makanan manis
    'Minuman': '🥤', // cup drink
    'Transport': '🚲', // sepeda (bukan mobil, lebih lucu)
    'Belanja': '🛍️', // shopping bag
    'Beauty': '🌸', // bunga sakura
    'Kesehatan': '🍎', // apel = sehat
    'Hiburan': '🎮', // game controller
    'Pendidikan': '📚', // buku
    'Rumah': '🏡', // rumah
    'Tagihan': '📮', // kotak surat
    'Listrik': '💡', // lampu
    'Pulsa': '📱', // HP
    'Lainnya': '🍇', // anggur = misc
  };

  // 🏷️ Kategori pemasukan
  static const Map<String, String> income = {
    'Gaji': '💰', // money bag
    'Bonus': '🎁', // gift
    'Investasi': '🌱', // tunas = tumbuh
    'Hadiah': '💝', // heart gift
    'Lainnya': '🍀', // clover = rejeki
  };

  // 🏦 Wallet
  static const Map<String, String> wallets = {
    'Cash': '💵',
    'BCA': '🏦',
    'GoPay': '💚', // hijau = gopay
    'OVO': '💜', // ungu = ovo
    'Dana': '💙', // biru = dana
    'ShopeePay': '🧡', // oranye = shopee
  };

  // 🎨 UI umum
  static const String home = '🏡';
  static const String add = '➕';
  static const String stats = '📊';
  static const String profile = '🐱';
  static const String pet = '🐱';
  static const String achievement = '🏆';
  static const String settings = '⚙️';
  static const String search = '🔍';
  static const String filter = '🎨';
  static const String calendar = '📅';
  static const String money = '💵';
  static const String happy = '😊';
  static const String sad = '😢';
  static const String love = '💖';
  static const String star = '⭐';
  static const String fire = '🔥';
  static const String sparkle = '✨';

  // 🍎 Buah-buahan untuk dekorasi
  static const List<String> fruits = [
    '🍓',
    '🍎',
    '🍊',
    '🍋',
    '🍌',
    '🍉',
    '🍇',
    '🍒',
    '🍑',
    '🥝',
    '🍍',
    '🥭',
    '🍐',
    '🫐',
    '🥥',
    '🍈',
  ];

  // 🥕 Sayur-sayuran untuk dekorasi
  static const List<String> veggies = [
    '🥕',
    '🥬',
    '🥦',
    '🍅',
    '🌽',
    '🥒',
    '🫑',
    '🍆',
    '🧄',
    '🧅',
    '🥔',
    '🫛',
  ];

  // 🐱 Hewan lucu untuk pet
  static const List<String> pets = [
    '🐱',
    '🐶',
    '🐰',
    '🐹',
    '🐼',
    '🐨',
    '🦊',
    '🐸',
    '🐥',
    '🦄',
  ];

  // 🍩 Makanan manis untuk dekorasi
  static const List<String> sweets = [
    '🍩',
    '🍪',
    '🧁',
    '🍰',
    '🎂',
    '🍫',
    '🍬',
    '🍭',
    '🍮',
    '🍯',
  ];

  // Helper: ambil ikon kategori (pengeluaran atau pemasukan)
  static String forCategory(String name, {bool isIncome = false}) {
    if (isIncome) return income[name] ?? '🍀';
    return expense[name] ?? '🍇';
  }

  static String forWallet(String name) => wallets[name] ?? '💵';
}
