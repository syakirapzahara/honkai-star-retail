import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_theme.dart';
import '../../core/app_colors.dart';

/// One place for user feedback. Before, cart/checkout actions gave no response
/// at all. Call GalaxyToast.success(context, 'Added to cart') etc.
enum _ToastKind { success, error, info }

class GalaxyToast {
  static void success(BuildContext context, String message) =>
      _show(context, message, _ToastKind.success);

  static void error(BuildContext context, String message) =>
      _show(context, message, _ToastKind.error);

  static void info(BuildContext context, String message) =>
      _show(context, message, _ToastKind.info);

  static void _show(BuildContext context, String message, _ToastKind kind) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (color, icon) = switch (kind) {
      _ToastKind.success => (
          isDark ? AppTheme.hsrSuccess : AppColors.lSuccess,
          LucideIcons.checkCircle2
        ),
      _ToastKind.error => (
          isDark ? AppTheme.hsrDanger : AppColors.lDanger,
          LucideIcons.alertTriangle
        ),
      _ToastKind.info => (
          isDark ? AppTheme.hsrCyan : AppColors.lBlue,
          LucideIcons.info
        ),
    };

    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            (isDark ? const Color(0xFF101E42) : Colors.white).withValues(
          alpha: 0.96,
        ),
        elevation: 0,
        duration: const Duration(seconds: 2),
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          side: BorderSide(color: color.withValues(alpha: 0.5), width: 1.2),
        ),
        content: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.exo2(
                  color: isDark ? Colors.white : AppColors.lTextMain,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
