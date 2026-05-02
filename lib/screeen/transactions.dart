import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/provider.dart';
import '../widgets/transactioncard.dart';
import '../utils/formatters.dart';
import '../theme/app_theme.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  DateTime _selectedMonth = DateTime.now();
  String _selectedFilter = 'All';
  String _searchQuery = '';

  Widget _buildCustomHeader(bool isDark) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Icon(Icons.arrow_back_ios_new_rounded, 
            color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
            size: 20,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: AppTheme.primaryGlow,
          ),
          child: const Icon(Icons.receipt_long_rounded, color: Colors.white),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Riwayat Transaksi',
              style: AppTheme.headlineMd.copyWith(
                color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Kelola dan pantau pengeluaran Anda',
              style: AppTheme.labelSm.copyWith(
                color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _filterTypeButton(String text) {
    final active = _selectedFilter == text;
    return Expanded(
      child: VividChip(
        label: text,
        isSelected: active,
        onTap: () => setState(() => _selectedFilter = text),
      ),
    );
  }

  Widget _buildSummaryMetric(String label, String amount, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTheme.labelMd.copyWith(color: color),
          ),
          const SizedBox(height: 8),
          Text(
            amount,
            style: AppTheme.headlineMd.copyWith(
              color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final filteredTransactions = provider.transactions.where((t) {
      return t.date.year == _selectedMonth.year &&
          t.date.month == _selectedMonth.month;
    }).toList();

    final monthIncome = filteredTransactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
    final monthExpense = filteredTransactions
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
    final monthMargin = monthIncome - monthExpense;

    List finalTransactions = filteredTransactions.where((t) {
      bool typeMatch = _selectedFilter == 'All' || (_selectedFilter == 'Pemasukan' && t.isIncome) || (_selectedFilter == 'Pengeluaran' && !t.isIncome);
      bool searchMatch = _searchQuery.isEmpty || t.description.toLowerCase().contains(_searchQuery.toLowerCase()) || t.category.toLowerCase().contains(_searchQuery.toLowerCase());
      return typeMatch && searchMatch;
    }).toList();
    
    finalTransactions.sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Container(
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
          gradient: isDark ? AppTheme.bgGradientDark : null,
        ),
        child: SafeArea(
          child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: _buildCustomHeader(isDark),
            ),
            const SizedBox(height: 16),
            // Filter Tipe Transaksi
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _filterTypeButton('All'),
                  const SizedBox(width: 8),
                  _filterTypeButton('Pemasukan'),
                  const SizedBox(width: 8),
                  _filterTypeButton('Pengeluaran'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Pencarian & Filter Waktu
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(
                          color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: TextField(
                        onChanged: (value) => setState(() => _searchQuery = value),
                        style: AppTheme.bodyMd.copyWith(
                          color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Cari transaksi...',
                          hintStyle: AppTheme.bodyMd.copyWith(
                            color: isDark ? AppTheme.darkOnSurfaceVariant.withValues(alpha: 0.5) : AppTheme.lightOnSurfaceVariant.withValues(alpha: 0.6),
                          ),
                          prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primary, size: 20),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: Container(
                      height: 52, // match textfield height
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(
                          color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          isExpanded: true,
                          icon: Icon(Icons.calendar_month_rounded, color: AppTheme.primary, size: 20),
                          dropdownColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
                          style: AppTheme.bodyMd.copyWith(
                            color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                          ),
                          value: _selectedMonth.month,
                          items: List.generate(12, (index) => index + 1).map((month) {
                            return DropdownMenuItem(value: month, child: Text(DateFormat.MMM().format(DateTime(0, month))));
                          }).toList(),
                          onChanged: (value) => setState(() => _selectedMonth = DateTime(_selectedMonth.year, value!)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Summary row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Expanded(child: _buildSummaryMetric('Masuk', formatRupiah(monthIncome), AppTheme.positive, isDark)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSummaryMetric('Keluar', formatRupiah(monthExpense), AppTheme.negative, isDark)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildSummaryMetric('Sisa', formatRupiah(monthMargin), monthMargin >= 0 ? AppTheme.secondary : AppTheme.negative, isDark)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Daftar transaksi
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: finalTransactions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long_rounded,
                              size: 80,
                              color: (isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant).withValues(alpha: 0.3),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Tidak ada transaksi',
                              style: AppTheme.headlineMd.copyWith(
                                color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 120),
                        itemCount: finalTransactions.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: TransactionCard(transaction: finalTransactions[index]),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    ),
   );
  }
}
