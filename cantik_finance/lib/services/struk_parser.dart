import 'package:intl/intl.dart';

// ═══════════════════════════════════════════════════════════
// 📸 STRUK PARSER — Extract data dari teks struk
// ═══════════════════════════════════════════════════════════
class StrukParserResult {
  final double? amount;
  final DateTime? date;
  final String? merchant;
  final String? category;
  final String? emoji;
  final List<String> items;
  final String rawText;

  StrukParserResult({
    this.amount,
    this.date,
    this.merchant,
    this.category,
    this.emoji,
    this.items = const [],
    required this.rawText,
  });

  bool get isComplete => amount != null;
}

class StrukParser {
  static StrukParserResult parse(String rawText) {
    final lines = rawText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    return StrukParserResult(
      amount: _parseTotal(lines),
      date: _parseDate(rawText),
      merchant: _parseMerchant(lines),
      category: _guessCategory(rawText),
      emoji: _emojiForCategory(_guessCategory(rawText) ?? ''),
      items: _parseItems(lines),
      rawText: rawText,
    );
  }

  // ═══ PARSE TOTAL ═══
  static double? _parseTotal(List<String> lines) {
    // Prioritas 1: Cari baris dengan "TOTAL", "JUMLAH", "GRAND TOTAL"
    final totalKeywords = [
      'grand total',
      'total',
      'jumlah',
      'subtotal',
      'bayar'
    ];

    for (final keyword in totalKeywords) {
      for (int i = 0; i < lines.length; i++) {
        final line = lines[i].toLowerCase();
        if (line.contains(keyword)) {
          // Cari angka di baris yang sama
          final amounts = _extractAmounts(lines[i]);
          if (amounts.isNotEmpty) {
            return amounts.last; // Ambil paling kanan
          }

          // Cari angka di baris berikutnya
          if (i + 1 < lines.length) {
            final nextAmounts = _extractAmounts(lines[i + 1]);
            if (nextAmounts.isNotEmpty) {
              return nextAmounts.last;
            }
          }
        }
      }
    }

    // Prioritas 2: Angka terbesar di struk
    final allAmounts = <double>[];
    for (final line in lines) {
      allAmounts.addAll(_extractAmounts(line));
    }

    if (allAmounts.isEmpty) return null;

    // Filter angka > 1000 (biasanya total)
    final bigAmounts = allAmounts.where((a) => a >= 1000).toList();
    if (bigAmounts.isEmpty) return null;

    // Ambil yang paling sering muncul atau yang terbesar
    bigAmounts.sort((a, b) => b.compareTo(a));
    return bigAmounts.first;
  }

  // ═══ EXTRACT AMOUNT ═══
  static List<double> _extractAmounts(String text) {
    final amounts = <double>[];

    // Pattern: "14,000" atau "14.000" atau "14000" atau "Rp 14.000"
    final pattern = RegExp(r'(?:Rp\.?\s*)?(\d{1,3}(?:[.,]\d{3})+|\d{3,})');

    for (final match in pattern.allMatches(text)) {
      String numStr = match.group(1)!;
      numStr = numStr.replaceAll('.', '').replaceAll(',', '');

      // Skip kalau angka terlalu kecil (kemungkinan jumlah item, bukan total)
      // atau terlalu besar (> 1 M)
      final num = double.tryParse(numStr);
      if (num != null && num >= 100 && num <= 1000000000) {
        amounts.add(num);
      }
    }

    return amounts;
  }

  // ═══ PARSE TANGGAL ═══
  static DateTime? _parseDate(String text) {
    // Pattern 1: "06/09/2026" (dd/mm/yyyy)
    final pattern1 = RegExp(r'(\d{2})[/\-](\d{2})[/\-](\d{4})');
    final match1 = pattern1.firstMatch(text);
    if (match1 != null) {
      final day = int.parse(match1.group(1)!);
      final month = int.parse(match1.group(2)!);
      final year = int.parse(match1.group(3)!);

      // Coba parse dengan urutan yang wajar
      try {
        // Asumsi dd/mm/yyyy (format Indonesia)
        if (day <= 31 && month <= 12) {
          return DateTime(year, month, day);
        }
      } catch (_) {}
    }

    // Pattern 2: "06-09-2026"
    final pattern2 = RegExp(r'(\d{2})[.\-](\d{2})[.\-](\d{4})');
    final match2 = pattern2.firstMatch(text);
    if (match2 != null) {
      try {
        return DateTime(
          int.parse(match2.group(3)!),
          int.parse(match2.group(2)!),
          int.parse(match2.group(1)!),
        );
      } catch (_) {}
    }

    return null;
  }

  // ═══ PARSE MERCHANT ═══
  static String? _parseMerchant(List<String> lines) {
    // Biasanya 1-3 baris pertama adalah nama toko
    if (lines.isEmpty) return null;

    // Cari baris yang bukan angka & bukan "struk", "nota", dll
    const skipWords = [
      'struk',
      'nota',
      'invoice',
      'receipt',
      'kasir',
      'tanggal',
      'date',
      'time',
      'no.',
      'nomor',
      'telp',
      'phone',
    ];

    for (int i = 0; i < lines.length && i < 3; i++) {
      final line = lines[i].toLowerCase();

      // Skip kalau baris cuma angka
      if (RegExp(r'^\d+$').hasMatch(line)) continue;

      // Skip kalau baris sangat pendek
      if (line.length < 3) continue;

      // Skip kalau ada skip word
      final hasSkipWord = skipWords.any((w) => line.contains(w));
      if (hasSkipWord) continue;

      // Kalau baris uppercase & panjang > 3, kemungkinan nama toko
      if (lines[i] == lines[i].toUpperCase() && lines[i].length > 3) {
        return _titleCase(lines[i]);
      }
    }

    // Fallback: baris pertama
    return _titleCase(lines.first);
  }

  // ═══ PARSE ITEMS ═══
  static List<String> _parseItems(List<String> lines) {
    final items = <String>[];
    bool inItemSection = false;

    for (final line in lines) {
      final lower = line.toLowerCase();

      // Start section item setelah header
      if (lower.contains('total') || lower.contains('bayar')) {
        inItemSection = false;
        continue;
      }

      // Deteksi baris item (biasanya ada jumlah + nominal)
      if (RegExp(r'\d+[xX]|\d{3,}').hasMatch(line) &&
          !lower.contains('subtotal') &&
          !lower.contains('diskon') &&
          !lower.contains('pajak') &&
          line.length > 5) {
        inItemSection = true;
        items.add(line);
      }
    }

    return items;
  }

  // ═══ GUESS CATEGORY ═══
  static String? _guessCategory(String text) {
    final lower = text.toLowerCase();

    const categoryKeywords = {
      'Makanan': [
        'makanan',
        'mie',
        'indomie',
        'nasi',
        'ayam',
        'roti',
        'snack',
        'bakpao',
        'kemiri',
        'kopi',
        'teh',
        'minuman'
      ],
      'Minuman': ['minuman', 'kopi', 'teh', 'jus', 'susu', 'air', 'boba'],
      'Kesehatan': ['apotek', 'obat', 'vitamin', 'farmasi', 'kimia', 'farma'],
      'Belanja': [
        'indomaret',
        'alfamart',
        'supermarket',
        'minimarket',
        'mart',
        'toko',
        'grocery'
      ],
      'Transport': ['pertamina', 'shell', 'spbu', 'bensin', 'parkir', 'tol'],
      'Pulsa': [
        'telkomsel',
        'indosat',
        'xl',
        'tri',
        'smartfren',
        'pulsa',
        'kuota'
      ],
      'Beauty': [
        'wardah',
        'somethinc',
        'skincare',
        'cosmetic',
        'beauty',
        'salon'
      ],
      'Hiburan': ['bioskop', 'cinema', 'netflix', 'game', 'spotify'],
    };

    for (final entry in categoryKeywords.entries) {
      for (final keyword in entry.value) {
        if (lower.contains(keyword)) {
          return entry.key;
        }
      }
    }

    return null;
  }

  // ═══ HELPERS ═══
  static String _titleCase(String text) {
    return text.split(' ').map((word) {
      if (word.isEmpty) return word;
      return word[0].toUpperCase() + word.substring(1).toLowerCase();
    }).join(' ');
  }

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
    };
    return map[name] ?? '📦';
  }

  static String formatAmount(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }
}
