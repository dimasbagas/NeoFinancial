import os

file_path = 'lib/screeen/setting.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# Add imports
content = content.replace("import '../utils/formatters.dart';", "import '../utils/formatters.dart';\nimport 'package:share_plus/share_plus.dart';\nimport 'package:sqflite/sqflite.dart';\nimport 'package:path/path.dart' as p;")

# Add Export Method and Menu UI
export_method = """
  Future<void> _exportDatabase(BuildContext context, String dbName) async {
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, dbName);
      
      final result = await Share.shareXFiles(
        [XFile(path)],
        text: 'Backup Database Keuangan ($dbName)',
      );
      
      if (result.status == ShareResultStatus.success) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Database berhasil diekspor!')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor database: $e')),
        );
      }
    }
  }

  @override
"""
content = content.replace("  @override", export_method, 1)

menu_item_target = """              _buildMenuBlock(
                icon: Icons.note_alt_rounded,"""
menu_item_replacement = """              _buildMenuBlock(
                icon: Icons.share_rounded,
                title: 'Backup / Export',
                subtitle: 'Kirim file database (.db)',
                color: Colors.cyanAccent.shade100,
                onTap: () => _exportDatabase(context, provider.dbName),
              ),
              _buildMenuBlock(
                icon: Icons.note_alt_rounded,"""
content = content.replace(menu_item_target, menu_item_replacement)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
