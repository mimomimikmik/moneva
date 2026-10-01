import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

class AddScreen extends StatefulWidget {
  final VoidCallback? onSaved;
  final Map<String, dynamic>? existingTransaction; // ⬅️ BARU untuk edit

  const AddScreen({
    super.key,
    this.onSaved,
    this.existingTransaction,
  });

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();

  bool _isIncome = false;
  String? _selectedCategory;
  String? _selectedEmoji;
  String? _selectedWallet = 'Cash';
  DateTime _selectedDate = DateTime.now();

  bool get _isEditMode => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final t = widget.existingTransaction!;
      _amountController.text = (t['amount'] as num).toInt().toString();
      _titleController.text = t['title'] ?? '';
      _isIncome = t['isIncome'] ?? false;
      _selectedCategory = t['category'];
      _selectedEmoji = t['emoji'];
      _selectedWallet = t['wallet'] ?? 'Cash';
      _selectedDate = DateTime.parse(t['date']);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _isIncome ? Categories.income : Categories.expense;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(_isEditMode ? '✏️ Edit Transaksi' : 'Catat Transaksi'),
        backgroundColor: AppColors.bg,
        leading: _isEditMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.bgSoft,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                      child: _buildToggleBtn('Pengeluaran', !_isIncome, false)),
                  Expanded(
                      child: _buildToggleBtn('Pemasukan', _isIncome, true)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Tanggal
            Text('Tanggal', style: AppTextStyles.bodyBold),
            const SizedBox(height: 8),
            _buildDateSelector(context),
            const SizedBox(height: 20),

            // Nominal
            Text('Nominal', style: AppTextStyles.bodyBold),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Text('Rp',
                      style:
                          AppTextStyles.heading2.copyWith(color: Colors.white)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: AppTextStyles.heading2.copyWith(
                        color: Colors.white,
                        fontSize: 28,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: '0',
                        hintStyle: AppTextStyles.heading2.copyWith(
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Keterangan
            Text('Keterangan', style: AppTextStyles.bodyBold),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                hintText: 'Makan siang, boba, dll',
                filled: true,
                fillColor: AppColors.bgCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Kategori
            Text('Kategori', style: AppTextStyles.bodyBold),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  categories.map((cat) => _buildCategoryChip(cat)).toList(),
            ),
            const SizedBox(height: 24),

            // Wallet
            Text('Dompet', style: AppTextStyles.bodyBold),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children:
                  Categories.wallets.map((w) => _buildWalletChip(w)).toList(),
            ),
            const SizedBox(height: 32),

            // Save
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _simpanTransaksi,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                ),
                child: Text(
                  _isEditMode ? 'Update Transaksi 🔄' : 'Simpan Transaksi 💾',
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDateSelector(BuildContext context) {
    final today = DateTime.now();
    final isToday = _isSameDay(_selectedDate, today);
    final isYesterday =
        _isSameDay(_selectedDate, today.subtract(const Duration(days: 1)));
    final isTomorrow =
        _isSameDay(_selectedDate, today.add(const Duration(days: 1)));
    final isPast =
        _selectedDate.isBefore(DateTime(today.year, today.month, today.day));
    final isFuture = _selectedDate
        .isAfter(DateTime(today.year, today.month, today.day, 23, 59, 59));

    String label;
    Color bgColor;
    Color textColor;
    IconData icon;

    if (isToday) {
      label =
          'Hari Ini, ${DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate)}';
      bgColor = AppColors.primaryLight;
      textColor = AppColors.primaryDark;
      icon = Icons.today;
    } else if (isYesterday) {
      label =
          'Kemarin, ${DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate)}';
      bgColor = AppColors.warning.withOpacity(0.2);
      textColor = const Color(0xFFB8860B);
      icon = Icons.history;
    } else if (isTomorrow) {
      label =
          'Besok, ${DateFormat('d MMM yyyy', 'id_ID').format(_selectedDate)}';
      bgColor = AppColors.mint.withOpacity(0.3);
      textColor = const Color(0xFF2E7D5B);
      icon = Icons.schedule;
    } else if (isPast) {
      label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(_selectedDate);
      bgColor = AppColors.warning.withOpacity(0.2);
      textColor = const Color(0xFFB8860B);
      icon = Icons.history;
    } else {
      label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(_selectedDate);
      bgColor = AppColors.mint.withOpacity(0.3);
      textColor = const Color(0xFF2E7D5B);
      icon = Icons.event;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: _buildQuickDateBtn('Hari Ini', Icons.today, isToday,
                    () => setState(() => _selectedDate = DateTime.now()))),
            const SizedBox(width: 8),
            Expanded(
                child: _buildQuickDateBtn(
                    'Kemarin',
                    Icons.history,
                    isYesterday,
                    () => setState(() => _selectedDate =
                        DateTime.now().subtract(const Duration(days: 1))))),
            const SizedBox(width: 8),
            Expanded(
                child: _buildQuickDateBtn(
                    'Besok',
                    Icons.schedule,
                    isTomorrow,
                    () => setState(() => _selectedDate =
                        DateTime.now().add(const Duration(days: 1))))),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => _pickDate(context),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: textColor.withOpacity(0.3), width: 1.5),
            ),
            child: Row(
              children: [
                Icon(icon, color: textColor, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label,
                          style: AppTextStyles.bodyBold
                              .copyWith(color: textColor)),
                      const SizedBox(height: 2),
                      Text('Tap untuk ganti tanggal',
                          style: AppTextStyles.caption
                              .copyWith(color: textColor.withOpacity(0.7))),
                    ],
                  ),
                ),
                Icon(Icons.edit_calendar, color: textColor, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickDateBtn(
      String label, IconData icon, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.primaryDark : AppColors.primaryLight,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                color: active ? Colors.white : AppColors.primaryDark, size: 20),
            const SizedBox(height: 4),
            Text(label,
                style: AppTextStyles.caption.copyWith(
                  color: active ? Colors.white : AppColors.textDark,
                  fontWeight: FontWeight.w700,
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      locale: const Locale('id', 'ID'),
    );

    if (picked != null) {
      final now = DateTime.now();
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          now.hour,
          now.minute,
          now.second,
        );
      });
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Widget _buildToggleBtn(String label, bool active, bool isIncome) {
    return GestureDetector(
      onTap: () => setState(() {
        _isIncome = isIncome;
        _selectedCategory = null;
        _selectedEmoji = null;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyBold.copyWith(
              color: active ? Colors.white : AppColors.textMedium,
            )),
      ),
    );
  }

  Widget _buildCategoryChip(Map<String, dynamic> cat) {
    final selected = _selectedCategory == cat['name'];
    return GestureDetector(
      onTap: () => setState(() {
        _selectedCategory = cat['name'];
        _selectedEmoji = cat['emoji'];
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.primaryLight,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(cat['emoji'], style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 8),
            Text(cat['name'],
                style: AppTextStyles.bodyBold.copyWith(
                  color: selected ? Colors.white : AppColors.textDark,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletChip(Map<String, dynamic> w) {
    final selected = _selectedWallet == w['name'];
    return GestureDetector(
      onTap: () => setState(() => _selectedWallet = w['name']),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.bgSoft,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(w['emoji'], style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 6),
            Text(w['name'],
                style: AppTextStyles.body.copyWith(
                  color: selected ? Colors.white : AppColors.textDark,
                )),
          ],
        ),
      ),
    );
  }

  Future<void> _simpanTransaksi() async {
    final amountText = _amountController.text.trim();
    final title = _titleController.text.trim();

    if (amountText.isEmpty || double.tryParse(amountText) == null) {
      _showSnackbar('⚠️ Nominal harus diisi dengan angka', AppColors.danger);
      return;
    }
    if (title.isEmpty) {
      _showSnackbar('⚠️ Keterangan harus diisi', AppColors.danger);
      return;
    }
    if (_selectedCategory == null) {
      _showSnackbar('⚠️ Pilih kategori dulu', AppColors.danger);
      return;
    }

    // Konfirmasi kalau bukan hari ini (hanya untuk mode tambah baru)
    if (!_isEditMode) {
      final today = DateTime.now();
      final isToday = _isSameDay(_selectedDate, today);

      if (!isToday) {
        final konfirmasi = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(_selectedDate.isBefore(today)
                ? '⏪ Catat Backdate?'
                : '⏩ Catat Masa Depan?'),
            content: Text(
              'Kamu akan mencatat transaksi untuk tanggal:\n\n'
              '📅 ${DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(_selectedDate)}\n\n'
              'Lanjut?',
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Batal')),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary),
                child: const Text('Ya, Lanjut'),
              ),
            ],
          ),
        );
        if (konfirmasi != true) return;
      }
    }

    try {
      if (_isEditMode) {
        // Mode edit — update existing
        await DatabaseService.updateTransaction(
          widget.existingTransaction!['id'],
          {
            'title': title,
            'amount': double.parse(amountText),
            'category': _selectedCategory,
            'emoji': _selectedEmoji,
            'wallet': _selectedWallet,
            'isIncome': _isIncome,
            'date': _selectedDate.toIso8601String(),
          },
        );
        _showSnackbar('✅ Transaksi diupdate!', AppColors.success);
        if (mounted) Navigator.pop(context, true);
      } else {
        // Mode tambah baru
        await DatabaseService.addTransaction({
          'title': title,
          'amount': double.parse(amountText),
          'category': _selectedCategory,
          'emoji': _selectedEmoji,
          'wallet': _selectedWallet,
          'isIncome': _isIncome,
          'date': _selectedDate,
        });
        await DatabaseService.updateStreak();
        _showSnackbar('✅ Transaksi tersimpan!', AppColors.success);

        _amountController.clear();
        _titleController.clear();
        setState(() {
          _selectedCategory = null;
          _selectedEmoji = null;
          _selectedDate = DateTime.now();
        });

        widget.onSaved?.call();
      }
    } catch (e) {
      _showSnackbar('❌ Gagal simpan: $e', AppColors.danger);
    }
  }

  void _showSnackbar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
