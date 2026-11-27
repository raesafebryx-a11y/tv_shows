import 'dart:ui';

import 'package:flutter/material.dart';

class LiquidGlassBackground extends StatelessWidget {
  final bool isDark;
  final Widget child;

  const LiquidGlassBackground({
    super.key,
    required this.isDark,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF080D13), Color(0xFF14202D), Color(0xFF0B1016)]
              : const [Color(0xFFE7EDF5), Color(0xFFF8FAFC), Color(0xFFDFE8F2)],
        ),
      ),
      child: child,
    );
  }
}

class LiquidGlassPanel extends StatelessWidget {
  final bool isDark;
  final Widget child;
  final BorderRadiusGeometry borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;
  final double blur;
  final bool showShadow;

  const LiquidGlassPanel({
    super.key,
    required this.isDark,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(22)),
    this.padding,
    this.borderColor,
    this.blur = 16,
    this.showShadow = true,
  });

  @override
  Widget build(BuildContext context) {
    final glassBorderColor =
        borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.16)
            : Colors.white.withValues(alpha: 0.78));
    final gradientColors = isDark
        ? [
            Colors.white.withValues(alpha: 0.12),
            const Color(0xAA18232F),
            Colors.black.withValues(alpha: 0.16),
          ]
        : [
            Colors.white.withValues(alpha: 0.82),
            const Color(0xBFF7FAFD),
            const Color(0xA6DDE7F2),
          ];

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
            borderRadius: borderRadius,
            border: Border.all(color: glassBorderColor, width: 1),
            boxShadow: showShadow
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.24 : 0.08,
                      ),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}
