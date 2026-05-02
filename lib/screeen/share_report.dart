import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../models/category.dart';
import '../models/transaction.dart' as tx;

// Helper to get category icon and color
IconData _getIconData(String iconName) {
  const iconMap = <String, IconData>{
    'shopping_cart': Icons.shopping_cart_rounded,
    'people': Icons.people_rounded,
    'more_horiz': Icons.more_horiz_rounded,
    'volunteer_activism': Icons.volunteer_activism_rounded,
    'bolt': Icons.bolt_rounded,
    'local_shipping': Icons.local_shipping_rounded,
    'account_balance': Icons.account_balance_rounded,
    'storefront': Icons.storefront_rounded,
    'trending_up': Icons.trending_up_rounded,
    'card_giftcard': Icons.card_giftcard_rounded,
    'fastfood': Icons.fastfood_rounded,
    'directions_car': Icons.directions_car_rounded,
    'paid': Icons.paid_rounded,
    'category': Icons.category_rounded,
    'restaurant': Icons.restaurant_rounded,
    'camera': Icons.camera_alt_rounded,
    'shopping_bag': Icons.shopping_bag_rounded,
    'home': Icons.home_rounded,
    'phone_android': Icons.phone_android_rounded,
    'pets': Icons.pets_rounded,
    'build': Icons.build_rounded,
    'water_drop': Icons.water_drop_rounded,
    'wifi': Icons.wifi_rounded,
    'spa': Icons.spa_rounded,
    'savings': Icons.savings_rounded,
    'play_circle': Icons.play_circle_rounded,
    'star': Icons.star_rounded,
    'favorite': Icons.favorite_rounded,
    'flag': Icons.flag_rounded,
    'bookmark': Icons.bookmark_rounded,
    'work': Icons.work_rounded,
    'event': Icons.event_rounded,
    'settings': Icons.settings_rounded,
    'restaurant_menu': Icons.restaurant_menu_rounded,
    'local_library': Icons.local_library_rounded,
    'museum': Icons.museum_rounded,
    'attach_money': Icons.attach_money_rounded,
    'flight': Icons.flight_rounded,
    'health_and_safety': Icons.health_and_safety_rounded,
    'school': Icons.school_rounded,
    'fitness_center': Icons.fitness_center_rounded,
  };
  return iconMap[iconName] ?? Icons.category_rounded;
}

Color _parseColor(String colorStr) {
  if (colorStr.startsWith('#')) {
    return Color(int.parse(colorStr.replaceAll('#', '0xFF')));
  }
  const colorMap = <String, Color>{
    'red': Colors.red,
    'blue': Colors.blue,
    'green': Colors.green,
    'purple': Colors.purple,
    'amber': Colors.amber,
    'pink': Colors.pink,
    'cyan': Colors.cyan,
    'orange': Colors.orange,
  };
  return colorMap[colorStr] ?? AppTheme.primary;
}

enum ReportPeriod { daily, weekly, monthly, custom }

class ShareReportScreen extends StatefulWidget {
  const ShareReportScreen({super.key});

  @override
  State<ShareReportScreen> createState() => _ShareReportScreenState();
}

class _ShareReportScreenState extends State<ShareReportScreen> {
  ReportPeriod _selectedPeriod = ReportPeriod.daily;
  DateTime _focusedDate = DateTime.now();

  String _periodLabel() {
    final locale = 'id_ID';
    switch (_selectedPeriod) {
      case ReportPeriod.daily:
        return 'Hari ini — ${DateFormat('EEEE, dd MMMM yyyy', locale).format(_focusedDate)}';
      case ReportPeriod.weekly:
        final start = _focusedDate.subtract(Duration(days: _focusedDate.weekday - 1));
        final end = start.add(const Duration(days: 6));
        return '${DateFormat('dd MMM', locale).format(start)} - ${DateFormat('dd MMM yyyy', locale).format(end)}';
      case ReportPeriod.monthly:
        return DateFormat('MMMM yyyy', locale).format(_focusedDate);
      case ReportPeriod.custom:
        return 'Rentang Kustom';
    }
  }

  void _changeDate(int delta) {
    setState(() {
      switch (_selectedPeriod) {
        case ReportPeriod.daily:
          _focusedDate = _focusedDate.add(Duration(days: delta));
          break;
        case ReportPeriod.weekly:
          _focusedDate = _focusedDate.add(Duration(days: delta * 7));
          break;
        case ReportPeriod.monthly:
          _focusedDate = DateTime(_focusedDate.year, _focusedDate.month + delta, 1);
          break;
        case ReportPeriod.custom:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Filter transactions based on period
    final filteredTransactions = provider.transactions.where((t) {
      switch (_selectedPeriod) {
        case ReportPeriod.daily:
          return t.date.year == _focusedDate.year &&
              t.date.month == _focusedDate.month &&
              t.date.day == _focusedDate.day;
        case ReportPeriod.weekly:
          final start = _focusedDate.subtract(Duration(days: _focusedDate.weekday - 1));
          final end = start.add(const Duration(days: 7)); // Exclusive end for comparison
          final tDate = DateTime(t.date.year, t.date.month, t.date.day);
          final sDate = DateTime(start.year, start.month, start.day);
          final eDate = DateTime(end.year, end.month, end.day);
          return (tDate.isAtSameMomentAs(sDate) || tDate.isAfter(sDate)) && tDate.isBefore(eDate);
        case ReportPeriod.monthly:
          return t.date.year == _focusedDate.year && t.date.month == _focusedDate.month;
        case ReportPeriod.custom:
          return true; // Simplified for now
      }
    }).toList();

    // Grouping for categories
    final incomeTransactions = filteredTransactions.where((t) => t.isIncome).toList();
    final expenseTransactions = filteredTransactions.where((t) => !t.isIncome).toList();

    final totalIncome = incomeTransactions.fold<double>(0, (sum, t) => sum + t.amount);
    final totalExpense = expenseTransactions.fold<double>(0, (sum, t) => sum + t.amount);
    final netProfit = totalIncome - totalExpense;

    final Map<String, double> incomeByCategory = {};
    for (var t in incomeTransactions) {
      incomeByCategory[t.category] = (incomeByCategory[t.category] ?? 0) + t.amount;
    }

    final Map<String, double> expenseByCategory = {};
    for (var t in expenseTransactions) {
      expenseByCategory[t.category] = (expenseByCategory[t.category] ?? 0) + t.amount;
    }

    // Grouping for Rincian Catatan by Date
    final Map<String, List<tx.Transaction>> groupedTransactions = {};
    for (var t in filteredTransactions) {
      final dateKey = DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(t.date);
      if (!groupedTransactions.containsKey(dateKey)) {
        groupedTransactions[dateKey] = [];
      }
      groupedTransactions[dateKey]!.add(t);
    }
    
    final sortedDateKeys = groupedTransactions.keys.toList()
      ..sort((a, b) {
        final tA = groupedTransactions[a]!.first.date;
        final tB = groupedTransactions[b]!.first.date;
        return tB.compareTo(tA);
      });

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      appBar: AppBar(
        title: Text(
          'Laporan Keuangan',
          style: AppTheme.headlineMd.copyWith(
            color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.share_rounded, color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant),
            onPressed: () => _showShareOptions(context, totalIncome, totalExpense, netProfit),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8).copyWith(bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Export Banner (from latest screenshot)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.positive.withValues(alpha: 0.05) : AppTheme.positive.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.positive.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.laptop_mac_rounded, color: AppTheme.positive, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Export PDF & Excel',
                        style: AppTheme.labelMd.copyWith(color: AppTheme.positive, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fitur Cetak Laporan PDF & Export Excel tersedia lengkap melalui Web Dashboard.',
                    textAlign: TextAlign.center,
                    style: AppTheme.labelSm.copyWith(color: isDark ? Colors.white70 : Colors.black54),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Hubungkan ke PC',
                        style: AppTheme.labelMd.copyWith(color: AppTheme.positive),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, color: AppTheme.positive, size: 16),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Pro Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: isDark ? Colors.white12 : Colors.black12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.lock_rounded, color: Colors.amber, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Menampilkan bulan ini saja',
                          style: AppTheme.labelMd.copyWith(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Upgrade Pro untuk pilih bulan bebas',
                          style: AppTheme.labelSm.copyWith(color: isDark ? Colors.white60 : Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    'Pro',
                    style: AppTheme.labelMd.copyWith(color: AppTheme.primary, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Period Selection Tabs
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              ),
              child: Row(
                children: ReportPeriod.values.map((period) {
                  final isSelected = _selectedPeriod == period;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedPeriod = period),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                        ),
                        child: Text(
                          _periodName(period),
                          textAlign: TextAlign.center,
                          style: AppTheme.labelMd.copyWith(
                            color: isSelected ? Colors.white : (isDark ? Colors.white60 : Colors.black54),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),

            // Date Navigation
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () => _changeDate(-1),
                  icon: const Icon(Icons.chevron_left_rounded, color: AppTheme.primary),
                ),
                Expanded(
                  child: Text(
                    _periodLabel(),
                    textAlign: TextAlign.center,
                    style: AppTheme.labelMd.copyWith(
                      color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _changeDate(1),
                  icon: const Icon(Icons.chevron_right_rounded, color: AppTheme.primary),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Summary Cards (Laba Bersih)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.positive.withValues(alpha: 0.05) : AppTheme.positive.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.positive.withValues(alpha: 0.1)),
              ),
              child: Column(
                children: [
                  Text(
                    'Laba Bersih',
                    style: AppTheme.labelMd.copyWith(color: isDark ? Colors.white70 : Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(netProfit),
                    style: AppTheme.headlineXL.copyWith(
                      color: AppTheme.positive,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pemasukan', style: AppTheme.labelSm.copyWith(color: isDark ? Colors.white60 : Colors.black54)),
                        const SizedBox(height: 4),
                        Text(formatRupiah(totalIncome), style: AppTheme.labelMd.copyWith(color: AppTheme.positive, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pengeluaran', style: AppTheme.labelSm.copyWith(color: isDark ? Colors.white60 : Colors.black54)),
                        const SizedBox(height: 4),
                        Text(formatRupiah(totalExpense), style: AppTheme.labelMd.copyWith(color: AppTheme.negative, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Income Categories
            if (incomeByCategory.isNotEmpty) ...[
              Text(
                'Pemasukan per Kategori',
                style: AppTheme.headlineMd.copyWith(
                  color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              ...incomeByCategory.entries.map((entry) {
                return _buildCategoryItem(provider, entry.key, entry.value, totalIncome, isDark, true);
              }),
              const SizedBox(height: 24),
            ],

            // Expense Categories
            if (expenseByCategory.isNotEmpty) ...[
              Text(
                'Pengeluaran per Kategori',
                style: AppTheme.headlineMd.copyWith(
                  color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              ...expenseByCategory.entries.map((entry) {
                return _buildCategoryItem(provider, entry.key, entry.value, totalExpense, isDark, false);
              }),
              const SizedBox(height: 32),
            ],

            // Rincian Catatan
            if (sortedDateKeys.isNotEmpty) ...[
              Text(
                'Rincian Catatan',
                style: AppTheme.headlineMd.copyWith(
                  color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 16),
              ...sortedDateKeys.map((dateStr) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_month_rounded, size: 16, color: AppTheme.negative),
                        const SizedBox(width: 8),
                        Text(
                          dateStr,
                          style: AppTheme.labelMd.copyWith(
                            color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...groupedTransactions[dateStr]!.map((t) => _buildTransactionDetailCard(provider, t, isDark)),
                    const SizedBox(height: 16),
                  ],
                );
              }),
            ],

            const SizedBox(height: 16),

            // Share Button
            GestureDetector(
              onTap: () => _showShareOptions(context, totalIncome, totalExpense, netProfit),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: isDark ? AppTheme.darkSurfaceBright : AppTheme.primary,
                  borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.share_rounded, color: isDark ? AppTheme.primaryLight : Colors.white, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      'Bagikan Laporan',
                      style: AppTheme.labelMd.copyWith(
                        color: isDark ? AppTheme.primaryLight : Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            Center(
              child: Text(
                'Powered by Install-In',
                style: AppTheme.labelSm.copyWith(
                  color: isDark ? AppTheme.darkOnSurfaceVariant.withValues(alpha: 0.5) : AppTheme.lightOnSurfaceVariant.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _periodName(ReportPeriod period) {
    switch (period) {
      case ReportPeriod.daily: return 'Harian';
      case ReportPeriod.weekly: return 'Mingguan';
      case ReportPeriod.monthly: return 'Bulanan';
      case ReportPeriod.custom: return 'Custom';
    }
  }

  Widget _buildCategoryItem(FinanceProvider provider,
      String categoryName, double amount, double total, bool isDark, bool isIncome) {
    final cat = provider.categories.firstWhere(
      (c) => c.name == categoryName,
      orElse: () => Category(id: '', name: categoryName, icon: 'more_horiz', color: '#8A2BE2'), 
    );

    final color = _parseColor(cat.color);
    final iconData = _getIconData(cat.icon);
    final percentage = total > 0 ? (amount / total) : 0.0;
    final pctString = '${(percentage * 100).toStringAsFixed(0)}%';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : AppTheme.primary.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(iconData, color: color, size: 22),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  categoryName,
                  style: AppTheme.labelMd.copyWith(
                    color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                    fontSize: 16,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatRupiah(amount),
                    style: AppTheme.labelMd.copyWith(
                      color: isIncome ? AppTheme.positive : AppTheme.negative,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    pctString,
                    style: AppTheme.labelSm.copyWith(
                      color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage,
              backgroundColor: color.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(isIncome ? AppTheme.positive : AppTheme.negative),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionDetailCard(FinanceProvider provider, tx.Transaction transaction, bool isDark) {
    final cat = provider.categories.firstWhere(
      (c) => c.name == transaction.category,
      orElse: () => Category(id: '', name: transaction.category, icon: 'more_horiz', color: '#8A2BE2'), 
    );

    final color = _parseColor(cat.color);
    final iconData = _getIconData(cat.icon);
    final timeStr = DateFormat('HH:mm').format(transaction.date);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.08) : AppTheme.primary.withValues(alpha: 0.1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(iconData, color: color, size: 22),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.category,
                  style: AppTheme.labelMd.copyWith(
                    color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                if (transaction.description.isNotEmpty) ...[
                  Text(
                    transaction.description,
                    style: AppTheme.labelSm.copyWith(
                      color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
                Text(
                  timeStr,
                  style: AppTheme.labelSm.copyWith(
                    color: isDark ? AppTheme.darkOnSurfaceVariant.withValues(alpha: 0.6) : AppTheme.lightOnSurfaceVariant.withValues(alpha: 0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${transaction.isIncome ? '+' : '-'}${formatRupiah(transaction.amount)}',
            style: AppTheme.labelMd.copyWith(
              color: transaction.isIncome ? AppTheme.positive : AppTheme.negative,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  void _showShareOptions(
      BuildContext context, double totalIncome, double totalExpense, double netProfit) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Bagikan Laporan',
                  style: AppTheme.headlineMd.copyWith(
                      fontSize: 18,
                      color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface)),
              const SizedBox(height: 24),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFF25D366),
                  child: Icon(Icons.chat_bubble, color: Colors.white, size: 20),
                ),
                title: Text('WhatsApp', style: AppTheme.labelMd.copyWith(color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface)),
                onTap: () {
                  Navigator.pop(ctx);
                  _shareViaWhatsApp(totalIncome, totalExpense, netProfit);
                },
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.share, color: AppTheme.primary, size: 20),
                ),
                title: Text('Aplikasi Lain', style: AppTheme.labelMd.copyWith(color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface)),
                onTap: () {
                  Navigator.pop(ctx);
                  _shareGeneral(totalIncome, totalExpense, netProfit);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _buildReportText(double totalIncome, double totalExpense, double netProfit) {
    final period = _periodLabel();
    return '''📊 *Laporan Keuangan*
Periode: $period

💰 Pemasukan: ${formatRupiah(totalIncome)}
💸 Pengeluaran: ${formatRupiah(totalExpense)}
━━━━━━━━━━━━━━━━━━
${netProfit >= 0 ? '✅' : '❌'} Laba Bersih: ${netProfit < 0 ? '-' : ''}${formatRupiah(netProfit.abs())}

_Dikirim dari Aplikasi Keuangan Saya_''';
  }

  Future<void> _shareViaWhatsApp(
      double totalIncome, double totalExpense, double netProfit) async {
    final text = _buildReportText(totalIncome, totalExpense, netProfit);
    final encodedText = Uri.encodeComponent(text);
    final url = Uri.parse('https://wa.me/?text=$encodedText');

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('WhatsApp tidak ditemukan'),
            backgroundColor: AppTheme.negative,
          ),
        );
      }
    }
  }

  Future<void> _shareGeneral(
      double totalIncome, double totalExpense, double netProfit) async {
    final text = _buildReportText(totalIncome, totalExpense, netProfit);
    await SharePlus.instance.share(ShareParams(text: text));
  }
}
