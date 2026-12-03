import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/app_colors.dart';
import '../../core/app_fonts.dart';
import '../../providers/settings_provider.dart';

/// The ONE primary action button for the whole app (login, checkout, save…).
/// Before, every screen hand-built its own gradient Container+GestureDetector.
/// This keeps the gradient, glow, loading spinner and disabled state in one
/// place so every button looks and behaves the same.
class GalaxyButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool loading;
  final bool enabled;
  final double height;

  const GalaxyButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.loading = false,
    this.enabled = true,
    this.height = 58,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDark = settings.isDarkMode;
    final active = enabled && !loading && onTap != null;

    return Opacity(
      opacity: active ? 1 : 0.5,
      child: GestureDetector(
        onTap: active ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [AppTheme.hsrCyan, AppTheme.hsrPurple]
                  : [AppColors.lBlue, AppColors.lPurple, AppColors.lIndigoDeep],
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            boxShadow: [
              BoxShadow(
                color: (isDark ? AppTheme.hsrCyan : AppColors.lBlue)
                    .withValues(alpha: 0.35),
                blurRadius: 24,
                spreadRadius: -6,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    valueColor: AlwaysStoppedAnimation(Colors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, color: Colors.white, size: 18),
                      const SizedBox(width: 10),
                    ],
                    Text(
                      label,
                      style: AppFonts.orbitron(
                        preset: settings.fontStyle,
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
