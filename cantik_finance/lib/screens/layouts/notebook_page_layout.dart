import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../theme/app_theme.dart';
import '../../services/database_service.dart';
import '../../theme/color_themes.dart' hide AppColors;
import '../all_transactions_screen.dart';
import '../add_screen.dart';

class NotebookPageLayout extends StatefulWidget {
  const NotebookPageLayout({super.key});

  @override
  State<NotebookPageLayout> createState() => _NotebookPageLayoutState();
}

class _NotebookPageLayoutState extends State<NotebookPageLayout> {
  final List<Map<String, dynamic>> _reminders = [
    {'text': 'Bayar listrik', 'done': false},
    {'text': 'Transfer ke mama', 'done': true},
    {'text': 'Cek pengeluaran', 'done': false},
  ];

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: DatabaseService.transactions.listenable(),
      builder: (context, _, __) {
        final balance = DatabaseService.getBalance();
        final grouped = DatabaseService.groupByDate();
        final todayKey = _todayKey();
        final todayTx = grouped[todayKey] ?? [];

        final formatter = NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        );

        final now = DateTime.now();

        return Container(
          // Background bergaris seperti buku tulis
          decoration: const BoxDecoration(
            color: Color(0xFFFFF5F8),
          ),
          child: SingleChildScrollView(
            child: Stack(
              children: [
                // Garis-garis horizontal buku tulis
                Positioned.fill(child: _buildNotebookLines()),
                // Garis vertikal margin merah
                Positioned(
                  left: 40,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 1.5,
                    color: AppColors.accent.withOpacity(0.5),
                  ),
                ),
                // Konten
                Padding(
                  padding: const EdgeInsets.fromLTRB(60, 40, 24, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ═══ HEADER ═══
                      _buildHeader(now),
                      const SizedBox(height: 24),

                      // ═══ SECTION 1: Saldo ═══
                      _buildSectionNumber('1.'),
                      const SizedBox(height: 4),
                      Text(
                        'Saldo Tersimpan',
                        style: AppTextStyles.heading3.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatter.format(balance),
                        style: AppTextStyles.heading1.copyWith(fontSize: 32),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 6),
                        height: 2.5,
                        width: 200,
                        color: AppColors.accent.withOpacity(0.6),
                      ),
                      const SizedBox(height: 28),

                      // ═══ SECTION 2: Catatan Hari Ini ═══
                      _buildSectionNumber('2.'),
                      const SizedBox(height: 4),
                      Text(
                        'Catatan Hari Ini',
                        style: AppTextStyles.heading3.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                      if (todayTx.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            'Belum ada catatan ✏️',
                            style: AppTextStyles.body.copyWith(
                              fontStyle: FontStyle.italic,
                              color: AppColors.textLight,
                            ),
                          ),
                        )
                      else
                        ...todayTx.map((t) => _buildTxLine(t, formatter)),
                      const SizedBox(height: 28),

                      // ═══ SECTION 3: Pengingat ═══
                      _buildSectionNumber('3.'),
                      const SizedBox(height: 4),
                      Text(
                        'Pengingat',
                        style: AppTextStyles.heading3.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 12),
                      ..._reminders.asMap().entries.map((e) {
                        return _buildReminder(e.key, e.value);
                      }),
                      const SizedBox(height: 40),

                      // ═══ TOMBOL FAB ═══
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddScreen(),
                              ),
                            );
                          },
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accent.withOpacity(0.4),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotebookLines() {
    return Column(
      children: List.generate(
        40,
        (index) => Container(
          height: 32,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: AppColors.primary.withOpacity(0.08),
                width: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(DateTime now) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hari ini,',
          style: AppTextStyles.caption.copyWith(
            fontStyle: FontStyle.italic,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          DateFormat('EEEE', 'id_ID').format(now),
          style: AppTextStyles.heading1.copyWith(fontSize: 34),
        ),
        const SizedBox(height: 2),
        Text(
          DateFormat('d MMMM yyyy', 'id_ID').format(now),
          style: AppTextStyles.caption.copyWith(
            color: AppColors.accentDark,
            fontStyle: FontStyle.italic,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionNumber(String number) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accent.withOpacity(0.25),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        number,
        style: AppTextStyles.bodyBold.copyWith(
          color: AppColors.accentDark,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildTxLine(Map<String, dynamic> t, NumberFormat formatter) {
    final isIncome = t['isIncome'] == true;
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 6),
      child: Row(
        children: [
          Text(t['emoji'] ?? '📦', style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              t['title'],
              style: AppTextStyles.body.copyWith(fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${isIncome ? '+' : '-'}${formatter.format(t['amount'])}',
            style: AppTextStyles.bodyBold.copyWith(
              color: isIncome ? AppColors.success : AppColors.coral,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminder(int index, Map<String, dynamic> item) {
    final done = item['done'] as bool;
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 10),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _reminders[index]['done'] = !done;
              });
            },
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: done ? AppColors.accent : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: AppColors.accent,
                  width: 2,
                ),
              ),
              child: done
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              item['text'],
              style: AppTextStyles.body.copyWith(
                fontSize: 13,
                decoration: done ? TextDecoration.lineThrough : null,
                color: done ? AppColors.textLight : AppColors.textDark,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
