import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'notes.dart';
import 'liabilities.dart';
import 'assets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'goal_management.dart';
import 'share_report.dart';
import 'category_management.dart';
import '../theme/app_theme.dart';
import '../theme/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _exportDatabase(BuildContext context, String dbName) async {
    try {
      final dbPath = await getDatabasesPath();
      final path = p.join(dbPath, dbName);
      
      // Actual file sharing:
      await SharePlus.instance.share(ShareParams(files: [XFile(path)], text: 'Database Backup: $dbName'));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal ekspor database: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark ? AppTheme.bgGradientDark : null,
          color: isDark ? null : AppTheme.lightBg,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_rounded),
                      onPressed: () => Navigator.pop(context),
                      color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Pengaturan',
                      style: AppTheme.headlineMd.copyWith(
                        color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  children: [
                    _buildSectionHeader('USAHA & AKUN', isDark),
                    _buildSettingItem(
                      icon: Icons.store_rounded,
                      title: 'Profil Usaha',
                      subtitle: 'Atur nama dan identitas usaha Anda',
                      iconColor: AppTheme.primaryContainer,
                      isDark: isDark,
                      onTap: () {},
                      showChevron: true,
                    ),
                    _buildSettingItem(
                      icon: Icons.account_balance_wallet_rounded,
                      title: 'Saldo Awal',
                      subtitle: 'Sesuaikan saldo saat ini',
                      iconColor: AppTheme.secondaryContainer,
                      isDark: isDark,
                      onTap: () {},
                      showChevron: true,
                    ),

                    const SizedBox(height: 24),
                    _buildSectionHeader('TEMA APLIKASI', isDark),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildThemeCard('Sistem', Icons.brightness_auto_rounded, themeProvider.themeMode == ThemeMode.system, () => themeProvider.setThemeMode(ThemeMode.system), isDark)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildThemeCard('Terang', Icons.wb_sunny_rounded, themeProvider.themeMode == ThemeMode.light, () => themeProvider.setThemeMode(ThemeMode.light), isDark)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildThemeCard('Gelap', Icons.nightlight_round, themeProvider.themeMode == ThemeMode.dark, () => themeProvider.setThemeMode(ThemeMode.dark), isDark)),
                      ],
                    ),

                    const SizedBox(height: 32),
                    _buildSectionHeader('MANAJEMEN DATA', isDark),
                    _buildSettingItem(
                      icon: Icons.category_rounded,
                      title: 'Kategori Transaksi',
                      subtitle: 'Kelola kategori pemasukan & pengeluaran',
                      iconColor: AppTheme.primaryContainer,
                      isDark: isDark,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryManagementScreen())),
                      showChevron: true,
                    ),
                    _buildSettingItem(
                      icon: Icons.track_changes_rounded,
                      title: 'Target Keuangan',
                      subtitle: 'Pantau pencapaian tabungan Anda',
                      iconColor: AppTheme.tertiaryContainer,
                      isDark: isDark,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalManagementScreen())),
                      showChevron: true,
                    ),
                    _buildSettingItem(
                      icon: Icons.diamond_rounded,
                      title: 'Aset & Harta',
                      subtitle: 'Kelola aset berharga Anda',
                      iconColor: Colors.amber,
                      isDark: isDark,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AssetsScreen())),
                      showChevron: true,
                    ),
                    _buildSettingItem(
                      icon: Icons.money_off_rounded,
                      title: 'Hutang & Piutang',
                      subtitle: 'Catat pinjaman dan tagihan',
                      iconColor: AppTheme.negative,
                      isDark: isDark,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LiabilitiesScreen())),
                      showChevron: true,
                    ),
                    _buildSettingItem(
                      icon: Icons.note_alt_rounded,
                      title: 'Catatan Keuangan',
                      subtitle: 'Tulis memo atau pengingat penting',
                      iconColor: Colors.teal,
                      isDark: isDark,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotesScreen())),
                      showChevron: true,
                    ),

                    const SizedBox(height: 32),
                    _buildSectionHeader('LAPORAN & CADANGAN', isDark),
                    _buildSettingItem(
                      icon: Icons.share_rounded,
                      title: 'Bagikan Laporan',
                      subtitle: 'Ekspor laporan ke PDF/Excel',
                      iconColor: AppTheme.secondaryContainer,
                      isDark: isDark,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShareReportScreen())),
                      showChevron: true,
                    ),
                    _buildSettingItem(
                      icon: Icons.backup_rounded,
                      title: 'Cadangkan Data (SQL)',
                      subtitle: 'Simpan file database ke perangkat',
                      iconColor: Colors.blueGrey,
                      isDark: isDark,
                      onTap: () => _exportDatabase(context, 'finance.db'),
                      showChevron: true,
                    ),

                    const SizedBox(height: 32),
                    _buildSectionHeader('KEAMANAN', isDark),
                    _buildSettingItem(
                      icon: Icons.lock_rounded,
                      title: 'PIN Keamanan',
                      subtitle: 'Lindungi akses aplikasi Anda',
                      iconColor: AppTheme.primaryContainer,
                      isDark: isDark,
                      onTap: () {},
                      trailingText: 'Aktif',
                      trailingColor: AppTheme.positive,
                      showChevron: true,
                    ),
                    _buildSettingItem(
                      icon: Icons.fingerprint_rounded,
                      title: 'Biometrik',
                      subtitle: 'Masuk lebih cepat dengan sidik jari',
                      iconColor: AppTheme.secondaryContainer,
                      isDark: isDark,
                      onTap: () {},
                      showSwitch: true,
                      switchValue: true,
                    ),

                    const SizedBox(height: 40),
                    PrimaryButton(
                      label: 'KELUAR (LOGOUT)',
                      onPressed: () => AuthService().logout(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: AppTheme.labelMd.copyWith(
          color: isDark ? AppTheme.primaryLight : AppTheme.primaryContainer,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildThemeCard(String label, IconData icon, bool isSelected, VoidCallback onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected 
              ? AppTheme.primaryContainer.withValues(alpha: 0.2) 
              : (isDark ? AppTheme.darkSurfaceHigh : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryContainer : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05)),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon, 
              color: isSelected ? AppTheme.primaryLight : (isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant),
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTheme.labelSm.copyWith(
                color: isSelected ? AppTheme.primaryLight : (isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required bool isDark,
    required VoidCallback onTap,
    bool showEditIcon = false,
    bool showChevron = false,
    bool showSwitch = false,
    bool switchValue = false,
    String? trailingText,
    Color? trailingColor,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.labelMd.copyWith(
                        color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTheme.bodyMd.copyWith(
                        color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailingText != null) ...[
                Text(
                  trailingText,
                  style: AppTheme.labelSm.copyWith(
                    color: trailingColor ?? AppTheme.primaryLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (showEditIcon)
                Icon(Icons.edit_rounded, color: AppTheme.primaryContainer, size: 20),
              if (showChevron)
                Icon(Icons.chevron_right_rounded, color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant, size: 20),
              if (showSwitch)
                Switch(
                  value: switchValue,
                  onChanged: (v) {},
                  activeThumbColor: AppTheme.primaryContainer,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
