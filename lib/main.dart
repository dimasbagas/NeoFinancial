import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'providers/provider.dart';
import 'widgets/vivid_actions.dart';
import 'screeen/dashboard.dart';
import 'screeen/summery.dart';
import 'screeen/setting.dart';
import 'screeen/share_report.dart';
import 'screeen/auth/login_screen.dart';
import 'services/auth_service.dart';
import 'models/transaction.dart' as tx;
import 'models/category.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:math_expressions/math_expressions.dart' hide Stack;
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.initialize();
  final provider = FinanceProvider();
  await provider.loadData();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => provider),
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) => MaterialApp(
          title: 'NeoKeuangan',
          debugShowCheckedModeBanner: false,
          themeMode: themeProvider.themeMode,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: StreamBuilder(
            stream: AuthService().authStateChanges,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primary,
                    ),
                  ),
                );
              }
              if (snapshot.hasData) {
                return const MainScreen();
              }
              return const LoginScreen();
            },
          ),
        ),
      ),
    ),
  );
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _isFabOpen = false;
  late AnimationController _fabAnimController;
  late Animation<double> _fabRotateAnim;
  late Animation<double> _fabScaleAnim;

  static const List<Widget> _screens = [
    DashboardScreen(),
    ShareReportScreen(),
    SummaryScreen(),
    SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _fabAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _fabRotateAnim = Tween<double>(begin: 0.0, end: 0.375).animate(
      CurvedAnimation(parent: _fabAnimController, curve: Curves.easeInOut),
    );
    _fabScaleAnim = CurvedAnimation(
      parent: _fabAnimController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _fabAnimController.dispose();
    super.dispose();
  }

  void _toggleFab() {
    setState(() => _isFabOpen = !_isFabOpen);
    if (_isFabOpen) {
      _fabAnimController.forward();
    } else {
      _fabAnimController.reverse();
    }
  }

  void _closeFab() {
    if (_isFabOpen) {
      setState(() => _isFabOpen = false);
      _fabAnimController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBg : AppTheme.lightBg;
    final navBg = isDark ? AppTheme.darkSurface : AppTheme.lightSurface;
    final navBorder = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : AppTheme.primary.withValues(alpha: 0.15);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Tap outside to close FAB
          if (_isFabOpen)
            GestureDetector(
              onTap: _closeFab,
              child: Container(
                color: Colors.black.withValues(alpha: 0.35),
              ),
            ),
          _screens[_selectedIndex],
          // Speed Dial items (muncul ke atas dari FAB)
          if (_isFabOpen) _buildSpeedDialItems(isDark),
          // Bottom Nav Bar — Glassmorphism
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusXl),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  height: 72,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: navBg.withValues(alpha: isDark ? 0.7 : 0.85),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    border: Border.all(color: navBorder),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _navButton(Icons.home_rounded, "Beranda", 0),
                      _navButton(Icons.insert_chart_rounded, "Laporan", 1),
                      // Speed Dial FAB (center)
                      _buildCenterFab(),
                      _navButton(Icons.auto_awesome_rounded, "Analisis", 2),
                      _navButton(Icons.person_rounded, "Profil", 3),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterFab() {
    return GestureDetector(
      onTap: _toggleFab,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryContainer.withValues(alpha: 0.5),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.2),
            width: 3,
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _fabRotateAnim,
            builder: (context, child) => Transform.rotate(
              angle: _isFabOpen ? 0.0 : 0.0, // simplified for now
              child: Icon(
                _isFabOpen ? Icons.close_rounded : Icons.mic_rounded,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedDialItems(bool isDark) {
    const double navBottom = 16.0;
    const double navHeight = 72.0;

    final items = [
      _SpeedDialItem(icon: Icons.add_rounded, label: 'Tambah', onTap: () {
        _closeFab();
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
        );
      }),
      _SpeedDialItem(icon: Icons.photo_library_rounded, label: 'Galeri', onTap: () {
        _closeFab();
        _handleGalleryAction();
      }),
      _SpeedDialItem(icon: Icons.camera_alt_rounded, label: 'Kamera', onTap: () {
        _closeFab();
        _handleCameraAction();
      }),
      _SpeedDialItem(icon: Icons.mic_rounded, label: 'Voice', onTap: () {
        _closeFab();
        _handleVoiceAction();
      }),
    ];

    return Positioned(
      bottom: navBottom + navHeight + 8,
      left: 0,
      right: 0,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return AnimatedBuilder(
              animation: _fabScaleAnim,
              builder: (context, child) {
                final delay = i * 0.12;
                final progress = (_fabScaleAnim.value - delay).clamp(0.0, 1.0) / (1.0 - delay.clamp(0.0, 0.9));
                return Transform.scale(
                  scale: progress.clamp(0.0, 1.0),
                  alignment: Alignment.bottomCenter,
                  child: Opacity(
                    opacity: progress.clamp(0.0, 1.0),
                    child: child,
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: item.onTap,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 160),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.darkSurface.withValues(alpha: 0.95) : Colors.white.withValues(alpha: 0.97),
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.15),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            shape: BoxShape.circle,
                            boxShadow: AppTheme.primaryGlow,
                          ),
                          child: Center(
                            child: Icon(item.icon, color: Colors.white, size: 18),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          item.label,
                          style: AppTheme.labelMd.copyWith(
                            color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList().reversed.toList(),
        ),
      ),
    );
  }

  void _handleCameraAction() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SmartScanSheet(),
    );
  }

  void _handleVoiceAction() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const VoiceAssistantSheet(),
    );
  }

  void _handleGalleryAction() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SmartScanSheet(),
    );
  }

  Widget _navButton(IconData icon, String label, int index) {
    final bool isSelected = _selectedIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        _closeFab();
        setState(() => _selectedIndex = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: isSelected ? AppTheme.primaryGlow : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected
                  ? Colors.white
                  : (isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? Colors.white
                    : (isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpeedDialItem {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SpeedDialItem({required this.icon, required this.label, required this.onTap});
}

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  double _amount = 0;
  String _category = '';
  String _description = '';
  File? _receiptImage;
  bool _isScanning = false;
  final TextEditingController _amountController = TextEditingController();
  
  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
  
  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 80);
    if (pickedFile != null) {
      setState(() {
        _receiptImage = File(pickedFile.path);
        _isScanning = true;
      });
      
      try {
        final inputImage = InputImage.fromFilePath(pickedFile.path);
        final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
        final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
        
        double maxAmount = 0;
        final regExp = RegExp(r'[0-9]+([.,][0-9]{3})*');
        
        for (TextBlock block in recognizedText.blocks) {
          for (TextLine line in block.lines) {
            final matches = regExp.allMatches(line.text);
            for (final match in matches) {
              final rawStr = match.group(0) ?? '0';
              final cleanStr = rawStr.replaceAll('.', '').replaceAll(',', '');
              if (cleanStr.isNotEmpty) {
                final val = double.tryParse(cleanStr) ?? 0;
                if (val > maxAmount && val < 100000000) { 
                  maxAmount = val;
                }
              }
            }
          }
        }
        
        await textRecognizer.close();
        
        if (maxAmount > 0) {
          if (mounted) {
            setState(() {
              _amountController.text = maxAmount.toStringAsFixed(0);
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Pemindai AI menemukan: Rp ${_amountController.text}'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      } catch (e) {
        debugPrint('OCR Error: $e');
      } finally {
        if (mounted) {
          setState(() {
            _isScanning = false;
          });
        }
      }
    }
  }

  InputDecoration _vividDecoration(String label, bool isDark) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant,
        ),
        filled: true,
        fillColor: isDark ? AppTheme.darkSurfaceHigh.withValues(alpha: 0.5) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.12) : AppTheme.primary.withValues(alpha: 0.2),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: BorderSide(
            color: isDark ? Colors.white.withValues(alpha: 0.12) : AppTheme.primary.withValues(alpha: 0.2),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          borderSide: const BorderSide(color: AppTheme.primary, width: 2),
        ),
      );

  void _saveTransaction(FinanceProvider provider, bool isIncome) async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      String? savedImagePath;
      if (_receiptImage != null) {
        try {
          final directory = await getApplicationDocumentsDirectory();
          final fileName = p.basename(_receiptImage!.path);
          final savedImage = await _receiptImage!.copy('${directory.path}/$fileName');
          savedImagePath = savedImage.path;
        } catch (e) {
          debugPrint("Failed to save image: $e");
        }
      }
      
      final transaction = tx.Transaction(
        id: DateTime.now().toString(),
        date: _selectedDate,
        amount: _amount,
        category: _category,
        description: _description,
        isIncome: isIncome,
        receiptPath: savedImagePath,
      );
      await provider.addTransaction(transaction);
      if (mounted) Navigator.pop(context);
    }
  }

  void _showCategoryManager(BuildContext context, FinanceProvider provider) {
    final TextEditingController newCategoryController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.2),
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
          ),
          title: Text(
            'Kelola Kategori',
            style: AppTheme.headlineMd.copyWith(
              color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Consumer<FinanceProvider>(
                    builder: (context, prov, child) {
                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: prov.categories.length,
                        itemBuilder: (context, index) {
                          final cat = prov.categories[index];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              tileColor: isDark ? AppTheme.darkSurfaceHigh.withValues(alpha: 0.4) : AppTheme.lightSurfaceHigh.withValues(alpha: 0.5),
                              shape: RoundedRectangleBorder(
                                side: BorderSide(
                                  color: isDark ? Colors.white.withValues(alpha: 0.08) : AppTheme.primary.withValues(alpha: 0.1),
                                ),
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                              title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  prov.deleteCategory(cat.id);
                                  if (_category == cat.name) setState(() => _category = '');
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: newCategoryController,
                          decoration: _vividDecoration('Kategori Baru', isDark).copyWith(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                          boxShadow: AppTheme.primaryGlow,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.add, color: Colors.white),
                          onPressed: () {
                            if (newCategoryController.text.trim().isNotEmpty) {
                              final newCat = Category(
                                id: DateTime.now().toString(),
                                name: newCategoryController.text.trim(),
                                icon: 'category',
                                color: 'blue',
                              );
                              provider.addCategory(newCat);
                              newCategoryController.clear();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tutup', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBg : AppTheme.lightBg,
      body: Stack(
        children: [
          // Background orbs
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppTheme.primary.withValues(alpha: 0.2),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildCustomHeader(context, isDark),
                    const SizedBox(height: 24),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2101),
                          builder: (context, child) => Theme(
                            data: isDark ? ThemeData.dark() : ThemeData.light().copyWith(
                              colorScheme: const ColorScheme.light(primary: AppTheme.primary, onPrimary: Colors.white),
                            ),
                            child: child!,
                          ),
                        );
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        decoration: BoxDecoration(
                          color: isDark ? AppTheme.darkSurfaceHigh.withValues(alpha: 0.5) : Colors.white,
                          border: Border.all(
                            color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.2),
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.calendar_month, color: AppTheme.primary),
                            const SizedBox(width: 12),
                            Text(
                              "Tanggal: ${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                              style: AppTheme.bodyMd.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _amountController,
                      style: TextStyle(color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface),
                      decoration: _vividDecoration('Jumlah (bisa hitung: 50000+20000)', isDark),
                      keyboardType: TextInputType.text,
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Masukkan jumlah';
                        try {
                          final p = ShuntingYardParser();
                          final exp = p.parse(value.replaceAll('x', '*').replaceAll(':', '/').replaceAll(' ', ''));
                          // ignore: deprecated_member_use
                          exp.evaluate(EvaluationType.REAL, ContextModel());
                        } catch (e) {
                          return 'Format angka/hitungan salah';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        try {
                          final p = ShuntingYardParser();
                          final exp = p.parse(value!.replaceAll('x', '*').replaceAll(':', '/').replaceAll(' ', ''));
                          // ignore: deprecated_member_use
                          _amount = exp.evaluate(EvaluationType.REAL, ContextModel()).toDouble();
                        } catch (e) {
                          _amount = 0.0;
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            decoration: _vividDecoration('Kategori', isDark),
                            dropdownColor: isDark ? AppTheme.darkSurfaceHigh : Colors.white,
                            style: TextStyle(color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface),
                            items: provider.categories.map((c) {
                              return DropdownMenuItem(value: c.name, child: Text(c.name));
                            }).toList(),
                            onChanged: (value) => setState(() => _category = value!),
                            validator: (value) => value == null || value.isEmpty ? 'Pilih kategori' : null,
                            initialValue: provider.categories.any((c) => c.name == _category) ? _category : null,
                            onSaved: (value) => _category = value ?? '',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                            boxShadow: AppTheme.primaryGlow,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                            onPressed: () => _showCategoryManager(context, provider),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      style: TextStyle(color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface),
                      decoration: _vividDecoration('Deskripsi (Opsional)', isDark),
                      onSaved: (value) => _description = value ?? '',
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: isDark ? AppTheme.darkSurface : Colors.white,
                                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                                builder: (context) => SafeArea(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ListTile(
                                        leading: const Icon(Icons.camera_alt, color: AppTheme.primary),
                                        title: Text('Ambil dari Kamera', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface)),
                                        onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
                                      ),
                                      ListTile(
                                        leading: const Icon(Icons.photo_library, color: AppTheme.primary),
                                        title: Text('Pilih dari Galeri', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface)),
                                        onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
                                color: isDark ? AppTheme.darkSurfaceHigh.withValues(alpha: 0.5) : AppTheme.lightSurfaceHigh.withValues(alpha: 0.5),
                                border: Border.all(
                                  color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.2),
                                ),
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.receipt_long, color: AppTheme.primary),
                                  const SizedBox(width: 8),
                                  if (_isScanning)
                                    const Padding(
                                      padding: EdgeInsets.only(right: 8.0),
                                      child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppTheme.primary, strokeWidth: 2)),
                                    ),
                                  Text(
                                    _receiptImage == null ? 'TAMBAH STRUK' : (_isScanning ? 'MEMINDAI...' : 'GANTI STRUK'),
                                    style: AppTheme.labelMd.copyWith(
                                      color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_receiptImage != null) ...[
                          const SizedBox(width: 12),
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.2),
                              ),
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                              image: DecorationImage(image: FileImage(_receiptImage!), fit: BoxFit.cover),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 40),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: "PEMASUKAN",
                            onPressed: () => _saveTransaction(provider, true),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.negative.withValues(alpha: 0.15),
                              foregroundColor: AppTheme.negative,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                side: const BorderSide(color: AppTheme.negative, width: 1),
                              ),
                            ),
                            onPressed: () => _saveTransaction(provider, false),
                            child: const Text("PENGELUARAN"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomHeader(BuildContext context, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 12.0),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? AppTheme.darkSurfaceHigh.withValues(alpha: 0.5) : Colors.white,
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.1) : AppTheme.primary.withValues(alpha: 0.2),
                ),
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              ),
              child: Icon(Icons.arrow_back_rounded, color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface, size: 24),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                boxShadow: AppTheme.primaryGlow,
              ),
              child: const Text(
                'TAMBAH TRANSAKSI',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
