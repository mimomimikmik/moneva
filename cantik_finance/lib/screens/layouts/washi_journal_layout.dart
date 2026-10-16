import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/database_service.dart';
import '../../theme/color_themes.dart' hide AppColors;
import '../../widgets/transaction_tile.dart';
import '../transaction_detail_screen.dart';
import '../all_transactions_screen.dart';
import '../add_screen.dart';

class WashiJournalLayout extends StatelessWidget {
  const WashiJournalLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: DatabaseService.transactions.listenable(),
      builder: (context, _, __) {
        final balance = DatabaseService.getBalance();
        final income = DatabaseService.getTotalIncome();
        final expense = DatabaseService.getTotalExpense();
        final grouped = DatabaseService.groupByDate();
        final sortedDates = grouped.keys.toList()
          ..sort((a, b) => b.compareTo(a));

        final formatter = NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ═══ HEADER JOURNAL ═══
              _buildHeader(context),
              const SizedBox(height: 24),

              // ═══ KARTU SALDO dengan WASHI TAPE ═══
              _buildBalanceCard(balance, income, expense, formatter),
              const SizedBox(height: 20),

              // ═══ QUOTE CARD ═══
              _buildQuoteCard(),
              const SizedBox(height: 28),

              // ═══ TIMELINE ═══
              Row(
                children: [
                  Text('Timeline', style: AppTextStyles.heading2),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: AppColors.primaryLight,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (grouped.isEmpty)
                _buildEmptyState()
              else
                ...sortedDates.map((dateKey) => _buildTimelineGroup(
                      context,
                      dateKey,
                      grouped[dateKey]!,
                      formatter,
                    )),

              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  // ═══ HEADER ═══
  Widget _buildHeader(BuildContext context) {
    final now = DateTime.now();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('My Journal', style: AppTextStyles.heading1),
              const SizedBox(height: 4),
              Text(
                DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(now),
                style: AppTextStyles.caption.copyWith(
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddScreen()),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accent, width: 2),
            ),
            child: const Icon(
              Icons.add,
              color: AppColors.accentDark,
              size: 24,
            ),
          ),
        ),
      ],
    );
  }

  // ═══ KARTU SALDO ═══
  Widget _buildBalanceCard(
    double balance,
    double income,
    double expense,
    NumberFormat formatter,
  ) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.accent.withOpacity(0.4),
              width: 1.5,
              style: BorderStyle.solid,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saldo Kamu',
                style: AppTextStyles.caption.copyWith(
                  fontStyle: FontStyle.italic,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                formatter.format(balance),
                style: AppTextStyles.heading1.copyWith(fontSize: 32),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('💚', style: TextStyle(fontSize: 14)),
                            const SizedBox(width: 6),
                            Text('Masuk',
                                style: AppTextStyles.caption.copyWith(
                                  fontStyle: FontStyle.italic,
                                  fontSize: 12,
                                )),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatter.format(income),
                          style: AppTextStyles.bodyBold.copyWith(
                            color: AppColors.success,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 40,
                    color: AppColors.accent.withOpacity(0.4),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('❤️', style: TextStyle(fontSize: 14)),
                              const SizedBox(width: 6),
                              Text('Keluar',
                                  style: AppTextStyles.caption.copyWith(
                                    fontStyle: FontStyle.italic,
                                    fontSize: 12,
                                  )),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatter.format(expense),
                            style: AppTextStyles.bodyBold.copyWith(
                              color: AppColors.coral,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Washi tape kiri
        Positioned(
          top: -10,
          left: 30,
          child: Transform.rotate(
            angle: -0.15,
            child: Container(
              width: 70,
              height: 24,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE082).withOpacity(0.85),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
        // Washi tape kanan
        Positioned(
          top: -8,
          right: 40,
          child: Transform.rotate(
            angle: 0.12,
            child: Container(
              width: 60,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.7),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ═══ QUOTE CARD ═══
  Widget _buildQuoteCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💌', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              '"Setiap rupiah yang kamu catat adalah bentuk cinta untuk dirimu"',
              style: AppTextStyles.body.copyWith(
                fontStyle: FontStyle.italic,
                color: AppColors.textDark,
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ═══ TIMELINE GROUP ═══
  Widget _buildTimelineGroup(
    BuildContext context,
    String dateKey,
    List<Map<String, dynamic>> transactions,
    NumberFormat formatter,
  ) {
    final date = DateTime.parse(dateKey);
    final today = DateTime.now();
    final isToday = _isSameDay(date, today);
    final isYesterday =
        _isSameDay(date, today.subtract(const Duration(days: 1)));

    String label;
    if (isToday) {
      label = 'Hari Ini';
    } else if (isYesterday) {
      label = 'Kemarin';
    } else {
      label = DateFormat('EEEE, d MMM yyyy', 'id_ID').format(date);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tanggal header
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              label,
              style: AppTextStyles.bodyBold.copyWith(
                color: AppColors.accentDark,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          // Timeline items
          ...transactions.map((t) => _buildTimelineItem(context, t, formatter)),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    Map<String, dynamic> t,
    NumberFormat formatter,
  ) {
    final isIncome = t['isIncome'] == true;
    final date = DateTime.parse(t['date']);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Garis timeline vertikal + dot
        Padding(
          padding: const EdgeInsets.only(top: 12, left: 6),
          child: Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: isIncome ? AppColors.success : AppColors.coral,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.bgCard,
                    width: 2,
                  ),
                ),
              ),
              Container(
                width: 2,
                height: 50,
                color: AppColors.primaryLight,
              ),
            ],
          ),
        ),
        const SizedBox(width: 14),
        // Kartu transaksi
        Expanded(
          child: GestureDetector(
            onTap: () => TransactionDetailSheet.show(context, t),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.bgSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      t['emoji'] ?? '📦',
                      style: const TextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t['title'],
                          style: AppTextStyles.bodyBold.copyWith(fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${t['wallet']} • ${DateFormat('HH:mm').format(date)}',
                          style: AppTextStyles.caption.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${isIncome ? '+' : '-'}${formatter.format(t['amount'])}',
                    style: AppTextStyles.bodyBold.copyWith(
                      color: isIncome ? AppColors.success : AppColors.coral,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.accent.withOpacity(0.4),
          width: 1.5,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          const Text('📝', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text('Belum ada catatan', style: AppTextStyles.bodyBold),
          const SizedBox(height: 4),
          Text(
            'Mulai tulis jurnal keuanganmu hari ini!',
            style: AppTextStyles.caption.copyWith(fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
