import 'package:animate_do/animate_do.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'event_collection_screen.dart';

import '../../core/app_colors.dart';
import '../../core/app_theme.dart';
import '../../core/app_fonts.dart';

import '../../models/item_model.dart';
import '../../models/settings_model.dart';

import '../../providers/cart_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/auth_provider.dart';

import '../../widgets/galaxy_ui_helper.dart';
import '../../widgets/product_card.dart';
import '../../widgets/common/common.dart';

import 'cart_screen.dart';
import 'profile_page.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  String _activeCategory = 'ALL';

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inventory = context.watch<InventoryProvider>();
    final cart = context.watch<CartProvider>();
    final settings = context.watch<SettingsProvider>();

    final isDark = settings.isDarkMode;

    final filteredItems = inventory.items.where((item) {
      // ONLY MAIN SHOP ITEMS
      final isNormalItem = item.eventTag == null;

      // SEARCH
      final matchesSearch = item.name.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          );

      // CATEGORY
      bool matchesCategory = true;

      if (_activeCategory == 'RESOURCE') {
        matchesCategory = item.category.toUpperCase() == 'RESOURCE';
      }

      if (_activeCategory == 'LIGHT CONE') {
        matchesCategory = item.category.toUpperCase() == 'LIGHT CONE';
      }

      return isNormalItem && matchesCategory && matchesSearch;
    }).toList()
      ..sort((a, b) {
        if (_activeCategory == 'ALL') {
          return (a.id % 7).compareTo(b.id % 7);
        }

        return 0;
      });

    return GalaxyScreenWrapper(
      isDark: isDark,
      title: "HONKAI STAR RETAIL",
      showBackButton: false,
      actions: [
        _buildHeaderAction(
          icon: LucideIcons.user,
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfilePage(),
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        _buildCartAction(
          context,
          cart.cartCount,
          isDark,
        ),
        const SizedBox(width: 10),
      ],
      child: CustomScrollView(
        physics: settings.reduceMotion
            ? const ClampingScrollPhysics()
            : const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeSection(isDark, settings),
                if (!inventory.isLoading) _buildFeaturedCarousel(isDark),
                _buildSearchBar(isDark),
                _buildFilterTabs(isDark),
                const SizedBox(height: 12),
              ],
            ),
          ),
          _buildMarketplaceSliver(
            filteredItems,
            isDark,
            settings,
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(bool isDark, dynamic settings) {
    final accent = isDark ? AppTheme.hsrCyan : AppTheme.stellarPrimary;

    final user = context.watch<AuthProvider>().currentUser;

    final username = user?.name.toUpperCase() ?? "TRAILBLAZER";

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        18,
        12,
        18,
        6,
      ),
      child: Stack(
        children: [
          // ATMOSPHERIC GLOW (zero-blur RadialGradient)
          if (!isDark)
            Positioned(
              top: -20,
              left: -10,
              child: IgnorePointer(
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.lBlue.withValues(alpha: 0.16),
                        AppColors.lBlue.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOP STATUS
              Row(
                children: [
                  Container(
                    width: 18,
                    height: 3,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'INTERASTRAL_CONNECTION_STABLE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.orbitron(
                        preset: settings.fontStyle,
                        color: accent.withValues(
                          alpha: isDark ? 0.80 : 0.85,
                        ),
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2.2,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // MAIN TITLE — scales gracefully so long names never clip awkwardly
              ShaderMask(
                shaderCallback: (bounds) {
                  return LinearGradient(
                    colors: isDark
                        ? [
                            Colors.white,
                            const Color(0xFFB8D6FF),
                          ]
                        : [
                            const Color(0xFF17325E),
                            const Color(0xFF456DAB),
                          ],
                  ).createShader(bounds);
                },
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'WELCOME, $username',
                    maxLines: 1,
                    style: AppFonts.orbitron(
                      preset: settings.fontStyle,
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.3,
                      height: 1.05,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // SUBTITLE
              Text(
                'Authorized Interastral Marketplace Access',
                style: GoogleFonts.exo2(
                  color: isDark
                      ? const Color(0xFF9CB7EA)
                      : AppTheme.stellarText.withValues(alpha: 0.72),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedCarousel(
    bool isDark,
  ) {
    final settings = context.watch<SettingsProvider>();

    final bool isUltra = settings.intensity == GalaxyIntensity.ultra;

    final banners = [
      {
        'image': 'assets/images/banner_firefly.jpg',
        'title': 'FIREFLY WARP EVENT',
        'subtitle': 'Limited anti-entropy combat relics synchronized',
        'category': 'LIGHT CONE',
        'eventTag': 'firefly',
        'eventTitle': 'COMBUSTION OVERDRIVE',
        'eventDesc':
            'Experimental combustion-type synchronization relics and SAM combat archives connected to Firefly operations have entered temporary circulation.',
      },
      {
        'image': 'assets/images/banner_kafka.jpg',
        'title': 'KAFKA COLLECTION',
        'subtitle': 'Forbidden Stellaron resonance archives unlocked',
        'category': 'LIGHT CONE',
        'eventTag': 'kafka',
        'eventTitle': 'NIHILITY SIGNAL CASCADE',
        'eventDesc':
            'Psychological warfare relics, Nihility Light Cones, and emotionally destabilizing combat archives are currently active across the network.',
      },
      {
        'image': 'assets/images/banner_jingliu.jpg',
        'title': 'JINGLIU FROSTBOUND',
        'subtitle': 'Cryogenic sword resonance relics detected',
        'category': 'LIGHT CONE',
        'eventTag': 'jingliu',
        'eventTitle': 'FROSTMOON RESONANCE',
        'eventDesc':
            'Ancient sword memories, frost-infused relic technology, and forbidden Luofu combat techniques have resurfaced within the archive network.',
      },
      {
        'image': 'assets/images/banner_aventurine.jpg',
        'title': 'AVENTURINE HIGH ROLLER',
        'subtitle': 'Strategic IPC vault assets entering circulation',
        'category': 'RESOURCE',
        'eventTag': 'aventurine',
        'eventTitle': 'STRATEGIC FORTUNE VAULT',
        'eventDesc':
            'IPC-grade preservation equipment, probability-enhanced relic assets, and luxury strategic materials are temporarily available.',
      },
    ];
    return Container(
      margin: const EdgeInsets.only(
        top: 6,
        bottom: 18,
      ),
      child: CarouselSlider.builder(
        itemCount: banners.length,
        options: CarouselOptions(
          height: isUltra ? 172 : 154,
          enlargeCenterPage: true,
          autoPlay: true,
          enableInfiniteScroll: true,
          pauseAutoPlayOnTouch: true,
          viewportFraction: 0.90,
          autoPlayCurve: Curves.easeOutQuart,
          autoPlayAnimationDuration: Duration(
            milliseconds: isUltra ? 1200 : 850,
          ),
        ),
        itemBuilder: (context, index, realIndex) {
          final banner = banners[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EventCollectionScreen(
                    title: banner['title'] as String,
                    bannerImage: banner['image'] as String,
                    eventTag: banner['eventTag'] as String,
                    eventTitle: banner['eventTitle'] as String,
                    eventDesc: banner['eventDesc'] as String,
                  ),
                ),
              );
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isDark
                      ? AppTheme.hsrCyan.withOpacity(0.18)
                      : AppColors.lBorderGlow.withOpacity(0.40),
                  width: 0.9,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? AppTheme.hsrCyan.withOpacity(0.10)
                        : AppColors.lCyan.withOpacity(0.24),
                    blurRadius: isDark ? 12 : 38,
                    spreadRadius: isDark ? 0 : -6,
                    offset: const Offset(0, 12),
                  ),
                  if (!isDark)
                    BoxShadow(
                      color: AppColors.lPurple.withOpacity(0.14),
                      blurRadius: 40,
                      spreadRadius: -8,
                      offset: const Offset(0, 18),
                    ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // IMAGE
                    Image.asset(
                      banner['image'] as String,
                      fit: BoxFit.cover,
                    ),

                    // MAIN OVERLAY
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: isDark
                              ? [
                                  const Color(0xFF050816).withOpacity(0.82),
                                  const Color(0xFF050816).withOpacity(0.34),
                                ]
                              : [
                                  const Color(0xFFEDF6FF).withOpacity(0.08),
                                  Colors.white.withOpacity(0.02),
                                ],
                        ),
                      ),
                    ),

                    // ATMOSPHERIC COLOR LAYER
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: isDark
                              ? [
                                  AppTheme.hsrCyan.withOpacity(0.025),
                                  Colors.transparent,
                                  AppTheme.hsrPurple.withOpacity(0.10),
                                ]
                              : [
                                  AppColors.lCyan.withOpacity(0.20),
                                  Colors.white.withOpacity(0.02),
                                  AppColors.lPurple.withOpacity(0.22),
                                ],
                        ),
                      ),
                    ),

                    // DEPTH OVERLAY
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: isDark
                                ? [
                                    Colors.black.withOpacity(0.12),
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.30),
                                  ]
                                : [
                                    Colors.white.withOpacity(0.08),
                                    Colors.transparent,
                                    const Color(0xFFBCD9FF).withOpacity(0.14),
                                  ],
                          ),
                        ),
                      ),
                    ),

                    // LIGHT MODE SHIMMER
                    if (!isDark)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.white.withOpacity(0.14),
                                Colors.transparent,
                                Colors.white.withOpacity(0.02),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // CONTENT
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            width: 230,
                            child: Text(
                              banner['title'] as String,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppFonts.orbitron(
                                preset: settings.fontStyle,
                                color: Colors.white,
                                fontSize: 16.5,
                                fontWeight: FontWeight.w900,
                                height: 1.08,
                                letterSpacing: 1.1,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.65),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 235,
                            child: Text(
                              banner['subtitle'] as String,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.exo2(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              gradient: LinearGradient(
                                colors: [
                                  AppTheme.hsrCyan.withValues(alpha: 0.28),
                                  AppTheme.hsrPurple.withValues(alpha: 0.24),
                                ],
                              ),
                              border: Border.all(
                                color: AppTheme.hsrCyan.withValues(alpha: 0.55),
                                width: 0.9,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'EXPLORE ARCHIVE',
                                  style: AppFonts.orbitron(
                                    preset: settings.fontStyle,
                                    color: Colors.white,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  LucideIcons.arrowRight,
                                  size: 11,
                                  color: AppTheme.hsrCyan,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // EVENT LABEL
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF0A142C).withValues(alpha: 0.78)
                              : Colors.black.withValues(alpha: 0.42),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? Colors.white12
                                : Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              LucideIcons.sparkles,
                              size: 11,
                              color: isDark
                                  ? AppTheme.hsrCyan
                                  : const Color(0xFFFFF4CC),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'EVENT',
                              style: AppFonts.orbitron(
                                preset: settings.fontStyle,
                                color: isDark
                                    ? AppTheme.hsrCyan
                                    : const Color(0xFFFFF4CC),
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    final settings = context.watch<SettingsProvider>();

    final isUltra = settings.intensity == GalaxyIntensity.ultra;

    return Container(
      margin: const EdgeInsets.fromLTRB(
        24,
        2,
        24,
        4,
      ),
      child: Stack(
        children: [
          // ATMOSPHERIC GLOW
          if (!isDark)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.lCyan.withOpacity(
                        isUltra ? 0.18 : 0.10,
                      ),
                      blurRadius: isUltra ? 46 : 26,
                      spreadRadius: -8,
                    ),
                  ],
                ),
              ),
            ),

          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              height: 46,
              decoration: BoxDecoration(
                gradient: isDark
                    ? LinearGradient(
                        colors: [
                          const Color(0xFF0A1230).withValues(alpha: 0.94),
                          const Color(0xFF101E42).withValues(alpha: 0.90),
                        ],
                      )
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.92),
                          const Color(0xFFF5F8FF).withValues(alpha: 0.86),
                          const Color(0xFFE9F0FF).withValues(alpha: 0.82),
                        ],
                      ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? AppColors.border
                      : AppColors.lBorderGlow.withValues(alpha: 0.26),
                  width: 1.2,
                ),
                boxShadow: [
                  if (!isDark)
                    BoxShadow(
                        color: Colors.white.withOpacity(0.70),
                        blurRadius: 10,
                        spreadRadius: -4,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 16),

                    Icon(
                      LucideIcons.search,
                      color: isDark ? const Color(0xFF6C86BC) : AppColors.lBlue,
                      size: 18,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (_) {
                          setState(() {});
                        },
                        style: AppFonts.orbitron(
                          preset: settings.fontStyle,
                          color: isDark ? Colors.white : AppTheme.stellarText,
                          fontSize: 10.8,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: InputDecoration(
                          hintText: 'SCAN INTERASTRAL ARCHIVES...',
                          hintStyle: AppFonts.orbitron(
                            preset: settings.fontStyle,
                            color: isDark
                                ? const Color(0xFF4A6090)
                                : AppColors.lTextDim,
                            fontSize: 9.6,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1,
                          ),
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    // RIGHT GLOW CHIP
                    if (!isDark)
                      Container(
                        margin: const EdgeInsets.only(right: 10),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.lCyan,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.lCyan.withOpacity(0.42),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs(bool isDark) {
    final settings = context.watch<SettingsProvider>();

    final isUltra = settings.intensity == GalaxyIntensity.ultra;

    final tabs = [
      'ALL',
      'RESOURCE',
      'LIGHT CONE',
    ];

    return SizedBox(
      height: 52,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
        ),
        itemCount: tabs.length,
        itemBuilder: (
          context,
          index,
        ) {
          final cat = tabs[index];

          final isSel = _activeCategory == cat;

          final color = isDark
              ? AppTheme.hsrCyan
              : (cat == 'LIGHT CONE' ? AppColors.lPurple : AppColors.lBlue);

          return GestureDetector(
            onTap: () {
              setState(() {
                _activeCategory = cat;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutQuart,
              margin: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 4,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
              ),
              decoration: BoxDecoration(
                gradient: isSel
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [
                                color.withOpacity(0.12),
                                AppTheme.hsrDeepSpace,
                              ]
                            : [
                                Colors.white.withOpacity(0.92),
                                color.withOpacity(0.18),
                              ],
                      )
                    : null,
                color: isSel
                    ? null
                    : (isDark
                        ? Colors.white.withOpacity(0.01)
                        : Colors.white.withOpacity(0.22)),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: isSel
                      ? color.withOpacity(0.85)
                      : (isDark
                          ? Colors.white10
                          : AppColors.lBorder.withOpacity(0.48)),
                  width: isSel ? 1.5 : 1,
                ),
                boxShadow: [
                  if (isSel)
                    BoxShadow(
                      color: color.withOpacity(
                        isUltra ? 0.34 : 0.18,
                      ),
                      blurRadius: isUltra ? 30 : 18,
                      spreadRadius: -4,
                      offset: const Offset(0, 8),
                    ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                cat,
                style: AppFonts.orbitron(
                  preset: settings.fontStyle,
                  color: isSel
                      ? color
                      : (isDark ? const Color(0xFF8FA8D8) : AppColors.lTextSub),
                  fontSize: 8.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMarketplaceSliver(
    List<Item> items,
    bool isDark,
    dynamic settings,
  ) {
    // LOADING: products are being fetched from the server.
    if (context.watch<InventoryProvider>().isLoading) {
      return SliverToBoxAdapter(
        child: GalaxyStateView.loading(
            context, isDark, 'SYNCING INTERASTRAL ARCHIVES...'),
      );
    }

    // EMPTY: loaded, but nothing matched the search / filter.
    if (items.isEmpty) {
      return SliverToBoxAdapter(child: GalaxyStateView.empty(isDark));
    }

    // True lazy virtualization: only visible cards are built & painted.
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.72,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => ProductCard(
            item: items[index],
            isDark: isDark,
          ),
          childCount: items.length,
        ),
      ),
    );
  }

  Widget _buildHeaderAction({
    required IconData icon,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 280,
        ),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          gradient: isDark
              ? LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.08),
                    Colors.white.withValues(alpha: 0.03),
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.92),
                    const Color(0xFFEAF2FF).withValues(alpha: 0.78),
                  ],
                ),
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark
                ? AppTheme.hsrCyan.withValues(alpha: 0.24)
                : AppColors.lBorderGlow.withValues(alpha: 0.30),
          ),
        ),
        child: Icon(
          icon,
          color: isDark ? AppTheme.hsrCyan : AppColors.lBlue,
          size: 17,
        ),
      ),
    );
  }

  Widget _buildCartAction(
    BuildContext context,
    int count,
    bool isDark,
  ) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _buildHeaderAction(
          icon: LucideIcons.shoppingCart,
          isDark: isDark,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CartScreen(),
              ),
            );
          },
        ),
        if (count > 0)
          Positioned(
            right: -4,
            top: -4,
            child: ZoomIn(
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: AppTheme.hsrDanger,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 16,
                  minHeight: 16,
                ),
                child: Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
