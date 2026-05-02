import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/provider.dart';
import '../widgets/transactioncard.dart';
import '../utils/formatters.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../widgets/budget_alert_banner.dart';
import '../theme/app_theme.dart';
import 'transactions.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final totalIncome = provider.totalIncome;
    final totalExpense = provider.totalExpense;
    final cash = totalIncome - totalExpense;

    final filteredTransactions = provider.transactions.where((transaction) {
      if (selectedFilter == 'All') return true;
      if (selectedFilter == 'Pemasukan') return transaction.isIncome;
      return !transaction.isIncome;
    }).toList()..sort((a, b) => b.date.compareTo(a.date));

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkBg : AppTheme.lightBg,
        gradient: isDark ? AppTheme.bgGradientDark : null,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 120),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(isDark),
                const SizedBox(height: 24),
                _buildMainBalanceCard(cash, isDark),
                const SizedBox(height: 20),
                _buildSummaryCards(provider, expense: totalExpense, income: totalIncome, isDark: isDark),
                const SizedBox(height: 20),
                BudgetAlertBanner(provider: provider),
                if (provider.alertBudgets.isNotEmpty) const SizedBox(height: 12),
                _buildCategoryChart(provider, isDark),
                const SizedBox(height: 20),
                _buildGoalsSection(provider, isDark),
                const SizedBox(height: 20),
                _buildTransactionSection(filteredTransactions, isDark),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    final user = FirebaseAuth.instance.currentUser;
    final displayName = user?.displayName ?? "User";
    final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : "?";
    final dateStr = DateFormat('d MMM yyyy').format(DateTime.now());

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: AppTheme.primaryGlow,
          ),
          alignment: Alignment.center,
          child: Text(
            initial,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hello, $displayName",
                style: AppTheme.headlineMd.copyWith(
                  fontSize: 20,
                  color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                dateStr,
                style: AppTheme.labelMd.copyWith(
                  color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                ),
              ),
            ],
          ),
        ),

        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.1),
            ),
          ),
          child: Icon(
            Icons.notifications_none_rounded,
            color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildMainBalanceCard(double cash, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.balanceCardGradient,
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_rounded, color: Colors.white.withValues(alpha: 0.8), size: 20),
              const SizedBox(width: 8),
              Text(
                "Total Balance",
                style: AppTheme.labelMd.copyWith(color: Colors.white.withValues(alpha: 0.9)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _formatCurrency(cash),
            style: AppTheme.headlineXL.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _metricCard(String title, double amount, LinearGradient gradient, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 16),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: AppTheme.labelSm.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatCurrency(amount),
              style: AppTheme.headlineMd.copyWith(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(
    FinanceProvider provider, {
    required double expense,
    required double income,
    required bool isDark,
  }) {
    return Column(
      children: [
        Row(
          children: [
            _metricCard("Income", income, AppTheme.incomeGradient, Icons.arrow_downward_rounded),
            const SizedBox(width: 16),
            _metricCard("Expense", expense, AppTheme.expenseGradient, Icons.arrow_upward_rounded),
          ],
        ),
        const SizedBox(height: 16),
        _buildDailyBudgetCard(provider, isDark),
      ],
    );
  }

  Widget _buildDailyBudgetCard(FinanceProvider provider, bool isDark) {
    double totalBudget = provider.budgets.fold(0.0, (sum, b) => sum + b.amount);
    if (totalBudget == 0) return const SizedBox();

    double totalExpense = provider.transactions
        .where((t) => !t.isIncome && t.date.month == DateTime.now().month && t.date.year == DateTime.now().year)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    double remainingBudget = totalBudget - totalExpense;
    int daysInMonth = DateUtils.getDaysInMonth(DateTime.now().year, DateTime.now().month);
    int remainingDays = daysInMonth - DateTime.now().day + 1;
    double dailySafeToSpend = remainingBudget > 0 ? remainingBudget / remainingDays : 0;
    bool isSafe = dailySafeToSpend > 0;

    return GlassCard(
      borderColor: isSafe ? AppTheme.positive.withValues(alpha: 0.5) : AppTheme.negative.withValues(alpha: 0.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fastfood_rounded,
                color: isSafe ? AppTheme.positive : AppTheme.negative,
              ),
              const SizedBox(width: 8),
              Text(
                'Batas Harian',
                style: AppTheme.labelMd.copyWith(
                  color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _formatCurrency(dailySafeToSpend),
            style: AppTheme.headlineLg.copyWith(
              color: isSafe ? AppTheme.positive : AppTheme.negative,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isSafe ? 'Aman! Belanjakan ini tanpa melebihi budget.' : 'Oops! Budget bulananmu sudah habis/minus.',
            style: AppTheme.labelSm.copyWith(
              color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChart(FinanceProvider provider, bool isDark) {
    final categoryExpenses = provider.categoryExpenses;
    if (categoryExpenses.isEmpty) return const SizedBox();

    final totalExpense = categoryExpenses.values.fold(0.0, (sum, value) => sum + value);
    final topCategories = categoryExpenses.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kategori Teratas',
            style: AppTheme.headlineMd.copyWith(
              color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),
          ...topCategories.take(4).map((entry) {
            final percent = totalExpense > 0 ? entry.value / totalExpense : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          entry.key,
                          style: AppTheme.bodyMd.copyWith(
                            color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        _formatCurrency(entry.value),
                        style: AppTheme.labelMd.copyWith(
                          color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    child: LinearProgressIndicator(
                      value: percent,
                      minHeight: 6,
                      backgroundColor: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.secondary),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTransactionSection(List transactions, bool isDark) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Transaksi Terbaru',
                style: AppTheme.headlineMd.copyWith(
                  color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                  fontSize: 18,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const TransactionsScreen()),
                  );
                },
                child: Text(
                  'Lihat Semua',
                  style: AppTheme.labelMd.copyWith(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterButton('All'),
                const SizedBox(width: 8),
                _filterButton('Pemasukan'),
                const SizedBox(width: 8),
                _filterButton('Pengeluaran'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          transactions.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'Tidak ada transaksi',
                      style: AppTheme.bodyMd.copyWith(
                        color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: transactions.length > 5 ? 5 : transactions.length, // Show only recent 5
                  itemBuilder: (context, index) {
                    return TransactionCard(transaction: transactions[index]);
                  },
                ),
        ],
      ),
    );
  }

  Widget _filterButton(String text) {
    final active = selectedFilter == text;
    return VividChip(
      label: text,
      isSelected: active,
      onTap: () => setState(() => selectedFilter = text),
    );
  }

  Widget _buildGoalsSection(FinanceProvider provider, bool isDark) {
    if (provider.goals.isEmpty) return const SizedBox();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Target Tabungan',
            style: AppTheme.headlineMd.copyWith(
              color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 16),
          ...provider.goals.take(2).map((goal) {
            final progress = goal.targetAmount > 0 ? goal.savedAmount / goal.targetAmount : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          goal.name,
                          style: AppTheme.labelMd.copyWith(
                            color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${(progress * 100).toStringAsFixed(0)}%',
                        style: AppTheme.labelMd.copyWith(color: AppTheme.positive),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                      valueColor: AlwaysStoppedAnimation<Color>(AppTheme.positive),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    return formatRupiah(amount);
  }
}
