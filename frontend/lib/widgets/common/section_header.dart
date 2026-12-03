import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/app_colors.dart';
import '../../core/app_fonts.dart';
import '../../providers/settings_provider.dart';

/// The small HUD-style heading used above sections (e.g. "PAYMENT_PROTOCOL").
/// A short accent bar + uppercase Orbitron label. Was copy-pasted per screen.
class SectionHeader extends StatelessWidget {
  final String label;
  final bool isDark;

  const SectionHeader({super.key, required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final accent = isDark ? AppTheme.hsrCyan : AppColors.lBlue;

    return Row(
      children: [
        Container(
          width: 18,
          height: 3,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: accent,
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: isDark ? 0.45 : 0.28),
                blurRadius: 10,
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppFonts.orbitron(
              preset: settings.fontStyle,
              color: accent.withValues(alpha: isDark ? 0.75 : 0.85),
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 2.2,
            ),
          ),
        ),
      ],
    );
  }
}
