import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_colors.dart';
import '../core/app_theme.dart';

import '../providers/settings_provider.dart';
import '../models/settings_model.dart';

class GalaxyScreenWrapper extends StatelessWidget {
  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final bool showBackButton;
  final bool useScroll;
  final bool isDark;

  const GalaxyScreenWrapper({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.showBackButton = true,
    this.useScroll = false,
    this.isDark = true,
    String? subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final isDarkNow = settings.isDarkMode;
    final accent = Theme.of(context).primaryColor;

    return Scaffold(
      backgroundColor: isDarkNow ? AppColors.cosmicInk : AppColors.lBgBase,
      body: Stack(
        children: [
          // Cache the entire static cosmic backdrop in one RepaintBoundary so
          // scrolling foreground content never repaints stars, grid, or glows.
          RepaintBoundary(
            child: Stack(
              children: [
                _buildBackground(isDarkNow, settings),
                if (settings.intensity != GalaxyIntensity.minimal)
                  ..._buildAtmosphericLights(settings, context),
                CustomPaint(
                  painter: _CelestialPainter(
                    color: isDarkNow ? AppTheme.hsrCyan : AppColors.lBlue,
                    density: settings.starDensity,
                    isDark: isDarkNow,
                    ultraMode: settings.intensity == GalaxyIntensity.ultra,
                  ),
                  child: const SizedBox.expand(),
                ),
                if (!isDarkNow)
                  IgnorePointer(
                    child: Transform.translate(
                      offset: const Offset(-120, -40),
                      child: Transform.rotate(
                        angle: -0.28,
                        child: Container(
                          width: 260,
                          height: 700,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.14),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                if (title != null)
                  _buildAppBar(
                    context,
                    accent,
                    settings,
                  ),
                Expanded(
                  child: useScroll
                      ? SingleChildScrollView(
                          physics: settings.reduceMotion
                              ? const ClampingScrollPhysics()
                              : const BouncingScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: MediaQuery.of(context).size.height,
                            ),
                            child: child,
                          ),
                        )
                      : child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground(
    bool isDark,
    SettingsProvider settings,
  ) {
    if (isDark) {
      return Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF020617),
                  Color(0xFF081225),
                  Color(0xFF0E1B38),
                  Color(0xFF1A1F4F),
                ],
              ),
            ),
          ),
          Positioned(
            top: -240,
            left: -180,
            child: _GlowOrb(
              size: 560,
              color: AppTheme.hsrCyan.withValues(alpha: 0.10),
            ),
          ),
          Positioned(
            bottom: -260,
            right: -160,
            child: _GlowOrb(
              size: 600,
              color: AppTheme.hsrPurple.withValues(alpha: 0.12),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.18),
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.24),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: Opacity(
              opacity: 0.018,
              child: CustomPaint(
                size: Size.infinite,
                painter: _GridPainter(),
              ),
            ),
          ),
        ],
      );
    }

    return Stack(
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFEAF1FF),
                Color(0xFFDDE7FF),
                Color(0xFFD8DEFF),
                Color(0xFFF3F7FF),
              ],
            ),
          ),
        ),
        Positioned(
          top: -200,
          left: -160,
          child: _GlowOrb(
            size: 480,
            color: const Color(0xFF756BFF).withValues(alpha: 0.18),
          ),
        ),
        Positioned(
          bottom: -240,
          left: -120,
          child: _GlowOrb(
            size: 560,
            color: AppColors.lCyan.withValues(alpha: 0.20),
          ),
        ),
        IgnorePointer(
          child: Opacity(
            opacity: 0.04,
            child: CustomPaint(
              size: Size.infinite,
              painter: _GridPainter(),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildAtmosphericLights(
    SettingsProvider settings,
    BuildContext context,
  ) {
    final ultra = settings.intensity == GalaxyIntensity.ultra;
    final opacity = settings.orbIntensity;

    return [
      Positioned(
        top: -180,
        right: -120,
        child: _GlowOrb(
          size: ultra ? 520 : 380,
          color: settings.isDarkMode
              ? AppTheme.hsrCyan.withValues(alpha: opacity * 0.75)
              : AppColors.lCyan.withValues(alpha: opacity * 0.85),
        ),
      ),
      Positioned(
        bottom: -220,
        left: -140,
        child: _GlowOrb(
          size: ultra ? 600 : 440,
          color: settings.isDarkMode
              ? AppTheme.hsrPurple.withValues(alpha: opacity * 0.65)
              : AppColors.lPurple.withValues(alpha: opacity * 0.60),
        ),
      ),
    ];
  }

  Widget _buildAppBar(
    BuildContext context,
    Color accent,
    SettingsProvider settings,
  ) {
    final isDark = settings.isDarkMode;
    final hasMultipleActions = actions != null && actions!.length > 1;
    final leftAlignTitle = !showBackButton && hasMultipleActions;

    final content = Container(
      padding: EdgeInsets.fromLTRB(
        leftAlignTitle ? 18 : 12,
        12,
        12,
        12,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? (kIsWeb
                ? const Color(0xFF071126).withValues(alpha: 0.90)
                : Colors.black.withValues(alpha: 0.24))
            : (kIsWeb
                ? const Color(0xFFF2F7FF).withValues(alpha: 0.92)
                : Colors.white.withValues(alpha: 0.52)),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
        border: Border(
          bottom: BorderSide(
            color: accent.withValues(alpha: isDark ? 0.28 : 0.20),
            width: 1.1,
          ),
        ),
      ),
      child: Row(
        children: [
          if (showBackButton)
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.06)
                      : Colors.white.withValues(alpha: 0.85),
                  border: Border.all(
                    color: accent.withValues(alpha: isDark ? 0.22 : 0.28),
                  ),
                ),
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: accent,
                  size: 16,
                ),
              ),
            )
          else if (!leftAlignTitle)
            const SizedBox(width: 40),
          if (showBackButton) const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: leftAlignTitle
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.center,
              children: [
                Text(
                  title!.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: leftAlignTitle ? TextAlign.left : TextAlign.center,
                  style: Theme.of(context).appBarTheme.titleTextStyle?.copyWith(
                        fontSize: 13.5 * settings.fontScale,
                        letterSpacing: leftAlignTitle ? 1.5 : 2.0,
                      ),
                ),
                const SizedBox(height: 3),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? AppTheme.hsrSuccess : accent,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isDark
                            ? 'CONNECTION_ESTABLISHED'
                            : 'CELESTIAL_TERMINAL_V4.2',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: accent.withValues(alpha: 0.65),
                          fontSize: 7.8 * settings.fontScale,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: actions ??
                (leftAlignTitle ? const [] : const [SizedBox(width: 40)]),
          ),
        ],
      ),
    );

    if (kIsWeb || settings.reduceMotion) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
        child: content,
      );
    }

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: settings.blurSigma + 4,
          sigmaY: settings.blurSigma + 4,
        ),
        child: content,
      ),
    );
  }
}

/// Pure RadialGradient atmospheric orb — identical visual softness to a giant
/// blurred BoxShadow at a fraction of the GPU cost.
class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0),
            ],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }
}

class _CelestialPainter extends CustomPainter {
  final Color color;
  final int density;
  final bool isDark;
  final bool ultraMode;

  const _CelestialPainter({
    required this.color,
    required this.density,
    required this.isDark,
    required this.ultraMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rand = _SeededRandom(42);
    final starPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: ultraMode ? 0.75 : 0.42)
          : Colors.white.withValues(alpha: 0.65);

    final rawCount = isDark ? density ~/ 1.4 : density ~/ 2;
    final starCount = kIsWeb ? math.min(rawCount, 120) : rawCount;
    final radius = ultraMode ? 1.2 : 0.7;

    for (int i = 0; i < starCount; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), radius, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CelestialPainter oldDelegate) {
    return oldDelegate.density != density ||
        oldDelegate.isDark != isDark ||
        oldDelegate.ultraMode != ultraMode ||
        oldDelegate.color != color;
  }
}

class _SeededRandom {
  int seed;
  _SeededRandom(this.seed);

  double nextDouble() {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    return seed / 0x7fffffff;
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF7A89B8)
      ..strokeWidth = 0.6;

    const spacing = 38.0;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
