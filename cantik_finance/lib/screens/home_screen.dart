import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../theme/app_theme.dart';
import '../services/database_service.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';
import 'all_transactions_screen.dart';
import 'pet_screen.dart';
import 'add_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: DatabaseService.transactions.listenable(),
          builder: (context, box, _) {
            final balance = DatabaseService.getBalance();
            final totalExpense = DatabaseService.getTotalExpense();
            final budget = 5000000.0;
            final percent = (totalExpense / budget).clamp(0.0, 1.0);
            final grouped = DatabaseService.groupByDate();
            final sortedDates = grouped.keys.toList()
              ..sort((a, b) => b.compareTo(a));

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 24),
                  _buildBalanceCard(balance, percent),
                  const SizedBox(height: 20),
                  _buildVoiceButton(context),
                  const SizedBox(height: 24),
                  _buildPetCard(context),
                  const SizedBox(height: 24),
                  _buildRecentHeader(context),
                  const SizedBox(height: 12),
                  if (grouped.isEmpty)
                    _buildEmptyState()
                  else
                    ...sortedDates.map((dateKey) =>
                        _buildDateGroup(context, dateKey, grouped[dateKey]!)),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hai, Cantik! 🌸', style: AppTextStyles.heading2),
              const SizedBox(height: 4),
              Text('Yuk catat keuangan hari ini', style: AppTextStyles.body),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.notifications_outlined,
              color: AppColors.primaryDark, size: 22),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(double balance, double percent) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Text('💰', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text('Saldo Kamu',
                style: AppTextStyles.body.copyWith(
                  color: Colors.white.withOpacity(0.9),
                )),
          ]),
          const SizedBox(height: 12),
          Text(formatter.format(balance),
              style: AppTextStyles.money
                  .copyWith(color: Colors.white, fontSize: 32)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Budget Bulan Ini',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  )),
              Text('${(percent * 100).toStringAsFixed(0)}%',
                  style: AppTextStyles.bodyBold.copyWith(color: Colors.white)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Buka Add Screen dengan auto-start voice
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AddScreen(autoStartVoice: true),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primaryLight, width: 2),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: AppColors.pinkGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.mic, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bicara Aja, Cantik! 🎤', style: AppTextStyles.heading3),
                  const SizedBox(height: 4),
                  Text('Contoh: "Tadi makan 25 ribu pakai GoPay"',
                      style: AppTextStyles.caption),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios,
                color: AppColors.primary, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildPetCard(BuildContext context) {
    final level = DatabaseService.getPetLevel();
    final xp = DatabaseService.getPetXp();
    final petName = DatabaseService.getPetName();
    final progress = DatabaseService.getXpProgress();
    final remaining = DatabaseService.getXpRemaining();

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PetScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: AppColors.pinkGradient,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            const Text('🐱', style: TextStyle(fontSize: 48)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('$petName • Level $level',
                            style: AppTextStyles.heading3
                                .copyWith(color: Colors.white)),
                      ),
                      const Icon(Icons.arrow_forward_ios,
                          color: Colors.white, size: 14),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text('$remaining XP lagi naik level!',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('📝 Riwayat Transaksi', style: AppTextStyles.heading3),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AllTransactionsScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Text('Lihat semua',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryDark,
                      fontWeight: FontWeight.w700,
                    )),
                const SizedBox(width: 4),
                const Icon(Icons.arrow_forward_ios,
                    size: 12, color: AppColors.primaryDark),
              ],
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
      ),
      child: Column(
        children: [
          const Text('📭', style: TextStyle(fontSize: 60)),
          const SizedBox(height: 12),
          Text('Belum ada transaksi', style: AppTextStyles.bodyBold),
          const SizedBox(height: 4),
          Text('Yuk mulai catat transaksi pertamamu!',
              style: AppTextStyles.caption, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  // ═══ GROUP BY DATE ═══
  Widget _buildDateGroup(BuildContext context, String dateKey,
      List<Map<String, dynamic>> transactions) {
    final date = DateTime.parse(dateKey);
    final today = DateTime.now();
    final isToday = _isSameDay(date, today);
    final isYesterday =
        _isSameDay(date, today.subtract(const Duration(days: 1)));
    final isTomorrow = _isSameDay(date, today.add(const Duration(days: 1)));

    String label;
    String emoji;
    if (isToday) {
      label = 'Hari Ini';
      emoji = '📅';
    } else if (isYesterday) {
      label = 'Kemarin';
      emoji = '⏪';
    } else if (isTomorrow) {
      label = 'Besok';
      emoji = '⏩';
    } else {
      label = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
      emoji = date.isBefore(today) ? '📆' : '🗓️';
    }

    // Total per hari
    double totalIncome = 0;
    double totalExpense = 0;
    for (final t in transactions) {
      if (t['isIncome'] == true) {
        totalIncome += (t['amount'] as num).toDouble();
      } else {
        totalExpense += (t['amount'] as num).toDouble();
      }
    }

    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date header
        Padding(
          padding: const EdgeInsets.only(bottom: 8, top: 8, left: 4),
          child: Row(
            children: [
              Text('$emoji ', style: const TextStyle(fontSize: 14)),
              Text(label, style: AppTextStyles.bodyBold),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  height: 1,
                  color: AppColors.primaryLight,
                ),
              ),
              const SizedBox(width: 8),
              if (totalIncome > 0)
                Text('+${formatter.format(totalIncome)}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w700,
                    )),
              if (totalIncome > 0 && totalExpense > 0)
                Text(' / ', style: AppTextStyles.caption),
              if (totalExpense > 0)
                Text('-${formatter.format(totalExpense)}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.coral,
                      fontWeight: FontWeight.w700,
                    )),
            ],
          ),
        ),
        // Transactions
        ...transactions.map((t) => TransactionTile(
              transaction: t,
              onTap: () {
                TransactionDetailSheet.show(context, t, onChanged: () {
                  // force rebuild
                });
              },
            )),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
