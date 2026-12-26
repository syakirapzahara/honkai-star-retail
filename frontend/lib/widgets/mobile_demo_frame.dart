import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Wraps the app in a realistic smartphone chassis when viewed on desktop/tablet
/// web browsers so the layout, MediaQuery, dialogs, bottom sheets, and snackbars
/// behave identically to a real mobile device.
///
/// On actual mobile phones (viewport width <= 520px) or native mobile builds,
/// renders fullscreen with zero frame overhead.
class MobileDemoFrame extends StatelessWidget {
  static const double phoneWidth = 393.0;
  static const double phoneHeight = 852.0;
  static const double _desktopBreakpoint = 520.0;

  final Widget child;
  final bool isDark;
  final double fontScale;

  const MobileDemoFrame({
    super.key,
    required this.child,
    required this.isDark,
    required this.fontScale,
  });

  @override
  Widget build(BuildContext context) {
    final outerMedia = MediaQuery.of(context);
    final bool usePhoneFrame =
        kIsWeb && outerMedia.size.width > _desktopBreakpoint;

    if (!usePhoneFrame) {
      return MediaQuery(
        data: outerMedia.copyWith(
          textScaler: TextScaler.linear(fontScale),
        ),
        child: child,
      );
    }

    const screenPadding = EdgeInsets.only(top: 50, bottom: 22);
    final phoneMedia = outerMedia.copyWith(
      size: const Size(phoneWidth, phoneHeight),
      padding: screenPadding,
      viewPadding: screenPadding,
      viewInsets: EdgeInsets.zero,
      textScaler: TextScaler.linear(fontScale),
    );

    return ColoredBox(
      color: isDark ? const Color(0xFF040914) : const Color(0xFFCAD9F2),
      child: Stack(
        children: [
          // Subtle cosmic radial aura behind the phone
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.15),
                    radius: 0.95,
                    colors: isDark
                        ? const [
                            Color(0xFF10254B),
                            Color(0xFF071124),
                            Color(0xFF030711),
                          ]
                        : const [
                            Color(0xFFEAF2FF),
                            Color(0xFFD2E2FA),
                            Color(0xFFB9CEEF),
                          ],
                  ),
                ),
              ),
            ),
          ),

          // Centered phone mockup: render at native 1:1 scale when viewport
          // fits, and scale down cleanly only on shorter laptop screens.
          Center(
            child: LayoutBuilder(
              builder: (context, constraints) {
                const chassisW = phoneWidth + 32;
                const chassisH = phoneHeight + 24;
                final availW = (constraints.maxWidth - 32).clamp(240.0, 9999.0);
                final availH =
                    (constraints.maxHeight - 28).clamp(400.0, 9999.0);
                final scale = (availW / chassisW < availH / chassisH
                        ? availW / chassisW
                        : availH / chassisH)
                    .clamp(0.5, 1.0);

                final chassis = _buildPhoneChassis(phoneMedia);
                if (scale >= 0.995) return chassis;
                return Transform.scale(
                  scale: scale,
                  child: chassis,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneChassis(MediaQueryData phoneMedia) {
    const double bezel = 12.0;
    const double outerRadius = 54.0;
    const double innerRadius = 42.0;

    return SizedBox(
      width: phoneWidth + (bezel * 2) + 8,
      height: phoneHeight + (bezel * 2),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left hardware buttons (mute + volume)
          Positioned(
            left: 0,
            top: 138,
            child: _sideButton(height: 28),
          ),
          Positioned(
            left: 0,
            top: 184,
            child: _sideButton(height: 54),
          ),
          Positioned(
            left: 0,
            top: 252,
            child: _sideButton(height: 54),
          ),
          // Right hardware button (power)
          Positioned(
            right: 0,
            top: 204,
            child: _sideButton(height: 78),
          ),

          // Metallic titanium outer frame
          Container(
            width: phoneWidth + (bezel * 2),
            height: phoneHeight + (bezel * 2),
            padding: const EdgeInsets.all(bezel),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(outerRadius),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF2B3448),
                  Color(0xFF111722),
                  Color(0xFF1E2638),
                ],
              ),
              border: Border.all(
                color: isDark
                    ? const Color(0xFF4A608A).withValues(alpha: 0.45)
                    : const Color(0xFF334155).withValues(alpha: 0.55),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.65 : 0.30),
                  blurRadius: 64,
                  spreadRadius: -8,
                  offset: const Offset(0, 28),
                ),
                BoxShadow(
                  color: (isDark
                          ? const Color(0xFF00D4FF)
                          : const Color(0xFF3A60A0))
                      .withValues(alpha: isDark ? 0.14 : 0.12),
                  blurRadius: 48,
                  spreadRadius: -12,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(innerRadius),
              child: SizedBox(
                width: phoneWidth,
                height: phoneHeight,
                child: MediaQuery(
                  data: phoneMedia,
                  child: ScaffoldMessenger(
                    child: Stack(
                      children: [
                        Positioned.fill(child: child),
                        _buildStatusBar(),
                        _buildHomeIndicator(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sideButton({required double height}) {
    return Container(
      width: 4,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF2B3448),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildStatusBar() {
    final fg = isDark ? Colors.white : const Color(0xFF1A2747);

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 50,
      child: IgnorePointer(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Dynamic Island pill
              Container(
                width: 112,
                height: 30,
                decoration: BoxDecoration(
                  color: const Color(0xFF05070B),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                    width: 0.8,
                  ),
                ),
                child: Align(
                  alignment: const Alignment(0.62, 0),
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFF0D1B36),
                      border: Border.all(
                        color: const Color(0xFF1E3A6E).withValues(alpha: 0.6),
                        width: 1,
                      ),
                    ),
                  ),
                ),
              ),

              // Left clock + right status icons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '9:41',
                    style: TextStyle(
                      color: fg,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.signal_cellular_4_bar_rounded,
                          size: 14, color: fg),
                      const SizedBox(width: 5),
                      Icon(Icons.wifi_rounded, size: 15, color: fg),
                      const SizedBox(width: 5),
                      Container(
                        width: 22,
                        height: 11,
                        padding: const EdgeInsets.all(1.5),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: fg.withValues(alpha: 0.8),
                            width: 1.1,
                          ),
                          borderRadius: BorderRadius.circular(3.5),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            color: fg,
                            borderRadius: BorderRadius.circular(1.5),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeIndicator() {
    return Positioned(
      bottom: 8,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            width: 132,
            height: 5,
            decoration: BoxDecoration(
              color: (isDark ? Colors.white : const Color(0xFF1A2747))
                  .withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}
