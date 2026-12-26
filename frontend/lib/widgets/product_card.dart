import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/app_fonts.dart';
import '../core/utils/currency_formatter.dart';

import '../models/item_model.dart';
import '../models/settings_model.dart';

import '../providers/cart_provider.dart';
import '../providers/settings_provider.dart';

import '../screens/user/product_detail_screen.dart';
import 'common/common.dart';

/// Grid card for one product. Optimized with RepaintBoundary, cached image
/// decode size, and zero per-card BackdropFilter so scrolling stays 60fps.
class ProductCard extends StatefulWidget {
  final Item item;
  final bool isDark;

  const ProductCard({
    super.key,
    required this.item,
    required this.isDark,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _isDown = false;
  bool _isHover = false;

  void _addToCart(BuildContext context) {
    if (widget.item.stock <= 0) {
      GalaxyToast.error(context, '${widget.item.name} is out of stock');
      return;
    }
    context.read<CartProvider>().addToCart(widget.item, 1);
    GalaxyToast.success(context, '${widget.item.name} added to cart');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final bool isUltra = settings.intensity == GalaxyIntensity.ultra;

    final themeColor = widget.item.category == 'RESOURCE'
        ? AppTheme.hsrCyan
        : AppTheme.hsrPurple;

    final rarityColor = widget.item.rarity == '5-star'
        ? (widget.isDark ? const Color(0xFFFFD84D) : const Color(0xFFF5A623))
        : widget.item.rarity == '4-star'
            ? const Color(0xFFB889FF)
            : const Color(0xFF6EC8FF);

    final labelBgLightMode = widget.item.label == 'LC'
        ? const Color(0xFFC4B5FD).withValues(alpha: 0.90)
        : const Color(0xFFA5F3FC).withValues(alpha: 0.90);

    final bool outOfStock = widget.item.stock <= 0;

    return RepaintBoundary(
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHover = true),
        onExit: (_) => setState(() => _isHover = false),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _isDown = true),
          onTapUp: (_) => setState(() => _isDown = false),
          onTapCancel: () => setState(() => _isDown = false),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(item: widget.item),
              ),
            );
          },
          child: AnimatedScale(
            duration: const Duration(milliseconds: 160),
            scale: _isDown ? 0.975 : 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutQuart,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: widget.isDark
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF101A3A), Color(0xFF15224D)],
                      )
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.90),
                          const Color(0xFFF6F9FF).withValues(alpha: 0.84),
                          const Color(0xFFE8EEFF).withValues(alpha: 0.78),
                        ],
                      ),
                border: Border.all(
                  color: _isHover
                      ? themeColor.withValues(
                          alpha: widget.isDark ? 0.55 : 0.40)
                      : (widget.isDark
                          ? Colors.white10
                          : Colors.white.withValues(alpha: 0.65)),
                  width: _isHover ? 1.4 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: themeColor.withValues(
                      alpha: _isHover
                          ? (widget.isDark ? 0.22 : 0.20)
                          : (widget.isDark ? 0.10 : 0.10),
                    ),
                    blurRadius: _isHover ? 24 : 12,
                    spreadRadius: -6,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                      child: Stack(
                        children: [
                          // GLASS IMAGE AREA
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: widget.isDark
                                    ? Colors.white.withValues(alpha: 0.04)
                                    : Colors.white.withValues(alpha: 0.72),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: widget.isDark
                                    ? [
                                        themeColor.withValues(
                                            alpha: _isHover ? 0.16 : 0.08),
                                        Colors.transparent,
                                      ]
                                    : [
                                        themeColor.withValues(
                                            alpha: _isHover ? 0.18 : 0.11),
                                        Colors.white.withValues(alpha: 0.05),
                                        Colors.transparent,
                                      ],
                              ),
                            ),
                          ),

                          // SOFT RADIAL GLOW (zero-blur GPU cost)
                          Positioned(
                            bottom: -18,
                            right: -18,
                            child: IgnorePointer(
                              child: Container(
                                width: isUltra ? 120 : 96,
                                height: isUltra ? 120 : 96,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      themeColor.withValues(
                                          alpha: widget.isDark ? 0.24 : 0.22),
                                      themeColor.withValues(alpha: 0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // IMAGE
                          Center(
                            child: widget.item.imagePath != null
                                ? Hero(
                                    tag: 'item-${widget.item.id}',
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Image.asset(
                                        widget.item.imagePath!,
                                        fit: BoxFit.contain,
                                        cacheWidth: 256,
                                        filterQuality: FilterQuality.medium,
                                        errorBuilder: (_, __, ___) => Text(
                                          widget.item.emoji,
                                          style: const TextStyle(fontSize: 42),
                                        ),
                                      ),
                                    ),
                                  )
                                : Text(
                                    widget.item.emoji,
                                    style: const TextStyle(fontSize: 42),
                                  ),
                          ),

                          // LABEL CHIP (no BackdropFilter for 60fps scroll)
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: widget.isDark
                                    ? const Color(0xFF0A142C)
                                        .withValues(alpha: 0.78)
                                    : labelBgLightMode,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: widget.isDark
                                      ? Colors.white12
                                      : Colors.white.withValues(alpha: 0.55),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                widget.item.label,
                                style: AppFonts.orbitron(
                                  preset: settings.fontStyle,
                                  color: widget.isDark
                                      ? Colors.white70
                                      : const Color(0xFF1A2A4A),
                                  fontSize: 7,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ),

                          // OUT OF STOCK overlay
                          if (outOfStock)
                            Positioned.fill(
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: Colors.black.withValues(alpha: 0.42),
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFF5C7A)
                                        .withValues(alpha: 0.92),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'OUT OF STOCK',
                                    style: AppFonts.orbitron(
                                      preset: settings.fontStyle,
                                      color: Colors.white,
                                      fontSize: 7.5,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.item.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.orbitron(
                            preset: settings.fontStyle,
                            color: widget.isDark
                                ? Colors.white.withValues(alpha: 0.94)
                                : AppTheme.stellarText,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.8,
                            letterSpacing: 0.4,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: List.generate(
                            widget.item.rarity == '5-star'
                                ? 5
                                : widget.item.rarity == '4-star'
                                    ? 4
                                    : 3,
                            (index) => Padding(
                              padding: const EdgeInsets.only(right: 2),
                              child: Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: rarityColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: widget.isDark
                                          ? AppTheme.hsrGold
                                              .withValues(alpha: 0.12)
                                          : const Color(0xFFFFD86B)
                                              .withValues(alpha: 0.26),
                                    ),
                                    child: Icon(
                                      LucideIcons.badgeDollarSign,
                                      size: 13,
                                      color: widget.isDark
                                          ? AppTheme.hsrGold
                                          : const Color(0xFFE0A92B),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      CurrencyFormatter.format(
                                          widget.item.price),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppFonts.orbitron(
                                        preset: settings.fontStyle,
                                        color: widget.isDark
                                            ? AppTheme.hsrGold
                                            : const Color(0xFFB8860B),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _addToCart(context),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      themeColor.withValues(
                                          alpha: _isHover ? 0.32 : 0.18),
                                      themeColor.withValues(
                                          alpha: _isHover ? 0.16 : 0.08),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: themeColor.withValues(alpha: 0.30),
                                  ),
                                ),
                                child: Icon(LucideIcons.plus,
                                    size: 14, color: themeColor),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
