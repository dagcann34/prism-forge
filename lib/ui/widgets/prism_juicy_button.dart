/// Hand-crafted 3D tactile arcade-jewel buttons, tap-sparkle bursts, vibrant
/// menu header ribbons, and elastic staggered entrances for PRISM FORGE.
///
/// Designed for joyful Supercell / Royal Match tactile juice — zero flat dark
/// AI-slop rectangles. Every button physically depresses its 3D bevel lip on
/// touch, springs back with overshoot (`Curves.elasticOut`), flashes a glossy
/// glass sheen, and emits a 6-star radial sparkle burst on tap.
library;

import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// 11 curated vibrant jewel-candy 3D button palettes so every action has its
/// own unmistakable joyful color identity.
enum PrismJuiceStyle {
  /// Coral-Magenta (Daily Chest / Gift)
  coral,

  /// Sunburst Gold-Amber (Trophy / Rewards / Revive)
  gold,

  /// Tropical Lagoon Cyan-Blue (Theme / Sync / Cloud)
  lagoon,

  /// Emerald Mint (Sound / Confirm / Equip)
  mint,

  /// Royal Violet-Indigo (Language / Rotate / Daily Mode)
  violet,

  /// Sky Azure (Undo Booster / Endless Mode)
  azure,

  /// Tangerine Peach (Shuffle Booster / Blitz Mode)
  tangerine,

  /// Lemon Sunbeam (AI Tactical Hint)
  lemon,

  /// Berry Orchid (Mastery Guide / Help)
  berry,

  /// Crimson Rose (Restart / Cancel)
  crimson,

  /// Electric Rainbow Plasma (Quantum Nova 100% Ready!)
  plasma,
}

class PrismJuiceSpec {
  const PrismJuiceSpec({
    required this.gradient,
    required this.lip,
    required this.glow,
    required this.ink,
    required this.rim,
  });

  final List<Color> gradient;
  final Color lip;
  final Color glow;
  final Color ink;
  final Color rim;
}

class PrismJuicePalette {
  const PrismJuicePalette._();

  static PrismJuiceSpec of(PrismJuiceStyle style) {
    switch (style) {
      case PrismJuiceStyle.coral:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFFFF5C9F), Color(0xFFFF7A3D)],
          lip: Color(0xFFB31B5B),
          glow: Color(0xFFFF5C9F),
          ink: Colors.white,
          rim: Color(0xFFFFC2DC),
        );
      case PrismJuiceStyle.gold:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFFFFE548), Color(0xFFFF9E00)],
          lip: Color(0xFFB56000),
          glow: Color(0xFFFFD60A),
          ink: Color(0xFF281200),
          rim: Color(0xFFFFF8B8),
        );
      case PrismJuiceStyle.lagoon:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFF22E8FF), Color(0xFF1D7AFC)],
          lip: Color(0xFF0A47A6),
          glow: Color(0xFF22E8FF),
          ink: Colors.white,
          rim: Color(0xFFB8FBFF),
        );
      case PrismJuiceStyle.mint:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFF34F5A4), Color(0xFF00B87C)],
          lip: Color(0xFF047857),
          glow: Color(0xFF34F5A4),
          ink: Color(0xFF04291E),
          rim: Color(0xFFC2FFE4),
        );
      case PrismJuiceStyle.violet:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFFC06CFF), Color(0xFF635BFF)],
          lip: Color(0xFF3F23A8),
          glow: Color(0xFFC06CFF),
          ink: Colors.white,
          rim: Color(0xFFEBD4FF),
        );
      case PrismJuiceStyle.azure:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFF4CC9FF), Color(0xFF2563EB)],
          lip: Color(0xFF1E3A8A),
          glow: Color(0xFF4CC9FF),
          ink: Colors.white,
          rim: Color(0xFFC7EEFF),
        );
      case PrismJuiceStyle.tangerine:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFFFFB224), Color(0xFFFF5900)],
          lip: Color(0xFFB83300),
          glow: Color(0xFFFF9100),
          ink: Colors.white,
          rim: Color(0xFFFFE4A8),
        );
      case PrismJuiceStyle.lemon:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFFFFF04D), Color(0xFFFFC107)],
          lip: Color(0xFFB47800),
          glow: Color(0xFFFFE53B),
          ink: Color(0xFF2B1800),
          rim: Color(0xFFFFFBC2),
        );
      case PrismJuiceStyle.berry:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFFFF4FC3), Color(0xFF9B2CFF)],
          lip: Color(0xFF6211A8),
          glow: Color(0xFFFF4FC3),
          ink: Colors.white,
          rim: Color(0xFFFFC7EC),
        );
      case PrismJuiceStyle.crimson:
        return const PrismJuiceSpec(
          gradient: <Color>[Color(0xFFFF4D73), Color(0xFFE11D48)],
          lip: Color(0xFF930D2E),
          glow: Color(0xFFFF4D73),
          ink: Colors.white,
          rim: Color(0xFFFFC2D0),
        );
      case PrismJuiceStyle.plasma:
        return const PrismJuiceSpec(
          gradient: <Color>[
            Color(0xFFFFEA3D),
            Color(0xFFFF47B6),
            Color(0xFF24E4FF),
          ],
          lip: Color(0xFF8E146B),
          glow: Color(0xFFFFE14D),
          ink: Colors.white,
          rim: Color(0xFFFFFFFF),
        );
    }
  }
}

/// Tactile 3D beveled jewel button with physical press depth, elastic bounce,
/// glossy glass reflection, and radial tap-sparkle burst.
class PrismJuicyButton extends StatefulWidget {
  const PrismJuicyButton({
    super.key,
    required this.style,
    required this.child,
    this.onTap,
    this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    this.borderRadius = 12,
    this.lipHeight = 3.2,
    this.enabled = true,
    this.selected = true,
    this.glow = false,
    this.showBadge = false,
    this.reducedMotion = false,
    this.customGradient,
    this.customLip,
    this.customInk,
  });

  final PrismJuiceStyle style;
  final Widget child;
  final VoidCallback? onTap;
  final double? height;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double lipHeight;
  final bool enabled;

  /// When false (e.g. inactive mode tab), renders a vivid translucent jewel tint
  /// instead of full saturation while keeping 3D press bounce.
  final bool selected;
  final bool glow;
  final bool showBadge;
  final bool reducedMotion;
  final List<Color>? customGradient;
  final Color? customLip;
  final Color? customInk;

  @override
  State<PrismJuicyButton> createState() => _PrismJuicyButtonState();
}

class _PrismJuicyButtonState extends State<PrismJuicyButton>
    with TickerProviderStateMixin {
  late final AnimationController _bounceCtrl;
  late final AnimationController _sparkleCtrl;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
      value: 1.0,
    );
    _sparkleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _bounceCtrl.dispose();
    _sparkleCtrl.dispose();
    super.dispose();
  }

  bool get _canTap => widget.enabled && widget.onTap != null;

  void _handleTapDown(TapDownDetails _) {
    if (!_canTap) return;
    setState(() => _pressed = true);
  }

  void _handleTapCancel() {
    if (!_pressed) return;
    setState(() => _pressed = false);
  }

  void _handleTapUp(TapUpDetails _) {
    if (_pressed) {
      setState(() => _pressed = false);
    }
  }

  void _handleTap() {
    if (!_canTap) return;
    if (!widget.reducedMotion) {
      _bounceCtrl.forward(from: 0.0);
      _sparkleCtrl.forward(from: 0.0);
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final spec = PrismJuicePalette.of(widget.style);
    final baseGradient = widget.customGradient ?? spec.gradient;
    final lipColor = widget.customLip ?? spec.lip;
    final inkColor = widget.customInk ?? spec.ink;

    final effectiveGradient = widget.selected
        ? baseGradient
        : baseGradient
              .map((c) => c.withValues(alpha: 0.24))
              .toList(growable: false);
    final effectiveLip = widget.selected
        ? lipColor
        : lipColor.withValues(alpha: 0.32);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: _canTap ? _handleTap : null,
      child: Opacity(
        opacity: widget.enabled ? 1.0 : 0.44,
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[_bounceCtrl, _sparkleCtrl]),
          builder: (context, child) {
            final bounceT = _bounceCtrl.value;
            final elasticScale = _pressed
                ? 0.93
                : (widget.reducedMotion || bounceT >= 1.0)
                ? 1.0
                : 0.92 + 0.08 * Curves.elasticOut.transform(bounceT);
            final currentLip = _pressed ? 0.6 : widget.lipHeight;
            final sinkY = _pressed ? (widget.lipHeight - 0.6) : 0.0;

            return Transform.scale(
              scale: elasticScale,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: <Widget>[
                  // 3D Extruded Bottom Lip + Glossy Jewel Cap
                  Padding(
                    padding: EdgeInsets.only(top: sinkY),
                    child: Container(
                      height: widget.height,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          widget.borderRadius,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: effectiveGradient,
                        ),
                        border: Border.all(
                          color: widget.selected
                              ? spec.rim.withValues(alpha: 0.85)
                              : baseGradient.first.withValues(alpha: 0.55),
                          width: widget.glow ? 1.8 : 1.25,
                        ),
                        boxShadow: <BoxShadow>[
                          if (currentLip > 0.2)
                            BoxShadow(
                              color: effectiveLip,
                              offset: Offset(0, currentLip),
                              blurRadius: 0,
                            ),
                          if (widget.selected && (widget.glow || !_pressed))
                            BoxShadow(
                              color: spec.glow.withValues(
                                alpha: widget.glow ? 0.52 : 0.28,
                              ),
                              blurRadius: widget.glow ? 12 : 6,
                              offset: const Offset(0, 3),
                            ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          math.max(0, widget.borderRadius - 1),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: <Widget>[
                            // Glossy upper candy/crystal highlight dome
                            if (widget.selected)
                              Positioned(
                                top: 1,
                                left: 3,
                                right: 3,
                                height: 10,
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(
                                          math.max(2, widget.borderRadius - 2),
                                        ),
                                        bottom: const Radius.circular(99),
                                      ),
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: <Color>[
                                          Colors.white.withValues(alpha: 0.44),
                                          Colors.white.withValues(alpha: 0.04),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            Padding(
                              padding: widget.padding,
                              child: IconTheme(
                                data: IconThemeData(color: inkColor, size: 16),
                                child: DefaultTextStyle.merge(
                                  style: TextStyle(
                                    color: inkColor,
                                    fontWeight: FontWeight.w900,
                                    shadows: widget.selected &&
                                            inkColor == Colors.white
                                        ? <Shadow>[
                                            Shadow(
                                              color: effectiveLip.withValues(
                                                alpha: 0.72,
                                              ),
                                              offset: const Offset(0, 1),
                                              blurRadius: 1,
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: child!,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Radial 6-Star Tap Sparkle Burst!
                  if (!widget.reducedMotion && _sparkleCtrl.value < 0.99)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _ButtonSparklePainter(
                            progress: _sparkleCtrl.value,
                            color: spec.rim,
                            accent: spec.glow,
                          ),
                        ),
                      ),
                    ),

                  // Glowing Notification Dot
                  if (widget.showBadge)
                    Positioned(
                      top: -3,
                      right: -3,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEE32),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.6),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: const Color(0xFFFFD60A).withValues(
                                alpha: 0.8,
                              ),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _ButtonSparklePainter extends CustomPainter {
  const _ButtonSparklePainter({
    required this.progress,
    required this.color,
    required this.accent,
  });

  final double progress;
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOutCubic.transform(progress);
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    if (alpha <= 0.02) return;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final rx = size.width * 0.56 + 14 * t;
    final ry = size.height * 0.62 + 12 * t;

    for (var i = 0; i < 6; i++) {
      final angle = (math.pi * 2 * i / 6) + 0.35;
      final px = cx + math.cos(angle) * rx;
      final py = cy + math.sin(angle) * ry;
      final r = (4.6 - 2.6 * t).clamp(1.2, 5.0);
      final paint = Paint()
        ..color = (i.isEven ? Colors.white : accent).withValues(alpha: alpha);

      final path = Path()
        ..moveTo(px, py - r)
        ..lineTo(px + r * 0.36, py - r * 0.36)
        ..lineTo(px + r, py)
        ..lineTo(px + r * 0.36, py + r * 0.36)
        ..lineTo(px, py + r)
        ..lineTo(px - r * 0.36, py + r * 0.36)
        ..lineTo(px - r, py)
        ..lineTo(px - r * 0.36, py - r * 0.36)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ButtonSparklePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Colorful jewel ribbon header for all PRISM FORGE in-game bottom sheets &
/// menus, replacing drab dark-gray modal bars with sunlit arcade polish.
class PrismMenuHeaderRibbon extends StatelessWidget {
  const PrismMenuHeaderRibbon({
    super.key,
    required this.title,
    required this.gradient,
    required this.onClose,
    this.subtitle,
    this.trailing,
    this.reducedMotion = false,
  });

  final String title;
  final String? subtitle;
  final List<Color> gradient;
  final VoidCallback onClose;
  final Widget? trailing;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.45),
          width: 1.4,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: gradient.first.withValues(alpha: 0.36),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    shadows: <Shadow>[
                      Shadow(
                        color: Color(0x66000000),
                        offset: Offset(0, 1.2),
                        blurRadius: 2,
                      ),
                    ],
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 6),
            trailing!,
          ],
          const SizedBox(width: 6),
          PrismJuicyButton(
            style: PrismJuiceStyle.crimson,
            height: 32,
            borderRadius: 10,
            lipHeight: 2.5,
            padding: const EdgeInsets.symmetric(horizontal: 7),
            reducedMotion: reducedMotion,
            onTap: onClose,
            child: const Icon(Icons.close_rounded, size: 17),
          ),
        ],
      ),
    );
  }
}

/// Elastic pop-in entrance wrapper for menu cards (instant when reducedMotion).
class PrismPopIn extends StatelessWidget {
  const PrismPopIn({
    super.key,
    required this.child,
    this.delayIndex = 0,
    this.reducedMotion = false,
  });

  final Widget child;
  final int delayIndex;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    if (reducedMotion) return child;
    final durationMs = 240 + (delayIndex.clamp(0, 6) * 45);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: durationMs),
      curve: Curves.easeOutBack,
      builder: (context, v, c) {
        final clamped = v.clamp(0.0, 1.0);
        return Opacity(
          opacity: clamped,
          child: Transform.scale(
            scale: 0.88 + 0.12 * v,
            child: Transform.translate(
              offset: Offset(0, (1.0 - clamped) * 10),
              child: c,
            ),
          ),
        );
      },
      child: child,
    );
  }
}
