import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/provider.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';

// Icon mapping helper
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

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final expenseCategories =
        provider.categories.where((c) => !c.isIncome).toList();
    final incomeCategories =
        provider.categories.where((c) => c.isIncome).toList();

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      appBar: AppBar(
        title: const Text('Kelola Kategori'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.primary,
          indicatorWeight: 3,
          labelColor: AppTheme.primary,
          unselectedLabelColor: isDark
              ? AppTheme.darkOnSurfaceVariant
              : AppTheme.lightOnSurfaceVariant,
          labelStyle: AppTheme.labelMd.copyWith(fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryList(expenseCategories, provider, isDark),
          _buildCategoryList(incomeCategories, provider, isDark),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        onPressed: () => _showAddCategoryDialog(context, provider),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildCategoryList(
      List<Category> categories, FinanceProvider provider, bool isDark) {
    if (categories.isEmpty) {
      return Center(
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.category_rounded,
                  size: 64, color: AppTheme.secondary),
              const SizedBox(height: 16),
              Text(
                'Belum ada kategori.\nTambahkan yang pertama!',
                textAlign: TextAlign.center,
                style: AppTheme.bodyLg.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        final catColor = _parseColor(category.color);

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: GlassCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              leading: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: catColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                ),
                child: Icon(_getIconData(category.icon),
                    color: catColor, size: 24),
              ),
              title: Text(
                category.name,
                style: AppTheme.bodyLg.copyWith(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                'Kategori bawaan',
                style: AppTheme.labelSm.copyWith(
                    color: isDark
                        ? AppTheme.darkOnSurfaceVariant
                        : AppTheme.lightOnSurfaceVariant),
              ),
              trailing: IconButton(
                icon: Icon(Icons.delete_outline_rounded,
                    color: AppTheme.negative.withValues(alpha: 0.6)),
                onPressed: () => _deleteCategory(context, provider, category),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddCategoryDialog(
      BuildContext context, FinanceProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddCategorySheet(
        provider: provider,
        initialIsIncome: _tabController.index == 1,
      ),
    );
  }

  void _deleteCategory(
      BuildContext context, FinanceProvider provider, Category category) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusLg)),
          title: const Text('Hapus Kategori'),
          content: Text(
            'Semua transaksi dengan kategori "${category.name}" tetap ada.\nYakin ingin menghapus?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Batal',
                  style: TextStyle(
                      color: isDark
                          ? AppTheme.darkOnSurfaceVariant
                          : AppTheme.lightOnSurfaceVariant)),
            ),
            TextButton(
              onPressed: () async {
                await provider.deleteCategory(category.id);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Hapus',
                  style: TextStyle(
                      color: AppTheme.negative, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}

// ============================================================
// ADD CATEGORY BOTTOM SHEET
// ============================================================
class _AddCategorySheet extends StatefulWidget {
  final FinanceProvider provider;
  final bool initialIsIncome;

  const _AddCategorySheet({
    required this.provider,
    required this.initialIsIncome,
  });

  @override
  State<_AddCategorySheet> createState() => _AddCategorySheetState();
}

class _AddCategorySheetState extends State<_AddCategorySheet> {
  final _nameController = TextEditingController();
  late bool _isIncome;
  int _selectedColorIndex = 0;
  int _selectedIconIndex = 0;

  static const _colors = [
    '#7C3AED', // violet
    '#3B82F6', // blue
    '#06B6D4', // cyan
    '#10B981', // emerald
    '#84CC16', // lime
    '#22C55E', // green
    '#F59E0B', // amber
  ];

  static const _expenseIcons = [
    'shopping_cart',
    'shopping_bag',
    'people',
    'bolt',
    'local_shipping',
    'home',
    'phone_android',
    'pets',
    'build',
    'water_drop',
    'wifi',
    'spa',
    'more_horiz',
    'savings',
    'play_circle',
    'star',
    'favorite',
    'flag',
    'bookmark',
    'work',
  ];

  static const _incomeIcons = [
    'account_balance',
    'camera',
    'shopping_bag',
    'home',
    'trending_up',
    'storefront',
    'event',
    'settings',
    'restaurant_menu',
    'local_library',
    'museum',
    'attach_money',
    'card_giftcard',
    'paid',
    'star',
    'favorite',
    'flag',
    'bookmark',
    'work',
    'school',
  ];

  @override
  void initState() {
    super.initState();
    _isIncome = widget.initialIsIncome;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  List<String> get _currentIcons => _isIncome ? _incomeIcons : _expenseIcons;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedColor = _parseColor(_colors[_selectedColorIndex]);
    final selectedIcon = _getIconData(_currentIcons[_selectedIconIndex]);

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Text('Kategori Baru',
                style: AppTheme.headlineMd
                    .copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            // Toggle: Pengeluaran / Pemasukan
            Container(
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.darkSurfaceHigh
                    : AppTheme.lightSurfaceHigh,
                borderRadius: BorderRadius.circular(AppTheme.radiusFull),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _isIncome = false;
                        _selectedIconIndex = 0;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient:
                              !_isIncome ? AppTheme.primaryGradient : null,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: Center(
                          child: Text(
                            'Pengeluaran',
                            style: AppTheme.labelMd.copyWith(
                              color: !_isIncome
                                  ? Colors.white
                                  : (isDark
                                      ? AppTheme.darkOnSurfaceVariant
                                      : AppTheme.lightOnSurfaceVariant),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _isIncome = true;
                        _selectedIconIndex = 0;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient:
                              _isIncome ? AppTheme.primaryGradient : null,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: Center(
                          child: Text(
                            'Pemasukan',
                            style: AppTheme.labelMd.copyWith(
                              color: _isIncome
                                  ? Colors.white
                                  : (isDark
                                      ? AppTheme.darkOnSurfaceVariant
                                      : AppTheme.lightOnSurfaceVariant),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Preview card
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
              decoration: BoxDecoration(
                color: selectedColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(AppTheme.radiusLg),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: selectedColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    ),
                    child: Icon(selectedIcon, color: selectedColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    _nameController.text.isEmpty
                        ? 'Nama Kategori'
                        : _nameController.text,
                    style: AppTheme.bodyLg.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _nameController.text.isEmpty
                          ? (isDark
                              ? AppTheme.darkOnSurfaceVariant
                              : AppTheme.lightOnSurfaceVariant)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Name input
            TextField(
              controller: _nameController,
              maxLength: 30,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Nama Kategori',
                counterText: '',
              ),
              style: TextStyle(color: isDark ? Colors.white : Colors.black),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${_nameController.text.length}/30',
                style: AppTheme.labelSm.copyWith(
                    color: isDark
                        ? AppTheme.darkOnSurfaceVariant
                        : AppTheme.lightOnSurfaceVariant),
              ),
            ),
            const SizedBox(height: 24),

            // Color picker
            Text('Warna',
                style: AppTheme.labelMd
                    .copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(_colors.length, (index) {
                final color = _parseColor(_colors[index]);
                final isSelected = _selectedColorIndex == index;
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedColorIndex = index),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: isSelected
                          ? Border.all(color: Colors.white, width: 3)
                          : null,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.5),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              )
                            ]
                          : null,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white,
                            size: 20)
                        : null,
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),

            // Icon picker
            Text('Ikon',
                style: AppTheme.labelMd
                    .copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: _currentIcons.length,
              itemBuilder: (context, index) {
                final isSelected = _selectedIconIndex == index;
                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedIconIndex = index),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? selectedColor.withValues(alpha: 0.15)
                          : (isDark
                              ? AppTheme.darkSurfaceHigh
                              : AppTheme.lightSurfaceHigh),
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusMd),
                      border: isSelected
                          ? Border.all(
                              color: selectedColor, width: 2)
                          : null,
                    ),
                    child: Icon(
                      _getIconData(_currentIcons[index]),
                      color: isSelected
                          ? selectedColor
                          : (isDark
                              ? AppTheme.darkOnSurfaceVariant
                              : AppTheme.lightOnSurfaceVariant),
                      size: 24,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Batal',
                    style: TextStyle(
                        color: isDark
                            ? AppTheme.darkOnSurfaceVariant
                            : AppTheme.lightOnSurfaceVariant,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 16),
                PrimaryButton(
                  label: 'Simpan',
                  width: 120,
                  onPressed: _nameController.text.trim().isNotEmpty
                      ? () async {
                          final category = Category(
                            id: DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                            name: _nameController.text.trim(),
                            icon: _currentIcons[_selectedIconIndex],
                            color: _colors[_selectedColorIndex],
                            isIncome: _isIncome,
                          );
                          await widget.provider.addCategory(category);
                          if (context.mounted) Navigator.pop(context);
                        }
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
