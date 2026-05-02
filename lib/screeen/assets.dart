import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/provider.dart';
import '../models/assets.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class AssetsScreen extends StatefulWidget {
  const AssetsScreen({super.key});

  @override
  State<AssetsScreen> createState() => _AssetsScreenState();
}

class _AssetsScreenState extends State<AssetsScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('DAFTAR ASET'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: provider.assets.isEmpty
            ? Center(
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.account_balance_rounded, size: 64, color: AppTheme.secondary),
                      const SizedBox(height: 16),
                      Text(
                        'Belum ada aset.\nMulai menabung sekarang!',
                        textAlign: TextAlign.center,
                        style: AppTheme.bodyLg.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                itemCount: provider.assets.length,
                itemBuilder: (context, index) {
                  final asset = provider.assets[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      onTap: () => _showAssetDialog(context, provider, asset: asset),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            ),
                            child: const Icon(Icons.diamond_rounded, color: Colors.amber),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  asset.name,
                                  style: AppTheme.bodyLg.copyWith(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${asset.type} • ${asset.description}',
                                  style: AppTheme.labelSm.copyWith(
                                    color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                formatRupiah(asset.value),
                                style: AppTheme.bodyMd.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.positive,
                                ),
                              ),
                              const SizedBox(height: 4),
                              GestureDetector(
                                onTap: () => _deleteAsset(context, provider, asset.id),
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
        onPressed: () => _showAssetDialog(context, provider),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAssetDialog(BuildContext context, FinanceProvider provider, {Asset? asset}) {
    final isEditing = asset != null;
    final nameController = TextEditingController(text: isEditing ? asset.name : '');
    final valueController = TextEditingController(text: isEditing ? asset.value.toStringAsFixed(0) : '');
    final typeController = TextEditingController(text: isEditing ? asset.type : '');
    final descController = TextEditingController(text: isEditing ? asset.description : '');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
          title: Text(isEditing ? 'Edit Aset' : 'Tambah Aset'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Nama Aset'),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: valueController,
                  decoration: const InputDecoration(labelText: 'Nilai (Rp)'),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: typeController,
                  decoration: const InputDecoration(labelText: 'Jenis Aset'),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Deskripsi Singkat'),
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
                final value = double.tryParse(valueController.text) ?? 0;
                final type = typeController.text.trim();
                final desc = descController.text.trim();
                if (name.isNotEmpty && value > 0 && type.isNotEmpty) {
                  if (isEditing) await provider.deleteAsset(asset.id);
                  await provider.addAsset(Asset(
                    id: isEditing ? asset.id : DateTime.now().toString(),
                    name: name,
                    value: value,
                    type: type,
                    description: desc,
                  ));
                  if (context.mounted) Navigator.of(context).pop();
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteAsset(BuildContext context, FinanceProvider provider, String id) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
          title: const Text('Hapus Aset'),
          content: const Text('Yakin ingin menghilangkan riwayat aset ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal', style: TextStyle(color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant)),
            ),
            TextButton(
              onPressed: () async {
                await provider.deleteAsset(id);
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