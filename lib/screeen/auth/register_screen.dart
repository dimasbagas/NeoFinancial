import 'package:flutter/material.dart';
import 'dart:ui';
import '../../services/auth_service.dart';
import '../../utils/ui_utils.dart';
import '../../theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _auth = AuthService();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _retypePasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureRetypePassword = true;

  void _googleLogin() async {
    setState(() => _isLoading = true);
    try {
      await _auth.signInWithGoogle();
    } catch (e) {
      if (mounted) showCustomSnackBar(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _register() async {
    if (_passwordController.text != _retypePasswordController.text) {
      showCustomSnackBar(context, 'Password tidak cocok!', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _auth.signUp(_emailController.text, _passwordController.text, _nameController.text);
      await _auth.logout();
      if (mounted) {
        showCustomSnackBar(context, 'Berhasil mendaftar! Silakan masuk.', isError: false);
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) showCustomSnackBar(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppTheme.darkBg : AppTheme.lightBg;
    final textColor = isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface;
    final subtextColor = isDark ? AppTheme.darkOnSurfaceVariant : AppTheme.lightOnSurfaceVariant;

    return Scaffold(
      backgroundColor: bg,
      body: Stack(
        children: [
          // Background orbs
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppTheme.tertiary.withValues(alpha: 0.2),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppTheme.primary.withValues(alpha: 0.2),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          // Content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.10)
                              : AppTheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_back_rounded,
                        color: textColor,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text('Buat Akun', style: AppTheme.headlineLg.copyWith(color: textColor)),
                  const SizedBox(height: 6),
                  Text(
                    'Mulai perjalanan keuangan Anda',
                    style: AppTheme.bodyMd.copyWith(color: subtextColor),
                  ),
                  const SizedBox(height: 32),
                  // Glass form card
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.05)
                              : Colors.white.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.10)
                                : AppTheme.primary.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('Nama Lengkap', subtextColor),
                            const SizedBox(height: 8),
                            _buildField(
                              controller: _nameController,
                              hint: 'John Doe',
                              icon: Icons.person_outline_rounded,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 16),
                            _label('Email', subtextColor),
                            const SizedBox(height: 8),
                            _buildField(
                              controller: _emailController,
                              hint: 'nama@email.com',
                              icon: Icons.email_outlined,
                              isDark: isDark,
                            ),
                            const SizedBox(height: 16),
                            _label('Password', subtextColor),
                            const SizedBox(height: 8),
                            _buildField(
                              controller: _passwordController,
                              hint: 'Min. 6 karakter',
                              icon: Icons.lock_outline_rounded,
                              isDark: isDark,
                              obscure: _obscurePassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  color: subtextColor,
                                  size: 20,
                                ),
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                              ),
                            ),
                            const SizedBox(height: 16),
                            _label('Ulangi Password', subtextColor),
                            const SizedBox(height: 8),
                            _buildField(
                              controller: _retypePasswordController,
                              hint: 'Ketik ulang password',
                              icon: Icons.lock_outline_rounded,
                              isDark: isDark,
                              obscure: _obscureRetypePassword,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureRetypePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                                  color: subtextColor,
                                  size: 20,
                                ),
                                onPressed: () => setState(() => _obscureRetypePassword = !_obscureRetypePassword),
                              ),
                            ),
                            const SizedBox(height: 28),
                            PrimaryButton(
                              label: 'DAFTAR SEKARANG',
                              isLoading: _isLoading,
                              onPressed: _register,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(child: Divider(color: subtextColor.withValues(alpha: 0.3))),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text('atau', style: AppTheme.labelSm.copyWith(color: subtextColor)),
                                ),
                                Expanded(child: Divider(color: subtextColor.withValues(alpha: 0.3))),
                              ],
                            ),
                            const SizedBox(height: 16),
                            GestureDetector(
                              onTap: _isLoading ? null : _googleLogin,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
                                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.12)
                                        : AppTheme.primary.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Image.network(
                                      'https://developers.google.com/identity/images/g-logo.png',
                                      height: 20,
                                      errorBuilder: (context, error, stackTrace) => Text(
                                        'G',
                                        style: AppTheme.labelMd.copyWith(
                                          color: Colors.blue,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Daftar dengan Google',
                                      style: AppTheme.labelMd.copyWith(color: textColor),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, Color color) =>
      Text(text, style: AppTheme.labelMd.copyWith(color: color));

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool isDark,
    bool obscure = false,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : AppTheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        style: AppTheme.bodyMd.copyWith(
          color: isDark ? AppTheme.darkOnSurface : AppTheme.lightOnSurface,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTheme.bodyMd.copyWith(
            color: isDark
                ? AppTheme.darkOnSurfaceVariant.withValues(alpha: 0.5)
                : AppTheme.lightOnSurfaceVariant.withValues(alpha: 0.6),
          ),
          prefixIcon: Icon(icon, size: 18, color: AppTheme.primary),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}
