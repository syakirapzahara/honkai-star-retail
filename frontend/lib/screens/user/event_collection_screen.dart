// ignore_for_file: deprecated_member_use

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/app_fonts.dart';

import '../../models/item_model.dart';
import '../../models/settings_model.dart';

// ignore: unused_import
import '../../providers/inventory_provider.dart';
import '../../providers/settings_provider.dart';

import '../../api/api.dart';
import '../../widgets/product_card.dart';
import '../../widgets/common/common.dart';

class EventCollectionScreen extends StatelessWidget {
  final String title;
  final String bannerImage;
  final String eventTag;
  final String eventTitle;
  final String eventDesc;

  const EventCollectionScreen({
    super.key,
    required this.title,
    required this.bannerImage,
    required this.eventTag,
    required this.eventTitle,
    required this.eventDesc,
  });

  // Event items now come from the backend (GET /products?event=<tag>),
  // the same source as the main shop â€” not bundled local Dart lists.
  Future<List<Item>> _loadEventItems() => Api.fetchEventItems(eventTag);

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    final isDark = settings.isDarkMode;

    final isUltra = settings.intensity == GalaxyIntensity.ultra;

    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(isDark),

          // LIGHT MODE ATMOSPHERE
          if (!isDark) ...[
            Positioned(
              top: -120,
              right: -40,
              child: _buildLightOrb(
                const Color(0xFF8FD3FF),
                260,
              ),
            ),
            Positioned(
              bottom: -160,
              left: -60,
              child: _buildLightOrb(
                const Color(0xFFD9B8FF),
                320,
              ),
            ),
            Positioned(
              top: 220,
              left: -70,
              child: _buildLightOrb(
                const Color(0xFFFFF2B6),
                220,
              ),
            ),
          ],

          SafeArea(
            child: Column(
              children: [
                _buildHeader(
                  context,
                  isDark,
                  settings,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),
                        FutureBuilder<List<Item>>(
                          future: _loadEventItems(),
                          builder: (context, snapshot) {
                            final loading = snapshot.connectionState ==
                                ConnectionState.waiting;
                            final eventItems = snapshot.data ?? const <Item>[];

                            return Column(
                              children: [
                                FadeInDown(
                                  duration: const Duration(milliseconds: 700),
                                  child: _buildBanner(
                                    isDark,
                                    isUltra,
                                    eventItems.length,
                                    settings,
                                  ),
                                ),
                                const SizedBox(height: 22),
                                FadeInUp(
                                  duration: const Duration(milliseconds: 700),
                                  child: _buildEventInfo(isDark, settings),
                                ),
                                const SizedBox(height: 22),
                                if (loading)
                                  GalaxyStateView.loading(context, isDark,
                                      'LOADING EVENT ARCHIVE...')
                                else if (eventItems.isEmpty)
                                  GalaxyStateView.empty(isDark,
                                      subtitle:
                                          'This event has no items in circulation')
                                else
                                  _buildGrid(
                                    context,
                                    eventItems,
                                    isDark,
                                    settings,
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 90),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _accentColor() {
    switch (eventTag) {
      // FIREFLY
      case 'firefly':
        return const Color(0xFFFF8A4E);

      // KAFKA
      case 'kafka':
        return const Color(0xFFC86BFF);

      // JINGLIU
      case 'jingliu':
        return const Color(0xFF9EDCFF);

      // AVENTURINE
      case 'aventurine':
        return const Color(0xFFFFD86B);

      default:
        return AppTheme.hsrCyan;
    }
  }

  Widget _buildLightOrb(
    Color color,
    double size,
  ) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.16),
              blurRadius: 140,
              spreadRadius: 25,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackground(bool isDark) {
    final accent = _accentColor();

    Color secondaryAccent;

    switch (eventTag) {
      case 'firefly':
        secondaryAccent = const Color(0xFFFF5A36);
        break;

      case 'kafka':
        secondaryAccent = const Color(0xFF6E3DFF);
        break;

      case 'jingliu':
        secondaryAccent = const Color(0xFFBFE9FF);
        break;

      case 'aventurine':
        secondaryAccent = const Color(0xFF72FFD2);
        break;

      default:
        secondaryAccent = accent;
    }

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                  ? [
                      const Color(0xFF02050D),
                      const Color(0xFF081225),
                      secondaryAccent.withOpacity(0.12),
                    ]
                  : [
                      const Color(0xFFF8FBFF),
                      const Color(0xFFEEF5FF),
                      const Color(0xFFE5F0FF),
                      const Color(0xFFFDFEFF),
                    ],
            ),
          ),
        ),

        // STAR PARTICLES DARK MODE
        if (isDark)
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.10,
                // child: Image.asset(
                //   'assets/images/stars_bg.png',
                //   fit: BoxFit.cover,
                // ),
              ),
            ),
          ),

        // DARK MODE GLOWS
        if (isDark) ...[
          Positioned(
            top: -120,
            right: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.18),
                    blurRadius: 140,
                    spreadRadius: 30,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: -140,
            left: -100,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: accent.withOpacity(0.12),
                    blurRadius: 160,
                    spreadRadius: 40,
                  ),
                ],
              ),
            ),
          ),
        ],

        // LIGHT MODE GRID TEXTURE
        if (!isDark)
          Positioned.fill(
            child: Opacity(
              opacity: 0.06,
              // child: Image.asset(
              //   'assets/images/grid_overlay.png',
              //   fit: BoxFit.cover,
              // ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(
    BuildContext context,
    bool isDark,
    SettingsProvider settings,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        18,
        14,
        18,
        0,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 12,
                  sigmaY: 12,
                ),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.06)
                        : Colors.white.withOpacity(0.70),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDark
                          ? Colors.white10
                          : Colors.white.withOpacity(0.55),
                    ),
                    boxShadow: [
                      if (!isDark)
                        BoxShadow(
                          color: AppColors.lBlue.withOpacity(0.10),
                          blurRadius: 24,
                          spreadRadius: -4,
                        ),
                    ],
                  ),
                  child: Icon(
                    LucideIcons.arrowLeft,
                    size: 18,
                    color: isDark ? AppTheme.hsrCyan : AppColors.lBlue,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'LIMITED EVENT ARCHIVE',
              overflow: TextOverflow.ellipsis,
              style: AppFonts.orbitron(
                preset: settings.fontStyle,
                color: isDark ? Colors.white : AppTheme.stellarText,
                fontSize: 12,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBanner(
    bool isDark,
    bool isUltra,
    int totalItems,
    SettingsProvider settings,
  ) {
    final accent = _accentColor();

    return Container(
      height: isUltra ? 240 : 210,
      margin: const EdgeInsets.symmetric(
        horizontal: 18,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(
              isDark ? 0.24 : 0.18,
            ),
            blurRadius: 48,
            spreadRadius: -10,
            offset: const Offset(0, 24),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(34),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              bannerImage,
              fit: BoxFit.cover,
            ),

            // DARK OVERLAY
            if (isDark)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      const Color(0xFF020617).withOpacity(0.88),
                      const Color(0xFF050816).withOpacity(0.34),
                    ],
                  ),
                ),
              ),

            // LIGHT OVERLAY - IMPROVED (less washed out)
            if (!isDark)
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      const Color(0xFFEDF5FF).withOpacity(0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),

            // CINEMATIC LOWER FADE
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withOpacity(
                        isDark ? 0.34 : 0.10,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // LIGHT MODE SHIMMER - REDUCED OPACITY
            if (!isDark)
              Positioned.fill(
                child: IgnorePointer(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withOpacity(0.05), // Reduced from 0.14
                          Colors.transparent,
                          accent.withOpacity(0.06),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // DIAGONAL HOLOGRAM
            if (!isDark)
              Positioned(
                top: -30,
                left: -80,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: -0.34,
                    child: Container(
                      width: 220,
                      height: 420,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0.10),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // ATMOSPHERIC GLOW
            Positioned(
              right: -50,
              top: -20,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: accent.withOpacity(
                        isDark ? 0.24 : 0.16,
                      ),
                      blurRadius: 120,
                      spreadRadius: 12,
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                24,
                24,
                24,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  // LIMITED CHIP - IMPROVED CONTRAST
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: 12,
                        sigmaY: 12,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withOpacity(0.08)
                              : Colors.white.withOpacity(0.55),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: accent.withOpacity(0.18),
                          ),
                        ),
                        child: Text(
                          'LIMITED EVENT',
                          style: AppFonts.orbitron(
                            preset: settings.fontStyle,
                            color: isDark
                                ? accent
                                : const Color(0xFF8A5E00), // Better contrast
                            fontSize: 7.5,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.8,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // TITLE
                  SizedBox(
                    width: 220,
                    child: Text(
                      title,
                      style: AppFonts.orbitron(
                        preset: settings.fontStyle,
                        color: isDark ? Colors.white : const Color(0xFF17325E),
                        fontSize: 20,
                        height: 1.02,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ITEM COUNT
                  Text(
                    '$totalItems synchronized archives available',
                    style: GoogleFonts.exo2(
                      color: isDark ? Colors.white70 : const Color(0xFF35527F),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventInfo(
    bool isDark,
    SettingsProvider settings,
  ) {
    final accent = _accentColor();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: 20,
            sigmaY: 20,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: isDark
                  ? LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.05),
                        Colors.white.withOpacity(0.02),
                      ],
                    )
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white.withOpacity(0.92),
                        const Color(0xFFF4F8FF).withOpacity(0.82),
                        const Color(0xFFE9F1FF).withOpacity(0.70),
                      ],
                    ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: accent.withOpacity(0.16),
              ),
              boxShadow: [
                if (!isDark)
                  BoxShadow(
                    color: accent.withOpacity(0.10),
                    blurRadius: 34,
                    spreadRadius: -8,
                    offset: const Offset(0, 18),
                  ),
              ],
            ),
            child: Stack(
              children: [
                // LIGHT MODE SHIMMER
                if (!isDark)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withOpacity(0.14),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withOpacity(0.12),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withOpacity(0.16),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: Icon(
                            LucideIcons.sparkles,
                            size: 13,
                            color: isDark
                                ? accent
                                : const Color(0xFF9A6A00), // Better contrast
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            eventTitle,
                            style: AppFonts.orbitron(
                              preset: settings.fontStyle,
                              color: isDark
                                  ? accent
                                  : const Color(0xFF9A6A00), // Better contrast
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      eventDesc,
                      style: GoogleFonts.exo2(
                        color: isDark
                            ? const Color(0xFFB8C7E6)
                            : AppColors.lTextSub,
                        fontSize: 12.6,
                        height: 1.72,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Grid now reuses the shared ProductCard instead of a duplicated 200-line
  // inline card. One card definition, used by the home shop and here.
  Widget _buildGrid(
    BuildContext context,
    List<Item> items,
    bool isDark,
    SettingsProvider settings,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.78,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemBuilder: (context, index) {
        return FadeInUp(
          delay: Duration(milliseconds: 60 * (index % 6)),
          child: ProductCard(item: items[index], isDark: isDark),
        );
      },
    );
  }
}
