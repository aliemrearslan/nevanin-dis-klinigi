import 'package:flutter/material.dart';

class AppTheme {
  // Çocuk dostu canlı pastel-şeker renk paleti
  static const Color skyTop = Color(0xFF7BD5FF);
  static const Color skyBottom = Color(0xFFE8F9FF);
  static const Color primaryPink = Color(0xFFFF5E99);
  static const Color primaryOrange = Color(0xFFFF9F43);
  static const Color mintGreen = Color(0xFF2ED573);
  static const Color sunnyYellow = Color(0xFFFFD32A);
  static const Color berryPurple = Color(0xFF8C52FF);
  static const Color clinicCream = Color(0xFFFFFBF2);
  static const Color deepInk = Color(0xFF2D2A4A);

  static ThemeData buildTheme() {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPink,
        primary: primaryPink,
        secondary: berryPurple,
        tertiary: mintGreen,
        surface: clinicCream,
      ),
      scaffoldBackgroundColor: clinicCream,
      fontFamily: 'Rounded',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w900,
          color: deepInk,
          letterSpacing: -0.4,
        ),
        headlineMedium: TextStyle(
          fontSize: 23,
          fontWeight: FontWeight.w800,
          color: deepInk,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: deepInk,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: deepInk,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Color(0xFF575276),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryPink,
          foregroundColor: Colors.white,
          elevation: 6,
          shadowColor: primaryPink.withValues(alpha: 0.45),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

/// Çocuk oyunları için 3D kabarık (juicy) buton widget'ı
class JuicyButton extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color shadowColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const JuicyButton({
    super.key,
    required this.child,
    required this.onTap,
    this.color = AppTheme.primaryPink,
    Color? shadowColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
    this.borderRadius = 24,
  }) : shadowColor = shadowColor ?? const Color(0xFFD63B74);

  @override
  State<JuicyButton> createState() => _JuicyButtonState();
}

class _JuicyButtonState extends State<JuicyButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onTap == null;
    final bg = disabled ? Colors.grey.shade400 : widget.color;
    final shadow = disabled ? Colors.grey.shade600 : widget.shadowColor;

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled
          ? null
          : (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            },
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        transform: Matrix4.translationValues(0, _pressed ? 4 : 0, 0),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border:
              Border.all(color: Colors.white.withValues(alpha: 0.55), width: 2),
          boxShadow: [
            BoxShadow(
              color: shadow,
              offset: Offset(0, _pressed ? 1 : 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}
