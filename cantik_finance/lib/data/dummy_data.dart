import '../models/transaction.dart';

// ═══════════════════════════════════════════════════════════
// 📝 DATA DUMMY — untuk preview UI
// ═══════════════════════════════════════════════════════════
final List<Transaction> dummyTransactions = [
  Transaction(
    id: '1',
    title: 'Makan Siang',
    amount: 25000,
    category: 'Makanan',
    emoji: '🍔',
    date: DateTime.now().subtract(const Duration(hours: 2)),
    wallet: 'GoPay',
  ),
  Transaction(
    id: '2',
    title: 'Boba Brown Sugar',
    amount: 22000,
    category: 'Minuman',
    emoji: '🧋',
    date: DateTime.now().subtract(const Duration(hours: 5)),
    wallet: 'OVO',
  ),
  Transaction(
    id: '3',
    title: 'Gojek ke Kantor',
    amount: 18000,
    category: 'Transport',
    emoji: '🚗',
    date: DateTime.now().subtract(const Duration(hours: 8)),
    wallet: 'GoPay',
  ),
  Transaction(
    id: '4',
    title: 'Gaji Bulan Ini',
    amount: 5000000,
    category: 'Gaji',
    emoji: '💰',
    date: DateTime.now().subtract(const Duration(days: 1)),
    wallet: 'BCA',
    isIncome: true,
  ),
  Transaction(
    id: '5',
    title: 'Skincare',
    amount: 185000,
    category: 'Beauty',
    emoji: '💄',
    date: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
    wallet: 'BCA',
  ),
  Transaction(
    id: '6',
    title: 'Kopi Kenangan',
    amount: 22000,
    category: 'Minuman',
    emoji: '🧋',
    date: DateTime.now().subtract(const Duration(days: 2)),
    wallet: 'Dana',
  ),
  Transaction(
    id: '7',
    title: 'Makan Malam',
    amount: 45000,
    category: 'Makanan',
    emoji: '🍔',
    date: DateTime.now().subtract(const Duration(days: 2, hours: 5)),
    wallet: 'Cash',
  ),
];

// Total pemasukan
double get totalIncome => dummyTransactions
    .where((t) => t.isIncome)
    .fold(0, (sum, t) => sum + t.amount);

// Total pengeluaran
double get totalExpense => dummyTransactions
    .where((t) => !t.isIncome)
    .fold(0, (sum, t) => sum + t.amount);

// Saldo
double get balance => totalIncome - totalExpense;
