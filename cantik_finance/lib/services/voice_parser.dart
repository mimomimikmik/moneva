import 'package:intl/intl.dart';

// ═══════════════════════════════════════════════════════════
// 🎤 VOICE PARSER — Parse teks Indonesia jadi transaksi
// ═══════════════════════════════════════════════════════════
class VoiceParserResult {
  final double? amount;
  final String? category;
  final String? emoji;
  final String? wallet;
  final bool? isIncome;
  final String cleanedTitle;
  final String rawText;

  VoiceParserResult({
    this.amount,
    this.category,
    this.emoji,
    this.wallet,
    this.isIncome,
    required this.cleanedTitle,
    required this.rawText,
  });

  bool get isComplete => amount != null && category != null;
}

class VoiceParser {
  // ═══════════════════════════════════════════════════════════
  // 🏷️ KAMUS KATA KUNCI → KATEGORI
  // ═══════════════════════════════════════════════════════════
  static const Map<String, List<String>> categoryKeywords = {
    'Makanan': [
      'makan',
      'makanan',
      'nasi',
      'ayam',
      'sate',
      'bakso',
      'mie',
      'sushi',
      'burger',
      'pizza',
      'kfc',
      'mcd',
      'restoran',
      'resto',
      'cafe',
      'kafe',
      'sarapan',
      'lunch',
      'dinner',
      'snack',
      'jajan',
      'jajanan',
      'padang',
      'warteg',
      'pecel',
      'gado',
      'seafood',
      'ikan',
    ],
    'Minuman': [
      'minum',
      'minuman',
      'kopi',
      'boba',
      'teh',
      'jus',
      'susu',
      'starbucks',
      'kenangan',
      'janji',
      'chatime',
      'xing',
      'es',
      'smoothie',
      'matcha',
      'latte',
      'cappuccino',
      'americano',
    ],
    'Transport': [
      'transport',
      'gojek',
      'grab',
      'ojek',
      'ojol',
      'taksi',
      'taxi',
      'bus',
      'kereta',
      'mrt',
      'lrt',
      'krl',
      'transjakarta',
      'bensin',
      'pertalite',
      'pertamax',
      'parkir',
      'tol',
      'tiket',
    ],
    'Belanja': [
      'belanja',
      'shopping',
      'baju',
      'celana',
      'sepatu',
      'tas',
      'shopee',
      'tokopedia',
      'lazada',
      'mall',
      'indomaret',
      'alfamart',
      'beli',
    ],
    'Beauty': [
      'beauty',
      'skincare',
      'makeup',
      'lipstik',
      'shampo',
      'sabun',
      'salon',
      'spa',
      'perawatan',
      'wardah',
      'somethinc',
      'korean',
    ],
    'Kesehatan': [
      'kesehatan',
      'obat',
      'dokter',
      'rumah sakit',
      'rs',
      'klinik',
      'periksa',
      'vitamin',
      'apotek',
      'apotik',
      'dentist',
      'gigi',
      'cek',
      'medical',
      'bpjs',
    ],
    'Hiburan': [
      'hiburan',
      'nonton',
      'bioskop',
      'film',
      'netflix',
      'spotify',
      'game',
      'gaming',
      'konser',
      'wisata',
      'liburan',
      'main',
      'karaoke',
    ],
    'Pendidikan': [
      'pendidikan',
      'buku',
      'kursus',
      'sekolah',
      'kampus',
      'kuliah',
      'les',
      'seminar',
      'workshop',
      'udemy',
      'coursera',
    ],
    'Rumah': [
      'rumah',
      'sewa',
      'kos',
      'kontrakan',
      'bayar rumah',
      'perbaikan',
      'furniture',
      'kasur',
      'lemari',
      'cuci',
      'laundry',
    ],
    'Tagihan': [
      'tagihan',
      'bayar',
      'iuran',
      'spp',
      'asuransi',
    ],
    'Listrik': [
      'listrik',
      'token',
      'pln',
      'pln prabayar',
    ],
    'Pulsa': [
      'pulsa',
      'kuota',
      'internet',
      'data',
      'telkomsel',
      'indosat',
      'xl',
      'tri',
      'smartfren',
      'byu',
    ],
    'Gaji': [
      'gaji',
      'payroll',
      'salary',
      'upah',
      'honor',
    ],
    'Bonus': [
      'bonus',
      'thr',
      'insentif',
      'komisi',
    ],
    'Investasi': [
      'investasi',
      'saham',
      'reksadana',
      'deposito',
      'crypto',
    ],
    'Hadiah': [
      'hadiah',
      'kado',
      'menang',
      'undian',
      'giveaway',
    ],
  };

  // ═══════════════════════════════════════════════════════════
  // 💙 KAMUS WALLET
  // ═══════════════════════════════════════════════════════════
  static const Map<String, List<String>> walletKeywords = {
    'Cash': ['cash', 'tunai', 'uang fisik', 'duit cash'],
    'BCA': ['bca', 'bank bca'],
    'GoPay': ['gopay', 'go pay', 'go-pay'],
    'OVO': ['ovo'],
    'Dana': ['dana'],
    'ShopeePay': ['shopeepay', 'shopee pay', 'spay'],
  };

  // ═══════════════════════════════════════════════════════════
  // 💰 KAMUS SATUAN ANGKA
  // ═══════════════════════════════════════════════════════════
  static const Map<String, double> unitMultipliers = {
    'ribu': 1000,
    'rb': 1000,
    'k': 1000,
    'juta': 1000000,
    'jt': 1000000,
    'm': 1000000,
    'miliar': 1000000000,
    'milyar': 1000000000,
  };

  // ═══════════════════════════════════════════════════════════
  // 📝 KATA KERJA PEMASUKAN
  // ═══════════════════════════════════════════════════════════
  static const List<String> incomeKeywords = [
    'terima',
    'dapat',
    'gaji',
    'dapat gaji',
    'cuan',
    'profit',
    'untung',
    'dikasih',
    'diberi',
    'bonus',
    'menang',
    'masuk',
  ];

  // ═══════════════════════════════════════════════════════════
  // 🎯 MAIN PARSER
  // ═══════════════════════════════════════════════════════════
  static VoiceParserResult parse(String text) {
    final lower = text.toLowerCase().trim();

    // Parse nominal
    final amount = _parseAmount(lower);

    // Deteksi pemasukan / pengeluaran
    final isIncome = _detectIncome(lower);

    // Deteksi kategori
    final categoryMatch = _detectCategory(lower);

    // Deteksi wallet
    final wallet = _detectWallet(lower);

    return VoiceParserResult(
      amount: amount,
      category: categoryMatch?['category'],
      emoji: categoryMatch?['emoji'],
      wallet: wallet,
      isIncome: isIncome,
      cleanedTitle: _cleanTitle(text),
      rawText: text,
    );
  }

  // ═══════════════════════════════════════════════════════════
  // 💰 PARSE NOMINAL
  // ═══════════════════════════════════════════════════════════
  static double? _parseAmount(String text) {
    // Normalisasi kata angka
    String normalized = text;
    normalized = normalized.replaceAll(' ribu', 'k');
    normalized = normalized.replaceAll(' rb', 'k');
    normalized = normalized.replaceAll(' juta', 'jt');
    normalized = normalized.replaceAll(' milyar', 'm');
    normalized = normalized.replaceAll(' miliar', 'm');

    // Pattern 1: "25000", "25.000", "25,000"
    final match1 =
        RegExp(r'(\d{1,3}(?:[.,]\d{3})+|\d+)').firstMatch(normalized);
    if (match1 != null) {
      String numStr = match1.group(1)!;

      // Cek apakah ada satuan setelahnya
      final after = normalized.substring(match1.end);
      double? multiplier;
      for (final entry in unitMultipliers.entries) {
        if (after.trimLeft().startsWith(entry.key)) {
          multiplier = entry.value;
          break;
        }
      }

      // Bersihkan: hilangkan titik/koma
      numStr = numStr.replaceAll('.', '').replaceAll(',', '');
      final num = double.tryParse(numStr);
      if (num != null) {
        return num * (multiplier ?? 1);
      }
    }

    // Pattern 2: "25k" atau "25jt"
    final match2 = RegExp(r'(\d+)\s*(k|rb|jt|juta|m|miliar|milyar)\b')
        .firstMatch(normalized);
    if (match2 != null) {
      final num = double.tryParse(match2.group(1)!);
      final unit = match2.group(2)!;
      if (num != null && unitMultipliers.containsKey(unit)) {
        return num * unitMultipliers[unit]!;
      }
    }

    return null;
  }

  // ═══════════════════════════════════════════════════════════
  // 💚 DETEKSI PEMASUKAN
  // ═══════════════════════════════════════════════════════════
  static bool? _detectIncome(String text) {
    final incomeCount = incomeKeywords.where((k) => text.contains(k)).length;

    // Kalau ada kata "gaji", "bonus", "menang", pasti pemasukan
    if (text.contains('gaji') ||
        text.contains('payroll') ||
        text.contains('bonus') ||
        text.contains('menang') ||
        text.contains('dapat') ||
        text.contains('terima')) {
      return true;
    }

    // Kalau ada kata "beli", "bayar", "belanja", pasti pengeluaran
    if (text.contains('beli') ||
        text.contains('bayar') ||
        text.contains('belanja') ||
        text.contains('jajan')) {
      return false;
    }

    return incomeCount > 0 ? true : null;
  }

  // ═══════════════════════════════════════════════════════════
  // 🏷️ DETEKSI KATEGORI
  // ═══════════════════════════════════════════════════════════
  static Map<String, String>? _detectCategory(String text) {
    // Prioritas: kata kunci yang paling spesifik dulu
    final priorityOrder = [
      'Listrik',
      'Pulsa',
      'Kesehatan',
      'Transport',
      'Beauty',
      'Hiburan',
      'Pendidikan',
      'Tagihan',
      'Rumah',
      'Gaji',
      'Bonus',
      'Investasi',
      'Hadiah',
      'Makanan',
      'Minuman',
      'Belanja',
    ];

    for (final category in priorityOrder) {
      final keywords = categoryKeywords[category] ?? [];
      for (final keyword in keywords) {
        if (text.contains(keyword)) {
          return {
            'category': category,
            'emoji': _emojiForCategory(category),
          };
        }
      }
    }

    return null;
  }

  // ═══════════════════════════════════════════════════════════
  // 💙 DETEKSI WALLET
  // ═══════════════════════════════════════════════════════════
  static String? _detectWallet(String text) {
    for (final entry in walletKeywords.entries) {
      for (final keyword in entry.value) {
        if (text.contains(keyword)) {
          return entry.key;
        }
      }
    }
    return null;
  }

  // ═══════════════════════════════════════════════════════════
  // ✏️ CLEAN TITLE
  // ═══════════════════════════════════════════════════════════
  static String _cleanTitle(String text) {
    // Capitalize first letter
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  // ═══════════════════════════════════════════════════════════
  // 🎨 EMOJI HELPER
  // ═══════════════════════════════════════════════════════════
  static String _emojiForCategory(String name) {
    const map = {
      'Makanan': '🍔',
      'Minuman': '🧋',
      'Transport': '🚗',
      'Belanja': '🛍️',
      'Beauty': '💄',
      'Kesehatan': '💊',
      'Hiburan': '🎬',
      'Pendidikan': '📚',
      'Rumah': '🏠',
      'Tagihan': '🧾',
      'Listrik': '⚡',
      'Pulsa': '📱',
      'Lainnya': '📦',
      'Gaji': '💰',
      'Bonus': '🎁',
      'Investasi': '📈',
      'Hadiah': '💝',
    };
    return map[name] ?? '📦';
  }

  // ═══════════════════════════════════════════════════════════
  // 📊 FORMAT ANGKA UNTUK DISPLAY
  // ═══════════════════════════════════════════════════════════
  static String formatAmount(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }
}
