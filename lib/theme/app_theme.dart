import 'package:flutter/material.dart';

// ============================================================
// VIVID SNAP FINANCE — Design System (Vivid Ledger)
// Based on: Glassmorphism + Electric Violet + Plus Jakarta Sans
// ============================================================

class AppTheme {
  // --------------- DARK MODE COLORS (Vivid Ledger) ---------------
  static const Color darkBg = Color(0xFF0B1326);
  static const Color darkSurface = Color(0xFF171F33);
  static const Color darkSurfaceHigh = Color(0xFF222A3D);
  static const Color darkSurfaceBright = Color(0xFF31394D);
  static const Color darkSurfaceContainerLow = Color(0xFF131B2E);
  static const Color darkSurfaceContainerLowest = Color(0xFF060E20);
  
  static const Color darkBorder = Color(0x1AFFFFFF); // white 10%
  static const Color darkOnSurface = Color(0xFFDAE2FD);
  static const Color darkOnSurfaceVariant = Color(0xFFCCC3D8);
  static const Color darkOutline = Color(0xFF4A4455);

  // Primary = Electric Violet / Light Purple
  static const Color primary = Color(0xFFD2BBFF); // Light Purple for on-dark
  static const Color primaryContainer = Color(0xFF7C3AED); // Deep Violet
  static const Color onPrimaryContainer = Color(0xFFEDE0FF);
  static const Color primaryLight = Color(0xFFD2BBFF);

  // Secondary = Electric Blue  
  static const Color secondary = Color(0xFF89CEFF);
  static const Color secondaryContainer = Color(0xFF0EA5E9);

  // Tertiary = Soft Pink
  static const Color tertiary = Color(0xFFFFAFD3);
  static const Color tertiaryContainer = Color(0xFFF472B6);

  // Positive (income)
  static const Color positive = Color(0xFF10B981);
  static const Color positiveLight = Color(0xFF6EE7B7);

  // Negative (expense)
  static const Color negative = Color(0xFFF43F5E);
  static const Color negativeLight = Color(0xFFFDA4AF);

  // --------------- LIGHT MODE COLORS (Vivid Ledger Light) ---------------
  static const Color lightBg = Color(0xFFF8F9FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigh = Color(0xFFDCE9FF);
  static const Color lightOnSurface = Color(0xFF0B1C30);
  static const Color lightOnSurfaceVariant = Color(0xFF464554);
  static const Color lightBorder = Color(0x1A6366F1); // indigo 10%

  // --------------- GRADIENTS ---------------
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryContainer, Color(0xFF0EA5E9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradientDark = LinearGradient(
    colors: [darkBg, Color(0xFF060E20)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient balanceCardGradient = LinearGradient(
    colors: [primaryContainer, secondaryContainer],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient incomeGradient = LinearGradient(
    colors: [positive, secondaryContainer],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient expenseGradient = LinearGradient(
    colors: [negative, tertiaryContainer],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // --------------- TYPOGRAPHY (Plus Jakarta Sans) ---------------
  static const String fontFamily = 'PlusJakartaSans';

  static const TextStyle headlineXL = TextStyle(
    fontFamily: fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.8,
    height: 1.2,
  );

  static const TextStyle headlineLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  static const TextStyle headlineMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static const TextStyle headlineSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const TextStyle bodyLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static const TextStyle labelMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.1,
  );

  static const TextStyle labelSm = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.4,
  );

  // --------------- SHAPES & ELEVATION ---------------
  static const double radiusSm = 4.0;
  static const double radiusMd = 8.0;
  static const double radiusLg = 12.0;
  static const double radiusXl = 24.0;
  static const double radiusFull = 999.0;

  static List<BoxShadow> get primaryGlow => [
    BoxShadow(
      color: primaryContainer.withValues(alpha: 0.3),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];

  static List<BoxShadow> get glassGlow => [
    BoxShadow(
      color: Colors.white.withValues(alpha: 0.05),
      blurRadius: 10,
      offset: const Offset(-2, -2),
    ),
  ];

  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightBg,
    primaryColor: Color(0xFF4648D4),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF4648D4),
      secondary: Color(0xFF6B38D4),
      tertiary: Color(0xFF00628D),
      surface: lightSurface,
      onSurface: lightOnSurface,
      surfaceContainerHigh: Color(0xFFDCE9FF),
    ),
    fontFamily: fontFamily,
  );

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBg,
    primaryColor: primaryContainer,
    colorScheme: const ColorScheme.dark(
      primary: primaryContainer,
      secondary: secondary,
      tertiary: tertiary,
      surface: darkSurface,
      onSurface: darkOnSurface,
      onSurfaceVariant: darkOnSurfaceVariant,
      surfaceContainerHigh: darkSurfaceHigh,
    ),
    fontFamily: fontFamily,
    textTheme: const TextTheme(
      headlineLarge: headlineLg,
      headlineMedium: headlineMd,
      bodyLarge: bodyLg,
      bodyMedium: bodyMd,
      labelLarge: labelMd,
      labelSmall: labelSm,
    ),
  );
}

/// A high-end glassmorphic container
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final Color? borderColor;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(borderRadius ?? AppTheme.radiusXl),
          border: Border.all(
            color: borderColor ?? (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05)),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius ?? AppTheme.radiusXl),
          child: child,
        ),
      ),
    );
  }
}

/// Pill/chip tag
class VividChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const VividChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Text(
          label,
          style: AppTheme.labelMd.copyWith(
            color: isSelected ? Colors.white : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// Primary button with gradient and shadow
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double? width;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.width,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = onPressed != null && !isLoading;
    return GestureDetector(
      onTap: isEnabled ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: width ?? double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isEnabled ? AppTheme.primaryGradient : null,
          color: isEnabled ? null : Colors.grey.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          boxShadow: isEnabled ? AppTheme.primaryGlow : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            else ...[
              if (icon != null) ...[
                Icon(icon, color: Colors.white, size: 20),
                const SizedBox(width: 12),
              ],
              Text(
                label,
                style: AppTheme.labelMd.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
