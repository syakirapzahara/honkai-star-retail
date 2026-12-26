import 'dart:ui';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/app_colors.dart';

/// Reusable frosted-glass surface. Skips heavy BackdropFilter on Web to keep
/// WebGL scrolling locked at 60fps while preserving the frosted glass aesthetic.
class GalaxyCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool glow;
  final Color? glowColor;
  final VoidCallback? onTap;

  const GalaxyCard({
    super.key,
    required this.child,
    required this.isDark,
    this.padding = const EdgeInsets.all(AppTheme.lg),
    this.radius = AppTheme.radiusMd,
    this.glow = false,
    this.glowColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent =
        glowColor ?? (isDark ? AppTheme.hsrCyan : AppColors.lBorderGlow);

    final inner = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF101E42).withValues(alpha: kIsWeb ? 0.90 : 0.82)
            : Colors.white.withValues(alpha: kIsWeb ? 0.88 : 0.78),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: accent.withValues(alpha: isDark ? 0.18 : 0.30),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: glow ? 0.20 : 0.08),
            blurRadius: glow ? 24 : 14,
            spreadRadius: -6,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );

    final card = kIsWeb
        ? inner
        : ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
              child: inner,
            ),
          );

    if (onTap == null) return card;
    return GestureDetector(onTap: onTap, child: card);
  }
}
