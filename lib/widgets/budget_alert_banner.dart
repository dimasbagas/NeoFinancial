import 'package:flutter/material.dart';
import '../providers/provider.dart';
import '../models/budget.dart';
import '../utils/formatters.dart';
import '../theme/app_theme.dart';

class BudgetAlertBanner extends StatelessWidget {
  final FinanceProvider provider;

  const BudgetAlertBanner({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    final alerts = provider.alertBudgets;
    if (alerts.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.warning_amber_rounded, size: 20, color: AppTheme.secondary),
            const SizedBox(width: 8),
            Text(
              'Peringatan Budget',
              style: AppTheme.headlineMd.copyWith(
                color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...alerts.map((budget) => _BudgetAlertCard(budget: budget, provider: provider, isDark: isDark)),
      ],
    );
  }
}

class _BudgetAlertCard extends StatelessWidget {
  final Budget budget;
  final FinanceProvider provider;
  final bool isDark;

  const _BudgetAlertCard({required this.budget, required this.provider, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final percent = provider.getBudgetUsagePercent(budget);
    final used = provider.getBudgetUsedAmount(budget);
    final isExceeded = percent >= 100;

    final categoryName = provider.categories
        .firstWhere(
          (c) => c.id == budget.categoryId,
          orElse: () => provider.categories.isNotEmpty
              ? provider.categories.first
              : throw Exception('No categories'),
        )
        .name;

    final color = isExceeded ? AppTheme.negative : AppTheme.secondary;
    final icon = isExceeded ? Icons.error_outline_rounded : Icons.info_outline_rounded;
    final statusText = isExceeded ? 'Melewati Batas' : 'Hampir Habis';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    categoryName,
                    style: AppTheme.labelMd.copyWith(color: color, fontSize: 15),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                ),
                child: Text(
                  statusText,
                  style: AppTheme.labelSm.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Terpakai: ${formatCurrency(used)}',
                style: AppTheme.labelSm.copyWith(
                  color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                ),
              ),
              Text(
                'Batas: ${formatCurrency(budget.amount)}',
                style: AppTheme.labelSm.copyWith(
                  color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                ),
              ),
              Text(
                '${percent.toStringAsFixed(0)}%',
                style: AppTheme.labelMd.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
