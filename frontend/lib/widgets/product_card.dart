import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/app_fonts.dart';
import '../core/utils/currency_formatter.dart';

import '../models/item_model.dart';

import '../providers/cart_provider.dart';
import '../providers/settings_provider.dart';

import '../screens/user/product_detail_screen.dart';
import 'common/common.dart';

/// Futuristic HSR-styled product card with rarity-driven holographic glow,
/// top accent bar, vivid item showcase stage, and high-contrast gradient CTA.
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
    final bool isDark = widget.isDark;
    final bool outOfStock = widget.item.stock <= 0;

    final Color rarityColor = widget.item.rarity == '5-star'
        ? (isDark ? const Color(0xFFFFD86B) : const Color(0xFFE59A12))
        : widget.item.rarity == '4-star'
            ? (isDark ? const Color(0xFFB58CFF) : const Color(0xFF8358E8))
            : (isDark ? const Color(0xFF38D9FF) : const Color(0xFF1F8AE6));

    final int starCount = widget.item.rarity == '5-star'
        ? 5
        : widget.item.rarity == '4-star'
            ? 4
            : 3;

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
            duration: const Duration(milliseconds: 150),
            scale: _isDown ? 0.965 : 1.0,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutQuart,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: isDark
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFF121F46),
                          Color(0xFF0C1532),
                        ],
                      )
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white.withValues(alpha: 0.96),
                          const Color(0xFFEEF4FF).withValues(alpha: 0.92),
                        ],
                      ),
                border: Border.all(
                  color: _isHover
                      ? rarityColor.withValues(alpha: isDark ? 0.80 : 0.65)
                      : rarityColor.withValues(alpha: isDark ? 0.30 : 0.28),
                  width: _isHover ? 1.5 : 1.1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: rarityColor.withValues(
                      alpha: _isHover
                          ? (isDark ? 0.28 : 0.22)
                          : (isDark ? 0.12 : 0.10),
                    ),
                    blurRadius: _isHover ? 22 : 12,
                    spreadRadius: -5,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // LUMINOUS RARITY ACCENT BAR AT TOP
                    Container(
                      height: 3,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            rarityColor.withValues(alpha: 0.25),
                            rarityColor,
                            rarityColor.withValues(alpha: 0.25),
                          ],
                        ),
                      ),
                    ),

                    // SHOWCASE STAGE
                    Expanded(
                      flex: 11,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(9, 9, 9, 4),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: RadialGradient(
                              center: const Alignment(0, -0.05),
                              radius: 0.92,
                              colors: isDark
                                  ? [
                                      rarityColor.withValues(alpha: 0.30),
                                      const Color(0xFF12214A)
                                          .withValues(alpha: 0.85),
                                      const Color(0xFF070E22),
                                    ]
                                  : [
                                      rarityColor.withValues(alpha: 0.22),
                                      const Color(0xFFEAF2FF),
                                      const Color(0xFFDCE8FA),
                                    ],
                              stops: const [0.0, 0.55, 1.0],
                            ),
                            border: Border.all(
                              color: rarityColor.withValues(
                                alpha: isDark ? 0.20 : 0.22,
                              ),
                              width: 0.9,
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Subtle orbital ring behind artwork
                              Center(
                                child: Container(
                                  width: 82,
                                  height: 82,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: rarityColor.withValues(
                                          alpha: isDark ? 0.24 : 0.22),
                                      width: 1,
                                    ),
                                  ),
                                ),
                              ),

                              // ITEM ARTWORK (bigger & brighter)
                              Center(
                                child: widget.item.imagePath != null
                                    ? Hero(
                                        tag: 'item-${widget.item.id}',
                                        child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Image.asset(
                                            widget.item.imagePath!,
                                            fit: BoxFit.contain,
                                            cacheWidth: 256,
                                            filterQuality: FilterQuality.medium,
                                            errorBuilder: (_, __, ___) => Text(
                                              widget.item.emoji,
                                              style:
                                                  const TextStyle(fontSize: 40),
                                            ),
                                          ),
                                        ),
                                      )
                                    : Text(
                                        widget.item.emoji,
                                        style: const TextStyle(fontSize: 40),
                                      ),
                              ),

                              // CRISP CATEGORY BADGE
                              Positioned(
                                top: 7,
                                right: 7,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF060E20)
                                            .withValues(alpha: 0.86)
                                        : Colors.white.withValues(alpha: 0.90),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: rarityColor.withValues(alpha: 0.55),
                                      width: 0.9,
                                    ),
                                  ),
                                  child: Text(
                                    widget.item.label,
                                    style: AppFonts.orbitron(
                                      preset: settings.fontStyle,
                                      color: isDark
                                          ? rarityColor
                                          : const Color(0xFF1A2747),
                                      fontSize: 8,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.9,
                                    ),
                                  ),
                                ),
                              ),

                              // OUT OF STOCK OVERLAY
                              if (outOfStock)
                                Positioned.fill(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      color:
                                          Colors.black.withValues(alpha: 0.52),
                                    ),
                                    alignment: Alignment.center,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF4466)
                                            .withValues(alpha: 0.94),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'OUT OF STOCK',
                                        style: AppFonts.orbitron(
                                          preset: settings.fontStyle,
                                          color: Colors.white,
                                          fontSize: 8,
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
                    ),

                    // INFO + CTA FOOTER
                    Padding(
                      padding: const EdgeInsets.fromLTRB(11, 6, 11, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 28,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                widget.item.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppFonts.orbitron(
                                  preset: settings.fontStyle,
                                  color: isDark
                                      ? Colors.white
                                      : AppTheme.stellarText,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 10.8,
                                  letterSpacing: 0.3,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: List.generate(
                              starCount,
                              (_) => Padding(
                                padding: const EdgeInsets.only(right: 1.5),
                                child: Icon(
                                  Icons.star_rounded,
                                  size: 13,
                                  color: rarityColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(3.5),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isDark
                                            ? AppTheme.hsrGold
                                                .withValues(alpha: 0.16)
                                            : const Color(0xFFFFD86B)
                                                .withValues(alpha: 0.32),
                                      ),
                                      child: Icon(
                                        LucideIcons.badgeDollarSign,
                                        size: 12,
                                        color: isDark
                                            ? AppTheme.hsrGold
                                            : const Color(0xFFD49200),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        CurrencyFormatter.format(
                                            widget.item.price),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppFonts.orbitron(
                                          preset: settings.fontStyle,
                                          color: isDark
                                              ? const Color(0xFFFFDF73)
                                              : const Color(0xFFB37B00),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () => _addToCart(context),
                                child: Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: outOfStock
                                        ? null
                                        : const LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              AppTheme.hsrCyan,
                                              AppTheme.hsrPurple,
                                            ],
                                          ),
                                    color: outOfStock
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : null,
                                    boxShadow: outOfStock
                                        ? null
                                        : [
                                            BoxShadow(
                                              color: AppTheme.hsrCyan
                                                  .withValues(alpha: 0.35),
                                              blurRadius: 10,
                                              offset: const Offset(0, 3),
                                            ),
                                          ],
                                  ),
                                  child: Icon(
                                    LucideIcons.plus,
                                    size: 15,
                                    color: outOfStock
                                        ? Colors.white30
                                        : Colors.white,
                                  ),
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
      ),
    );
  }
}
