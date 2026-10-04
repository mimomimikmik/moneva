import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../theme/theme_manager.dart';
import '../services/database_service.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ThemeManager.current,
      builder: (context, theme, _) {
        return Scaffold(
          backgroundColor: theme.bg,
          appBar: AppBar(
            title: const Text('📊 Statistik'),
            backgroundColor: theme.bg,
            iconTheme: IconThemeData(color: theme.textDark),
          ),
          body: ValueListenableBuilder(
            valueListenable: DatabaseService.transactions.listenable(),
            builder: (context, box, _) {
              final totalIncome = DatabaseService.getTotalIncome();
              final totalExpense = DatabaseService.getTotalExpense();
              final byCategory = DatabaseService.getExpenseByCategory();
              final allTx = DatabaseService.getAllTransactions();
              final last7Days = DatabaseService.getLast7DaysExpense();

              final sortedCats = byCategory.entries.toList()
                ..sort((a, b) => b.value.compareTo(a.value));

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
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryCard(
                            '💚 Pemasukan',
                            formatter.format(totalIncome),
                            const Color(0xFFA8E6CF),
                            theme,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryCard(
                            '❤️ Pengeluaran',
                            formatter.format(totalExpense),
                            const Color(0xFFFF8B94),
                            theme,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Saldo
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: theme.primaryGradient,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          const Text('💰', style: TextStyle(fontSize: 36)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Saldo Bersih',
                                    style: AppTextStyles.body.copyWith(
                                      color: Colors.white.withOpacity(0.9),
                                    )),
                                const SizedBox(height: 4),
                                Text(
                                  formatter.format(totalIncome - totalExpense),
                                  style: AppTextStyles.heading3.copyWith(
                                    color: Colors.white,
                                    fontSize: 22,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text('${allTx.length} tx',
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white.withOpacity(0.8),
                              )),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Pie chart
                    if (byCategory.isNotEmpty) ...[
                      _buildChartCard(
                        '🍩 Pengeluaran per Kategori',
                        _buildPieChart(
                            byCategory, totalExpense, formatter, theme),
                        theme,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Line chart
                    if (last7Days.isNotEmpty) ...[
                      _buildChartCard(
                        '📈 Tren 7 Hari Terakhir',
                        _buildLineChart(last7Days, theme),
                        theme,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Bar chart
                    if (sortedCats.isNotEmpty) ...[
                      _buildChartCard(
                        '📊 Top 5 Kategori',
                        _buildBarChart(sortedCats.take(5).toList(), theme),
                        theme,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Rincian
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.bgCard,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('🏷️ Rincian Kategori',
                              style: AppTextStyles.heading3
                                  .copyWith(color: theme.textDark)),
                          const SizedBox(height: 16),
                          if (sortedCats.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text('Belum ada transaksi pengeluaran',
                                    style: AppTextStyles.caption
                                        .copyWith(color: theme.textLight)),
                              ),
                            )
                          else
                            ...sortedCats.map((entry) {
                              final percent = totalExpense > 0
                                  ? entry.value / totalExpense
                                  : 0.0;
                              return _buildCategoryRow(
                                _emojiForCategory(entry.key),
                                entry.key,
                                formatter.format(entry.value),
                                percent,
                                theme,
                              );
                            }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildChartCard(String title, Widget chart, dynamic theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.bgCard,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: AppTextStyles.heading3.copyWith(color: theme.textDark)),
          const SizedBox(height: 20),
          chart,
        ],
      ),
    );
  }

  Widget _buildPieChart(Map<String, double> byCategory, double total,
      NumberFormat formatter, dynamic theme) {
    final entries = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top5 = entries.take(5).toList();

    if (entries.length > 5) {
      final others = entries.skip(5).fold(0.0, (sum, e) => sum + e.value);
      top5.add(MapEntry('Lainnya', others));
    }

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 50,
              sections: top5.map((entry) {
                final percent = entry.value / total;
                return PieChartSectionData(
                  value: entry.value,
                  title: '${(percent * 100).toStringAsFixed(0)}%',
                  color: _colorForCategory(entry.key),
                  radius: 60,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: top5.map((entry) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _colorForCategory(entry.key),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${entry.key} (${formatter.format(entry.value)})',
                  style:
                      AppTextStyles.caption.copyWith(color: theme.textMedium),
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLineChart(List<Map<String, dynamic>> data, dynamic theme) {
    final maxY =
        data.fold(0.0, (max, d) => d['amount'] > max ? d['amount'] : max);

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY > 0 ? maxY / 4 : 100000,
            getDrawingHorizontalLine: (value) => FlLine(
              color: theme.primaryLight,
              strokeWidth: 1,
              dashArray: [3, 3],
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      data[index]['label'],
                      style: AppTextStyles.caption.copyWith(
                        color: theme.textLight,
                        fontSize: 10,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  if (value >= 1000000) {
                    return Text('${(value / 1000000).toStringAsFixed(1)}M',
                        style: AppTextStyles.caption.copyWith(
                          color: theme.textLight,
                          fontSize: 10,
                        ));
                  }
                  if (value >= 1000) {
                    return Text('${(value / 1000).toStringAsFixed(0)}k',
                        style: AppTextStyles.caption.copyWith(
                          color: theme.textLight,
                          fontSize: 10,
                        ));
                  }
                  return Text(value.toStringAsFixed(0),
                      style: AppTextStyles.caption.copyWith(
                        color: theme.textLight,
                        fontSize: 10,
                      ));
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: data.asMap().entries.map((e) {
                return FlSpot(e.key.toDouble(), e.value['amount']);
              }).toList(),
              isCurved: true,
              color: theme.primary,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) =>
                    FlDotCirclePainter(
                  radius: 4,
                  color: Colors.white,
                  strokeWidth: 2,
                  strokeColor: theme.primary,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: theme.primary.withOpacity(0.15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart(List<MapEntry<String, double>> data, dynamic theme) {
    final maxY = data.fold(0.0, (max, d) => d.value > max ? d.value : max);

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY * 1.2,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final entry = data[group.x];
                return BarTooltipItem(
                  '${entry.key}\n${NumberFormat.currency(
                    locale: 'id_ID',
                    symbol: 'Rp ',
                    decimalDigits: 0,
                  ).format(entry.value)}',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _emojiForCategory(data[index].key),
                      style: const TextStyle(fontSize: 20),
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          gridData: const FlGridData(show: false),
          barGroups: data.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value.value,
                  color: _colorForCategory(e.value.key),
                  width: 28,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
      String label, String value, Color color, dynamic theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: AppTextStyles.caption.copyWith(color: theme.textLight)),
          const SizedBox(height: 8),
          Text(value,
              style: AppTextStyles.moneySmall.copyWith(
                color: theme.textDark,
                fontSize: 14,
              )),
        ],
      ),
    );
  }

  Widget _buildCategoryRow(
      String emoji, String name, String amount, double percent, dynamic theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.bgSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name,
                        style: AppTextStyles.bodyBold
                            .copyWith(color: theme.textDark)),
                    Text(amount,
                        style: AppTextStyles.bodyBold
                            .copyWith(color: theme.textDark)),
                  ],
                ),
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 6,
                    backgroundColor: theme.bgSoft,
                    valueColor: AlwaysStoppedAnimation(
                      _colorForCategory(name),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _emojiForCategory(String name) {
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

  Color _colorForCategory(String name) {
    const map = {
      'Makanan': Color(0xFFFFB74D),
      'Minuman': Color(0xFFFF8A80),
      'Transport': Color(0xFF9575CD),
      'Belanja': Color(0xFFF06292),
      'Beauty': Color(0xFFFF80AB),
      'Kesehatan': Color(0xFF4DB6AC),
      'Hiburan': Color(0xFFBA68C8),
      'Pendidikan': Color(0xFF7986CB),
      'Rumah': Color(0xFFFFB74D),
      'Tagihan': Color(0xFF64B5F6),
      'Listrik': Color(0xFFFFD54F),
      'Pulsa': Color(0xFF4FC3F7),
      'Lainnya': Color(0xFFB0BEC5),
      'Gaji': Color(0xFF81C784),
      'Bonus': Color(0xFFFFD54F),
      'Investasi': Color(0xFF4DD0E1),
      'Hadiah': Color(0xFFF48FB1),
    };
    return map[name] ?? const Color(0xFFB0BEC5);
  }
}
