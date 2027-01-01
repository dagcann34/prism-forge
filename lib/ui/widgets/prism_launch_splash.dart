/// Sleek animated crystal-refraction Launch Splash / Title Curtain for PRISM FORGE.
///
/// Features:
/// - Procedural 60fps CustomPainter backdrop with aurora curtains, twinkling
///   crystal dust, and a central 6-facet rotating crystal prism splitting a
///   pure white light ray into 6 glowing rainbow refracted beams
/// - Elastic `PRISM FORGE` wordmark reveal with luminous specular sweep
/// - Clean, clutter-free 2-button entry (`▶ PLAY / RESUME` + `✨ HOW TO PLAY`)
/// - Respects `reducedMotion` so accessibility & Flutter widget tests settle cleanly
library;

import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../engine/models.dart';
import 'prism_juicy_button.dart';

class PrismLaunchSplash extends StatefulWidget {
  const PrismLaunchSplash({
    super.key,
    required this.locale,
    required this.hasResumableRun,
    required this.currentStage,
    required this.reducedMotion,
    required this.onPlay,
    required this.onHowToPlay,
    required this.onToggleLocale,
    this.gamesConnected = false,
    this.gamesDisplayName = '',
    this.gamesServiceName = 'Game Center / Google Play',
    this.onTapSignInGames,
  });

  final AppLocale locale;
  final bool hasResumableRun;
  final int currentStage;
  final bool reducedMotion;
  final VoidCallback onPlay;
  final VoidCallback onHowToPlay;
  final VoidCallback onToggleLocale;
  final bool gamesConnected;
  final String gamesDisplayName;
  final String gamesServiceName;
  final VoidCallback? onTapSignInGames;

  @override
  State<PrismLaunchSplash> createState() => _PrismLaunchSplashState();
}

class _PrismLaunchSplashState extends State<PrismLaunchSplash>
    with TickerProviderStateMixin {
  late final AnimationController _ambientCtrl;
  late final AnimationController _entranceCtrl;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
      value: 0.25,
    );
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      value: widget.reducedMotion ? 1.0 : 0.0,
    );
    if (!widget.reducedMotion) {
      _ambientCtrl.repeat();
      _entranceCtrl.forward();
    }
  }

  @override
  void didUpdateWidget(covariant PrismLaunchSplash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reducedMotion && _ambientCtrl.isAnimating) {
      _ambientCtrl.stop();
      _entranceCtrl.value = 1.0;
    } else if (!widget.reducedMotion && !_ambientCtrl.isAnimating) {
      _ambientCtrl.repeat();
    }
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _entranceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isTr = widget.locale == AppLocale.tr;

    return Material(
      color: const Color(0xFF0A102E),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Animated Crystal Prism Light Refraction Backdrop
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: Listenable.merge(<Listenable>[
                _ambientCtrl,
                _entranceCtrl,
              ]),
              builder: (context, _) => CustomPaint(
                painter: _PrismSplashBackdropPainter(
                  phase: _ambientCtrl.value,
                  reveal: Curves.easeOutCubic.transform(_entranceCtrl.value),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              child: Column(
                children: <Widget>[
                  // Minimal top bar: Optional Apple / Google Play Identity + Language chip
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      if (widget.onTapSignInGames != null ||
                          widget.gamesConnected)
                        Flexible(
                          child: PrismJuicyButton(
                            key: const ValueKey<String>(
                              'splash_games_signin_button',
                            ),
                            style: widget.gamesConnected
                                ? PrismJuiceStyle.mint
                                : PrismJuiceStyle.lagoon,
                            height: 32,
                            borderRadius: 11,
                            lipHeight: 2.5,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            reducedMotion: widget.reducedMotion,
                            onTap: widget.gamesConnected
                                ? null
                                : widget.onTapSignInGames,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  widget.gamesConnected
                                      ? Icons.verified_user_rounded
                                      : Icons.sports_esports_rounded,
                                  size: 14.5,
                                ),
                                const SizedBox(width: 5),
                                Flexible(
                                  child: Text(
                                    widget.gamesConnected
                                        ? (widget.gamesDisplayName.isNotEmpty
                                              ? widget.gamesDisplayName
                                              : widget.gamesServiceName)
                                        : (isTr
                                              ? '${widget.gamesServiceName} Giriş'
                                              : 'Sign in • ${widget.gamesServiceName}'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      const SizedBox(width: 8),
                      PrismJuicyButton(
                        key: const ValueKey<String>('splash_lang_button'),
                        style: PrismJuiceStyle.violet,
                        height: 32,
                        borderRadius: 11,
                        lipHeight: 2.5,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        reducedMotion: widget.reducedMotion,
                        onTap: widget.onToggleLocale,
                        child: Text(
                          widget.locale.name.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // Central Spinning 6-Facet Crystal Prism Emblem + Wordmark
                  AnimatedBuilder(
                    animation: Listenable.merge(<Listenable>[
                      _ambientCtrl,
                      _entranceCtrl,
                    ]),
                    builder: (context, _) {
                      final pop = widget.reducedMotion
                          ? 1.0
                          : Curves.easeOutBack.transform(_entranceCtrl.value);
                      final bob = widget.reducedMotion
                          ? 0.0
                          : math.sin(_ambientCtrl.value * math.pi * 2) * 5.0;
                      return Opacity(
                        opacity: _entranceCtrl.value.clamp(0.0, 1.0),
                        child: Transform.translate(
                          offset: Offset(0, bob),
                          child: Transform.scale(
                            scale: 0.72 + 0.28 * pop,
                            child: SizedBox(
                              width: 146,
                              height: 146,
                              child: CustomPaint(
                                painter: _HeroPrismEmblemPainter(
                                  phase: _ambientCtrl.value,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 18),

                  // Luminous Title & Tagline
                  AnimatedBuilder(
                    animation: _entranceCtrl,
                    builder: (context, child) {
                      final t = Curves.easeOutCubic.transform(
                        _entranceCtrl.value,
                      );
                      return Opacity(
                        opacity: t,
                        child: Transform.translate(
                          offset: Offset(0, (1 - t) * 18),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      children: <Widget>[
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: <Color>[
                              Color(0xFFA5FAFF),
                              Color(0xFFFFFFFF),
                              Color(0xFFFFEE58),
                              Color(0xFFFF78C4),
                            ],
                          ).createShader(bounds),
                          child: const Text(
                            'PRISM FORGE',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.2,
                              shadows: <Shadow>[
                                Shadow(
                                  color: Color(0x8800D4FF),
                                  blurRadius: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isTr
                              ? 'Gerçek Zamanlı Optik Lazer & Ayna Bulmacası'
                              : 'Real-Time Optical Laser & Mirror Puzzle',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.86),
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: const Color(0xFF80F7FF).withValues(
                                alpha: 0.45,
                              ),
                            ),
                          ),
                          child: Text(
                            isTr
                                ? '✨ 150 Optik Oda • 7 Diyar • Nova Patlama & Zor Mod'
                                : '✨ 150 Optical Labs • 7 Realms • Nova Shatter & Hard Mode',
                            style: const TextStyle(
                              color: Color(0xFFD9FBFF),
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 3),

                  // Clean 2-Button Action Dock (Play / Resume + How To Play)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        PrismJuicyButton(
                          key: const ValueKey<String>('splash_play_button'),
                          style: PrismJuiceStyle.mint,
                          height: 54,
                          borderRadius: 17,
                          lipHeight: 4.4,
                          glow: true,
                          reducedMotion: widget.reducedMotion,
                          onTap: widget.onPlay,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(Icons.play_arrow_rounded, size: 26),
                              const SizedBox(width: 6),
                              Text(
                                widget.hasResumableRun
                                    ? (isTr
                                          ? 'DEVAM ET (#${widget.currentStage})'
                                          : 'RESUME (#${widget.currentStage})')
                                    : (isTr ? 'OYNA' : 'PLAY'),
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.9,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        PrismJuicyButton(
                          key: const ValueKey<String>(
                            'splash_how_to_play_button',
                          ),
                          style: PrismJuiceStyle.gold,
                          height: 46,
                          borderRadius: 15,
                          lipHeight: 3.6,
                          reducedMotion: widget.reducedMotion,
                          onTap: widget.onHowToPlay,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(Icons.auto_stories_rounded, size: 19),
                              const SizedBox(width: 7),
                              Text(
                                isTr ? 'NASIL OYNANIR?' : 'HOW TO PLAY',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrismSplashBackdropPainter extends CustomPainter {
  const _PrismSplashBackdropPainter({
    required this.phase,
    required this.reveal,
  });

  final double phase;
  final double reveal;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Deep luminous cosmic jewel gradient
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF150B42),
            Color(0xFF281674),
            Color(0xFF0E295E),
          ],
        ).createShader(rect),
    );

    final cx = size.width / 2;
    final cy = size.height * 0.38;

    // 6 Rainbow Refracted Light Rays fanning outward from center prism
    const rayColors = <Color>[
      Color(0xFF00E5FF),
      Color(0xFF34F5A4),
      Color(0xFFFFEE32),
      Color(0xFFFF8A2B),
      Color(0xFFFF4FC3),
      Color(0xFFA855F7),
    ];
    final maxLen = math.max(size.width, size.height) * 0.85 * reveal;
    for (var i = 0; i < rayColors.length; i++) {
      final baseAngle =
          (math.pi * 2 * i / rayColors.length) + phase * math.pi * 0.4;
      const spread = 0.14;
      final path = Path()
        ..moveTo(cx, cy)
        ..lineTo(
          cx + math.cos(baseAngle - spread) * maxLen,
          cy + math.sin(baseAngle - spread) * maxLen,
        )
        ..lineTo(
          cx + math.cos(baseAngle + spread) * maxLen,
          cy + math.sin(baseAngle + spread) * maxLen,
        )
        ..close();

      canvas.drawPath(
        path,
        Paint()
          ..shader = RadialGradient(
            center: Alignment.center,
            radius: 0.9,
            colors: <Color>[
              rayColors[i].withValues(alpha: 0.34),
              rayColors[i].withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(cx, cy), radius: math.max(10, maxLen)),
          ),
      );
    }

    // Soft central crystal halo
    canvas.drawCircle(
      Offset(cx, cy),
      size.width * 0.42,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            const Color(0xFF7DF9FF).withValues(alpha: 0.28),
            const Color(0xFFFF4FC3).withValues(alpha: 0.1),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(cx, cy), radius: size.width * 0.42),
        ),
    );

    // Floating twinkling prism dust motes
    for (var i = 0; i < 24; i++) {
      final fx = ((i * 73.13 + phase * 18 * (i.isEven ? 1 : -1)) % 100) / 100;
      final fy = ((i * 41.7 + phase * 24) % 100) / 100;
      final twinkle =
          0.3 + 0.7 * math.sin((phase * 2 * math.pi) + i * 1.1).abs();
      final r = 1.6 + (i % 3) * 1.2;
      canvas.drawCircle(
        Offset(fx * size.width, fy * size.height),
        r,
        Paint()
          ..color = rayColors[i % rayColors.length].withValues(
            alpha: 0.55 * twinkle,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PrismSplashBackdropPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.reveal != reveal;
}

class _HeroPrismEmblemPainter extends CustomPainter {
  const _HeroPrismEmblemPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.46;

    // Outer rotating iridescent halo ring
    canvas.drawCircle(
      Offset(cx, cy),
      r * 1.06,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..shader = SweepGradient(
          transform: GradientRotation(phase * math.pi * 2),
          colors: const <Color>[
            Color(0xFF00E5FF),
            Color(0xFFFFEE32),
            Color(0xFFFF4FC3),
            Color(0xFF34F5A4),
            Color(0xFF00E5FF),
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
    );

    // 6-Facet Jewel Crystal Diamond
    final top = Offset(cx, cy - r * 0.92);
    final left = Offset(cx - r * 0.76, cy - r * 0.16);
    final right = Offset(cx + r * 0.76, cy - r * 0.16);
    final botL = Offset(cx - r * 0.48, cy + r * 0.62);
    final botR = Offset(cx + r * 0.48, cy + r * 0.62);
    final bottom = Offset(cx, cy + r * 0.94);
    final innerT = Offset(cx, cy - r * 0.42);
    final innerL = Offset(cx - r * 0.34, cy - r * 0.02);
    final innerR = Offset(cx + r * 0.34, cy - r * 0.02);
    final innerB = Offset(cx, cy + r * 0.46);

    void drawFacet(List<Offset> pts, List<Color> colors) {
      final path = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        path.lineTo(pts[i].dx, pts[i].dy);
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
      );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = Colors.white.withValues(alpha: 0.45),
      );
    }

    drawFacet(
      <Offset>[top, left, innerL, innerT],
      const <Color>[Color(0xFFA5FAFF), Color(0xFF00D2FF)],
    );
    drawFacet(
      <Offset>[top, innerT, innerR, right],
      const <Color>[Color(0xFFFFF8B0), Color(0xFFFFC800)],
    );
    drawFacet(
      <Offset>[left, botL, innerL],
      const <Color>[Color(0xFF38D6FF), Color(0xFF6D28D9)],
    );
    drawFacet(
      <Offset>[right, innerR, botR],
      const <Color>[Color(0xFFFF78B4), Color(0xFFFF1E84)],
    );
    drawFacet(
      <Offset>[botL, bottom, innerB, innerL],
      const <Color>[Color(0xFF34F5A4), Color(0xFF0095D9)],
    );
    drawFacet(
      <Offset>[botR, innerR, innerB, bottom],
      const <Color>[Color(0xFFE040FB), Color(0xFF621BC9)],
    );
    drawFacet(
      <Offset>[innerT, innerR, innerB, innerL],
      <Color>[
        Colors.white.withValues(alpha: 0.94),
        const Color(0xFFD6FBFF).withValues(alpha: 0.85),
      ],
    );

    // Center pulsing 4-point star flare
    final sr = r * (0.30 + 0.05 * math.sin(phase * math.pi * 4));
    final star = Path()
      ..moveTo(cx, cy - sr)
      ..lineTo(cx + sr * 0.28, cy - sr * 0.28)
      ..lineTo(cx + sr, cy)
      ..lineTo(cx + sr * 0.28, cy + sr * 0.28)
      ..lineTo(cx, cy + sr)
      ..lineTo(cx - sr * 0.28, cy + sr * 0.28)
      ..lineTo(cx - sr, cy)
      ..lineTo(cx - sr * 0.28, cy - sr * 0.28)
      ..close();
    canvas.drawPath(star, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _HeroPrismEmblemPainter oldDelegate) =>
      oldDelegate.phase != phase;
}
