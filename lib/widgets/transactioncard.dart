import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../models/transaction.dart' as tx;
import '../providers/provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class AmountText extends StatelessWidget {
  final double amount;
  final bool isIncome;
  final TextStyle? style;

  const AmountText({
    super.key,
    required this.amount,
    required this.isIncome,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      '${isIncome ? '+' : '-'} ${formatRupiah(amount)}',
      style: (style ?? const TextStyle()).copyWith(
        color: isIncome ? AppTheme.positive : AppTheme.negative,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

class TransactionCard extends StatelessWidget {
  final tx.Transaction transaction;

  const TransactionCard({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          gradient: AppTheme.expenseGradient,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 28),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: isDark ? AppTheme.darkSurfaceHigh : AppTheme.lightSurfaceHigh,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              side: BorderSide(
                color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.2),
              ),
            ),
            title: Text(
              'Hapus Transaksi',
              style: AppTheme.headlineMd.copyWith(
                color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                fontSize: 18,
              ),
            ),
            content: Text(
              'Yakin ingin menghapus transaksi ini?',
              style: AppTheme.bodyMd.copyWith(
                color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Batal', style: AppTheme.labelMd.copyWith(color: AppTheme.primary)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.negative,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text('Hapus', style: AppTheme.labelMd.copyWith(color: Colors.white)),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) {
        Provider.of<FinanceProvider>(context, listen: false).deleteTransaction(transaction.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Transaksi dihapus',
              style: AppTheme.labelMd.copyWith(color: Colors.white),
            ),
            backgroundColor: isDark ? AppTheme.darkSurfaceHigh : AppTheme.lightOnSurface,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
          ),
        );
      },
      child: GestureDetector(
        onTap: () => _showTransactionDetail(context, isDark),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.08) : AppTheme.primary.withValues(alpha: 0.1),
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: transaction.isIncome
                    ? AppTheme.positive.withValues(alpha: 0.15)
                    : AppTheme.negative.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                transaction.isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                color: transaction.isIncome ? AppTheme.positive : AppTheme.negative,
                size: 20,
              ),
            ),
            title: Text(
              transaction.description.isEmpty ? transaction.category : transaction.description,
              style: AppTheme.labelMd.copyWith(
                color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                fontSize: 15,
              ),
            ),
            subtitle: Text(
              '${transaction.category} • ${transaction.date.toString().split(' ')[0]}',
              style: AppTheme.labelSm.copyWith(
                color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
              ),
            ),
            trailing: AmountText(
              amount: transaction.amount,
              isIncome: transaction.isIncome,
              style: AppTheme.labelMd.copyWith(fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }

  void _showTransactionDetail(BuildContext context, bool isDark) {
    final provider = Provider.of<FinanceProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXl)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.darkSurface : AppTheme.lightSurface).withValues(alpha: 0.85),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXl)),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 48,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: transaction.isIncome
                          ? AppTheme.positive.withValues(alpha: 0.15)
                          : AppTheme.negative.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                    ),
                    child: Text(
                      transaction.isIncome ? 'PEMASUKAN' : 'PENGELUARAN',
                      style: AppTheme.labelSm.copyWith(
                        color: transaction.isIncome ? AppTheme.positive : AppTheme.negative,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AmountText(
                    amount: transaction.amount,
                    isIncome: transaction.isIncome,
                    style: AppTheme.headlineXL.copyWith(fontSize: 32),
                  ),
                  const SizedBox(height: 28),
                  _detailRow('Kategori', transaction.category, isDark),
                  _detailRow('Tanggal', transaction.date.toString().split(' ')[0], isDark),
                  _detailRow('Deskripsi', transaction.description.isEmpty ? '-' : transaction.description, isDark),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.negative.withValues(alpha: 0.15),
                        foregroundColor: AppTheme.negative,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          side: BorderSide(color: AppTheme.negative.withValues(alpha: 0.3)),
                        ),
                      ),
                      onPressed: () async {
                        Navigator.pop(context);
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: isDark ? AppTheme.darkSurfaceHigh : AppTheme.lightSurfaceHigh,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.radiusLg),
                              side: BorderSide(
                                color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.2),
                              ),
                            ),
                            title: Text(
                              'Hapus Transaksi',
                              style: AppTheme.headlineMd.copyWith(
                                color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                                fontSize: 18,
                              ),
                            ),
                            content: Text(
                              'Yakin ingin menghapus transaksi ini?',
                              style: AppTheme.bodyMd.copyWith(
                                color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(false),
                                child: Text('Batal', style: AppTheme.labelMd.copyWith(color: AppTheme.primary)),
                              ),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.negative,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                  ),
                                ),
                                onPressed: () => Navigator.of(context).pop(true),
                                child: Text('Hapus', style: AppTheme.labelMd.copyWith(color: Colors.white)),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await provider.deleteTransaction(transaction.id);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Transaksi dihapus',
                                  style: AppTheme.labelMd.copyWith(color: Colors.white),
                                ),
                                backgroundColor: isDark ? AppTheme.darkSurfaceHigh : AppTheme.lightOnSurface,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusMd)),
                              ),
                            );
                          }
                        }
                      },
                      child: Text(
                        'HAPUS TRANSAKSI',
                        style: AppTheme.labelMd.copyWith(
                          color: AppTheme.negative,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppTheme.bodyMd.copyWith(
                color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.labelMd.copyWith(
                color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
