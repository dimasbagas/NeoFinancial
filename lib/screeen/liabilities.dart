import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/provider.dart';
import '../models/liabilities.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class LiabilitiesScreen extends StatefulWidget {
  const LiabilitiesScreen({super.key});

  @override
  State<LiabilitiesScreen> createState() => _LiabilitiesScreenState();
}

class _LiabilitiesScreenState extends State<LiabilitiesScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('LIABILITIES & CICILAN'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: provider.liabilities.isEmpty
            ? Center(
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline_rounded, size: 64, color: AppTheme.positive),
                      const SizedBox(height: 16),
                      Text(
                        'Bebas hutang!\nBelum ada tagihan aktif.',
                        textAlign: TextAlign.center,
                        style: AppTheme.bodyLg.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                itemCount: provider.liabilities.length,
                itemBuilder: (context, index) {
                  final liability = provider.liabilities[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.negative.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            ),
                            child: const Icon(Icons.credit_card_rounded, color: AppTheme.negative),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  liability.name,
                                  style: AppTheme.bodyLg.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${liability.type} • Jatuh Tempo: ${liability.dueDate.toString().split(' ')[0]}',
                                  style: AppTheme.labelSm.copyWith(
                                    color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatRupiah(liability.amount),
                                style: AppTheme.bodyMd.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.negative,
                                ),
                              ),
                              const SizedBox(height: 4),
                              GestureDetector(
                                onTap: () => _deleteLiability(context, provider, liability.id),
                                child: Icon(Icons.delete_outline_rounded, color: AppTheme.negative.withValues(alpha: 0.6), size: 20),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        onPressed: () => _showLiabilityDialog(context, provider),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showLiabilityDialog(
    BuildContext context,
    FinanceProvider provider, {
    Liability? liability,
  }) {
    final isEditing = liability != null;
    final nameController = TextEditingController(text: isEditing ? liability.name : '');
    final amountController = TextEditingController(text: isEditing ? liability.amount.toStringAsFixed(0) : '');
    final typeController = TextEditingController(text: isEditing ? liability.type : '');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
          title: Text(isEditing ? 'Edit Beban' : 'Tambah Cicilan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama Tagihan'),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  decoration: const InputDecoration(labelText: 'Nominal (Rp)'),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: typeController,
                  decoration: const InputDecoration(labelText: 'Jenis (misal: Cicilan, Hutang)'),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
            ),
            PrimaryButton(
              label: isEditing ? 'SIMPAN' : 'TAMBAH',
              width: 120,
              onPressed: () async {
                final name = nameController.text.trim();
                final amount = double.tryParse(amountController.text) ?? 0;
                final type = typeController.text.trim();
                if (name.isNotEmpty && amount > 0 && type.isNotEmpty) {
                  if (isEditing) {
                    await provider.deleteLiability(liability.id);
                  }
                  final newLiability = Liability(
                    id: isEditing ? liability.id : DateTime.now().toString(),
                    name: name,
                    amount: amount,
                    dueDate: isEditing ? liability.dueDate : DateTime.now().add(const Duration(days: 30)),
                    type: type,
                  );
                  await provider.addLiability(newLiability);
                  if (context.mounted) Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteLiability(BuildContext context, FinanceProvider provider, String id) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
          title: const Text('Hapus Tagihan'),
          content: const Text('Anda yakin tagihan ini sudah lunas atau mau dihapus?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
            ),
            TextButton(
              onPressed: () async {
                await provider.deleteLiability(id);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Hapus', style: TextStyle(color: AppTheme.negative, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}

