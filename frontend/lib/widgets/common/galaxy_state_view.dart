import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_theme.dart';
import '../../core/app_colors.dart';
import '../../core/app_fonts.dart';
import '../../providers/settings_provider.dart';

/// Shared loading / empty / error placeholders so every list screen shows the
/// same on-theme state instead of a bare "NO_DATA_FOUND" string.
class GalaxyStateView extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final String? subtitle;

  const GalaxyStateView({
    super.key,
    required this.isDark,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  /// Spinner + label while data loads.
  static Widget loading(BuildContext context, bool isDark, String label) {
    final settings = context.read<SettingsProvider>();
    final accent = isDark ? AppTheme.hsrCyan : AppColors.lBlue;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation(accent),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              style: AppFonts.orbitron(
                preset: settings.fontStyle,
                color: accent.withValues(alpha: 0.7),
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final accent = isDark ? AppTheme.hsrCyan : AppColors.lBlue;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 72, horizontal: 32),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Soft glowing disc behind the icon — gives the empty state a
            // finished, on-theme focal point instead of a lone grey glyph.
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: isDark ? 0.18 : 0.14),
                    accent.withValues(alpha: 0.0),
                  ],
                ),
                border: Border.all(
                  color: accent.withValues(alpha: isDark ? 0.30 : 0.24),
                  width: 1.2,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: 38,
                color: accent.withValues(alpha: isDark ? 0.85 : 0.7),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppFonts.orbitron(
                preset: settings.fontStyle,
                color: (isDark ? Colors.white : AppColors.lTextMain)
                    .withValues(alpha: 0.72),
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: GoogleFonts.exo2(
                  color: (isDark ? Colors.white : AppColors.lTextSub)
                      .withValues(alpha: 0.6),
                  fontSize: 11.5,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Convenience for the common "nothing here" case.
  static Widget empty(bool isDark, {String? subtitle}) => GalaxyStateView(
        isDark: isDark,
        icon: LucideIcons.packageSearch,
        title: 'NO ITEMS FOUND',
        subtitle: subtitle ?? 'Try a different search or category',
      );
}
