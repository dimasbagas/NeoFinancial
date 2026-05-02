import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/goal.dart';
import '../providers/provider.dart';
import '../utils/formatters.dart';
import '../theme/app_theme.dart';

class GoalManagementScreen extends StatelessWidget {
  const GoalManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('TARGET TABUNGAN'),
        centerTitle: true,
      ),
      body: provider.goals.isEmpty
          ? Center(
              child: GlassCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.track_changes_rounded, size: 64, color: AppTheme.positive),
                    const SizedBox(height: 16),
                    Text(
                      'Belum ada target.\nApa impianmu hari ini?',
                      textAlign: TextAlign.center,
                      style: AppTheme.bodyLg.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              itemCount: provider.goals.length,
              itemBuilder: (context, index) {
                final goal = provider.goals[index];
                final progress = goal.targetAmount > 0 ? goal.savedAmount / goal.targetAmount : 0.0;
                
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: GlassCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(goal.name, style: AppTheme.headlineSm.copyWith(fontWeight: FontWeight.bold)),
                            IconButton(
                              icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.negative),
                              onPressed: () => _deleteGoal(context, provider, goal.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Terkumpul', style: AppTheme.labelSm.copyWith(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
                                Text(formatRupiah(goal.savedAmount), style: AppTheme.bodyMd.copyWith(fontWeight: FontWeight.bold, color: AppTheme.positive)),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Target', style: AppTheme.labelSm.copyWith(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
                                Text(formatRupiah(goal.targetAmount), style: AppTheme.bodyMd.copyWith(fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            minHeight: 12,
                            backgroundColor: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05),
                            valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.positive),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${(progress * 100).toStringAsFixed(1)}%',
                            style: AppTheme.labelMd.copyWith(fontWeight: FontWeight.bold, color: AppTheme.positive),
                          ),
                        ),
                        const SizedBox(height: 20),
                        PrimaryButton(
                          label: 'TAMBAH TABUNGAN',
                          onPressed: () => _showAddMoneyDialog(context, provider, goal),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddGoalDialog(context, provider),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context, FinanceProvider provider) {
    final nameController = TextEditingController();
    final targetController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('Buat Target Tabungan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nama Target (misal: Beli Laptop)'),
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: targetController,
              decoration: const InputDecoration(labelText: 'Target Jumlah (Rp)'),
              keyboardType: TextInputType.number,
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('BATAL', style: TextStyle(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
          ),
          PrimaryButton(
            label: 'SIMPAN',
            width: 100,
            onPressed: () {
              if (nameController.text.isNotEmpty && targetController.text.isNotEmpty) {
                final goal = Goal(
                  id: const Uuid().v4(),
                  name: nameController.text,
                  targetAmount: double.parse(targetController.text),
                  savedAmount: 0,
                  color: '#6200EE',
                  icon: 'star',
                );
                provider.addGoal(goal);
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  void _showAddMoneyDialog(BuildContext context, FinanceProvider provider, Goal goal) {
    final amountController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: Text('Menabung: ${goal.name}'),
        content: TextField(
          controller: amountController,
          decoration: const InputDecoration(labelText: 'Jumlah Setoran (Rp)'),
          keyboardType: TextInputType.number,
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('BATAL', style: TextStyle(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
          ),
          PrimaryButton(
            label: 'TAMBAH',
            width: 100,
            onPressed: () {
              if (amountController.text.isNotEmpty) {
                final newAmount = goal.savedAmount + double.parse(amountController.text);
                provider.updateGoal(Goal(
                  id: goal.id,
                  name: goal.name,
                  targetAmount: goal.targetAmount,
                  savedAmount: newAmount,
                  deadline: goal.deadline,
                  color: goal.color,
                  icon: goal.icon,
                ));
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  void _deleteGoal(BuildContext context, FinanceProvider provider, String id) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
        title: const Text('Hapus Target'),
        content: const Text('Yakin ingin membatalkan target tabungan ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: TextStyle(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
          ),
          TextButton(
            onPressed: () {
              provider.deleteGoal(id);
              Navigator.pop(context);
            },
            child: const Text('Hapus', style: TextStyle(color: AppTheme.negative, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

