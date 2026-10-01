import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import 'add_screen.dart';

class TransactionDetailSheet extends StatelessWidget {
  final Map<String, dynamic> transaction;
  final VoidCallback? onChanged;

  const TransactionDetailSheet({
    super.key,
    required this.transaction,
    this.onChanged,
  });

  static Future<void> show(
    BuildContext context,
    Map<String, dynamic> transaction, {
    VoidCallback? onChanged,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => TransactionDetailSheet(
        transaction: transaction,
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final isIncome = transaction['isIncome'] as bool;
    final date = DateTime.parse(transaction['date']);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.bgSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  transaction['emoji'] ?? '📦',
                  style: const TextStyle(fontSize: 32),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction['title'],
                      style: AppTextStyles.heading3,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      transaction['category'] ?? '',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Amount
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isIncome
                  ? AppColors.mint.withOpacity(0.2)
                  : AppColors.coral.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isIncome ? '💚 Pemasukan' : '❤️ Pengeluaran',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 8),
                Text(
                  '${isIncome ? '+' : '-'}${formatter.format(transaction['amount'])}',
                  style: AppTextStyles.money.copyWith(
                    color: isIncome ? AppColors.success : AppColors.coral,
                    fontSize: 28,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Details
          _buildDetailRow('📅 Tanggal',
              DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date)),
          _buildDetailRow('🕐 Waktu', DateFormat('HH:mm').format(date)),
          _buildDetailRow('🏦 Wallet', transaction['wallet'] ?? '-'),
          _buildDetailRow('🏷️ Kategori', transaction['category'] ?? '-'),

          const SizedBox(height: 24),

          // Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _handleHapus(context),
                  icon:
                      const Icon(Icons.delete_outline, color: AppColors.danger),
                  label: const Text(
                    'Hapus',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: AppColors.danger.withOpacity(0.5)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _handleEdit(context),
                  icon: const Icon(Icons.edit, color: Colors.white),
                  label: const Text('Edit'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: AppTextStyles.body),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyBold,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleHapus(BuildContext context) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🗑️ Hapus Transaksi?'),
        content: Text(
          '"${transaction['title']}" akan dihapus permanen.\n\nData yang dihapus tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && context.mounted) {
      await DatabaseService.deleteTransaction(transaction['id']);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Transaksi dihapus'),
            backgroundColor: AppColors.success,
          ),
        );
        onChanged?.call();
      }
    }
  }

  Future<void> _handleEdit(BuildContext context) async {
    Navigator.pop(context);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddScreen(existingTransaction: transaction),
      ),
    );
    onChanged?.call();
  }
}
