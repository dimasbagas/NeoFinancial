import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/provider.dart';
import '../utils/formatters.dart';
import '../theme/app_theme.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  int _selectedPeriod = 3; // 3B, 6B, 12B

  Widget _buildCustomHeader(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              boxShadow: AppTheme.primaryGlow,
            ),
            child: const Icon(Icons.bar_chart_rounded, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Ringkasan Keuangan',
                style: AppTheme.headlineMd.copyWith(
                  color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Analisis pengeluaran & pemasukan',
                style: AppTheme.labelSm.copyWith(
                  color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _periodButton(int period, String label, bool isDark) {
    final active = _selectedPeriod == period;
    return Expanded(
      child: VividChip(
        label: label,
        isSelected: active,
        onTap: () => setState(() => _selectedPeriod = period),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);

    // Calculate data for the selected period
    final now = DateTime.now();
    final startDate = DateTime(now.year, now.month - _selectedPeriod + 1, 1);
    final endDate = DateTime(now.year, now.month + 1, 0);

    final periodTransactions = provider.transactions.where((t) {
      return t.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          t.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();

    // Group by month
    Map<String, Map<String, double>> monthlyData = {};
    for (var transaction in periodTransactions) {
      final monthKey =
          '${transaction.date.year}-${transaction.date.month.toString().padLeft(2, '0')}';
      monthlyData[monthKey] ??= {'income': 0, 'expense': 0};
      if (transaction.isIncome) {
        monthlyData[monthKey]!['income'] =
            (monthlyData[monthKey]!['income'] ?? 0) + transaction.amount;
      } else {
        monthlyData[monthKey]!['expense'] =
            (monthlyData[monthKey]!['expense'] ?? 0) + transaction.amount;
      }
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppTheme.bgGradientDark : null,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCustomHeader(isDark),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _periodButton(3, '3 BULAN', isDark),
                    const SizedBox(width: 8),
                    _periodButton(6, '6 BULAN', isDark),
                    const SizedBox(width: 8),
                    _periodButton(12, '12 BULAN', isDark),
                  ],
                ),
                const SizedBox(height: 24),
                GlassCard(
                  child: Column(
                    children: [
                      Text(
                        'TOTAL KEKAYAAN',
                        style: AppTheme.labelMd.copyWith(
                          color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatRupiah(provider.netWorth),
                        style: AppTheme.headlineXL.copyWith(
                          color: isDark ? Colors.white : AppTheme.primary,
                          fontSize: 28,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'TREN BULANAN',
                        style: AppTheme.labelMd.copyWith(
                          color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        height: 220,
                        child: LineChart(
                          LineChartData(
                            lineBarsData: [
                              LineChartBarData(
                                spots: monthlyData.entries.map((entry) {
                                  final index = monthlyData.keys.toList().indexOf(entry.key);
                                  return FlSpot(index.toDouble(), entry.value['income'] ?? 0);
                                }).toList(),
                                color: AppTheme.positive,
                                barWidth: 3,
                                isCurved: true,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppTheme.positive.withValues(alpha: 0.1),
                                ),
                              ),
                              LineChartBarData(
                                spots: monthlyData.entries.map((entry) {
                                  final index = monthlyData.keys.toList().indexOf(entry.key);
                                  return FlSpot(index.toDouble(), entry.value['expense'] ?? 0);
                                }).toList(),
                                color: AppTheme.negative,
                                barWidth: 3,
                                isCurved: true,
                                dotData: const FlDotData(show: false),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppTheme.negative.withValues(alpha: 0.1),
                                ),
                              ),
                            ],
                            titlesData: FlTitlesData(
                              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    final index = value.toInt();
                                    if (index >= 0 && index < monthlyData.keys.length) {
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 8.0),
                                        child: Text(
                                          monthlyData.keys.elementAt(index).split('-')[1],
                                          style: AppTheme.labelSm.copyWith(
                                            color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                                          ),
                                        ),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                            ),
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (value) => FlLine(
                                color: isDark ? Colors.white10 : Colors.black12,
                                strokeWidth: 1,
                              ),
                            ),
                            borderData: FlBorderData(show: false),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'PENGELUARAN PER KATEGORI',
                        style: AppTheme.labelMd.copyWith(
                          color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (provider.categoryExpenses.isEmpty)
                        Text(
                          'Belum ada data pengeluaran.',
                          style: AppTheme.bodyMd.copyWith(
                            color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ...provider.categoryExpenses.entries.map((entry) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            border: Border.all(
                              color: isDark ? Colors.white.withValues(alpha: 0.08) : AppTheme.primary.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key,
                                style: AppTheme.bodyMd.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                                ),
                              ),
                              Text(
                                formatRupiah(entry.value),
                                style: AppTheme.bodyMd.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? Colors.white : AppTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
