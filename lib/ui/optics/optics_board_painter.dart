/// High-craft 60fps real-time RGB Optical Laser & Mirror CustomPainter for PRISM FORGE 2.1.
///
/// Renders:
/// - Per-chamber lush themed optical workbench (12 distinct themes)
/// - 4 unlockable Laser Beam Styles (Classic Neon, Golden Alchemy, Aurora Veil, Quantum Plasma)
/// - Quantum Wormhole Portals (paired rotating vortex rings)
/// - Overload Hazard Dark Crystals (pulsing crimson short-circuit warning sparks)
/// - Player-placed inventory piece indicators
/// - Radiant Victory Showcase Animation (beam surge + expanding receiver shockwaves + prism sparkles!)
library;

import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../optics/optics_engine.dart';
import '../../optics/optics_themes.dart';

class OpticsBoardPainter extends CustomPainter {
  const OpticsBoardPainter({
    required this.engine,
    required this.theme,
    required this.beamStyle,
    required this.phase,
    required this.reducedMotion,
    this.hint,
    this.lastTappedCell,
    this.victoryProgress = 0.0,
  });

  final OpticsEngine engine;
  final OpticalChamberTheme theme;
  final LaserBeamStyle beamStyle;
  final double phase; // 0..1 continuous animation loop
  final bool reducedMotion;
  final OpticalHint? hint;
  final (int, int)? lastTappedCell;
  final double victoryProgress; // 0..1 celebratory board showcase animation

  static const double pad = 10.0;

  static Color rgbColorFor(LightColor c) {
    switch (c.mask) {
      case 1:
        return const Color(0xFFFF3860);
      case 2:
        return const Color(0xFF22E58B);
      case 3:
        return const Color(0xFFFFE047);
      case 4:
        return const Color(0xFF3B9BFF);
      case 5:
        return const Color(0xFFF04BFF);
      case 6:
        return const Color(0xFF22E8FF);
      case 7:
        return const Color(0xFFFFFFFF);
      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = engine.width;
    final h = engine.height;
    final cell = math.min(
      (size.width - pad * 2) / w,
      (size.height - pad * 2) / h,
    );
    final ox = (size.width - cell * w) / 2.0;
    final oy = (size.height - cell * h) / 2.0;
    final boardRect = Rect.fromLTWH(ox, oy, cell * w, cell * h);

    // 1. Lush Per-Chamber Themed Optical Workbench Surface
    final rrect = RRect.fromRectAndRadius(boardRect, const Radius.circular(20));
    canvas.drawRRect(rrect, Paint()..color = theme.boardSurface);

    // Center ambient theme aura + subtle prismatic sheen
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawCircle(
      boardRect.center,
      boardRect.shortestSide * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            theme.boardCenterGlow.withValues(
              alpha: 0.24 + 0.14 * victoryProgress,
            ),
            theme.secondaryAccent.withValues(alpha: 0.08),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: boardRect.center,
            radius: boardRect.shortestSide * 0.62,
          ),
        ),
    );

    // Subtle decorative corner prism rays for rich chamber character
    final cornerRayPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          theme.accent.withValues(alpha: 0.09),
          Colors.transparent,
          theme.secondaryAccent.withValues(alpha: 0.07),
        ],
      ).createShader(boardRect);
    canvas.drawRect(boardRect, cornerRayPaint);
    canvas.restore();

    // Glowing themed board border (pulses bright emerald/gold during victory!)
    final borderColor = victoryProgress > 0
        ? Color.lerp(
            theme.accent,
            const Color(0xFF22E58B),
            victoryProgress.clamp(0.0, 1.0),
          )!
        : (engine.trace.hasHazardShortCircuit
            ? const Color(0xFFFF3860)
            : theme.accent.withValues(alpha: 0.55));
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = victoryProgress > 0 ? 2.8 : 1.8
        ..color = borderColor,
    );

    // 2. Subtle precision workbench grid lines & micro-dots
    final gridPaint = Paint()
      ..color = theme.gridLine.withValues(alpha: 0.15)
      ..strokeWidth = 1.0;
    for (var x = 1; x < w; x++) {
      final lx = ox + x * cell;
      canvas.drawLine(Offset(lx, oy), Offset(lx, oy + h * cell), gridPaint);
    }
    for (var y = 1; y < h; y++) {
      final ly = oy + y * cell;
      canvas.drawLine(Offset(ox, ly), Offset(ox + w * cell, ly), gridPaint);
    }
    final dotPaint = Paint()..color = theme.gridLine.withValues(alpha: 0.28);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        canvas.drawCircle(
          Offset(ox + (x + 0.5) * cell, oy + (y + 0.5) * cell),
          1.4,
          dotPaint,
        );
      }
    }

    // 3. Draw all live laser beams FIRST (behind optical fixtures)
    canvas.save();
    canvas.clipRRect(rrect);
    final trace = engine.trace;
    for (final seg in trace.segments) {
      _drawLaserBeam(canvas, seg, ox, oy, cell);
    }
    canvas.restore();

    // 4. Draw optical tiles on top of beams
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final tile = engine.tileAt(x, y);
        if (tile.kind == OpticalTileKind.empty) continue;
        final center = Offset(ox + (x + 0.5) * cell, oy + (y + 0.5) * cell);
        final key = y * 100 + x;
        switch (tile.kind) {
          case OpticalTileKind.wall:
            _drawWall(canvas, center, cell);
          case OpticalTileKind.emitter:
            _drawEmitter(canvas, center, cell, tile);
          case OpticalTileKind.receiver:
            final power = trace.receiverPower[key] ?? LightColor.none;
            _drawReceiver(canvas, center, cell, tile.color, power);
          case OpticalTileKind.mirror:
            _drawMirror(canvas, center, cell, tile);
          case OpticalTileKind.splitter:
            _drawSplitter(canvas, center, cell, tile);
          case OpticalTileKind.filter:
            _drawFilter(canvas, center, cell, tile.color);
          case OpticalTileKind.portal:
            _drawPortal(canvas, center, cell, tile.portalGroup);
          case OpticalTileKind.hazard:
            final tripped = trace.triggeredHazards.contains(key);
            _drawHazard(canvas, center, cell, tripped);
          case OpticalTileKind.empty:
            break;
        }
      }
    }

    // 5. Highlight hinted cell with pulsing gold halo
    if (hint != null) {
      final hc = Offset(
        ox + (hint!.x + 0.5) * cell,
        oy + (hint!.y + 0.5) * cell,
      );
      final pulse = reducedMotion
          ? 0.85
          : 0.55 + 0.45 * math.sin(phase * math.pi * 4);
      canvas.drawCircle(
        hc,
        cell * 0.46,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..color = const Color(0xFFFFE047).withValues(alpha: pulse),
      );
    }

    // 6. Subtle tap feedback ring
    if (lastTappedCell != null && victoryProgress == 0) {
      final (tx, ty) = lastTappedCell!;
      final tc = Offset(ox + (tx + 0.5) * cell, oy + (ty + 0.5) * cell);
      canvas.drawCircle(
        tc,
        cell * 0.44,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = theme.accent.withValues(alpha: 0.40),
      );
    }

    // 7. VICTORY SHOWCASE ANIMATION — Radiant Shockwaves & Prism Sparkles!
    if (victoryProgress > 0.0) {
      canvas.save();
      canvas.clipRRect(rrect);
      _drawVictoryShowcase(canvas, boardRect, ox, oy, cell, w, h);
      canvas.restore();
    }
  }

  void _drawLaserBeam(
    Canvas canvas,
    BeamSegment seg,
    double ox,
    double oy,
    double cell,
  ) {
    final p1 = Offset(ox + (seg.fromX + 0.5) * cell, oy + (seg.fromY + 0.5) * cell);
    final p2 = Offset(ox + (seg.toX + 0.5) * cell, oy + (seg.toY + 0.5) * cell);
    final c = rgbColorFor(seg.color);
    final surge = 1.0 + 0.55 * math.sin(victoryProgress * math.pi);
    final scale = beamStyle.outerWidthScale * surge;

    // Layer 1: Wide outer bloom
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = c.withValues(alpha: (0.28 + 0.16 * victoryProgress).clamp(0.0, 0.65))
        ..strokeWidth = cell * 0.28 * scale
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    // Layer 2: Mid saturated beam
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = c.withValues(alpha: 0.88)
        ..strokeWidth = cell * 0.12 * scale
        ..strokeCap = StrokeCap.round,
    );
    // Layer 3: White-hot plasma core (tinted by LaserBeamStyle)
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = beamStyle.coreTint.withValues(alpha: 0.94)
        ..strokeWidth = cell * 0.048 * scale
        ..strokeCap = StrokeCap.round,
    );

    // Layer 4: Traveling photon beads along the beam
    final dist = (p2 - p1).distance;
    if (dist > 8) {
      final count = math.max(1, (dist / (cell * 1.35)).floor());
      final speedBoost = victoryProgress > 0 ? 2.5 : 1.0;
      for (var i = 0; i < count; i++) {
        final t = ((phase * 3.0 * speedBoost) + (i / count)) % 1.0;
        final pos = Offset.lerp(p1, p2, t)!;
        if (beamStyle.photonShape == 'diamond') {
          final r = cell * 0.075;
          final path = Path()
            ..moveTo(pos.dx, pos.dy - r)
            ..lineTo(pos.dx + r, pos.dy)
            ..lineTo(pos.dx, pos.dy + r)
            ..lineTo(pos.dx - r, pos.dy)
            ..close();
          canvas.drawPath(path, Paint()..color = beamStyle.coreTint);
        } else {
          canvas.drawCircle(
            pos,
            cell * (beamStyle.photonShape == 'plasma' ? 0.078 : 0.06),
            Paint()..color = beamStyle.coreTint.withValues(alpha: 0.92),
          );
        }
      }
    }
  }

  void _drawWall(Canvas canvas, Offset c, double cell) {
    final s = cell * 0.78;
    final rect = Rect.fromCenter(center: c, width: s, height: s);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.16));
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF334155), Color(0xFF0F172A)],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = theme.gridLine.withValues(alpha: 0.45),
    );
    final inner = s * 0.24;
    final xPaint = Paint()
      ..color = const Color(0xFF64748B).withValues(alpha: 0.45)
      ..strokeWidth = 1.6;
    canvas.drawLine(c + Offset(-inner, -inner), c + Offset(inner, inner), xPaint);
    canvas.drawLine(c + Offset(inner, -inner), c + Offset(-inner, inner), xPaint);
  }

  void _drawEmitter(Canvas canvas, Offset c, double cell, OpticalTile tile) {
    final col = rgbColorFor(tile.color);
    final r = cell * 0.36;
    canvas.drawCircle(
      c,
      r * 1.15,
      Paint()
        ..color = col.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF1E293B));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = col,
    );
    final nozzle = Offset(tile.direction.dx * r * 0.85, tile.direction.dy * r * 0.85);
    canvas.drawLine(
      c,
      c + nozzle,
      Paint()
        ..color = col
        ..strokeWidth = cell * 0.16
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, r * 0.45, Paint()..color = col);
    canvas.drawCircle(c, r * 0.22, Paint()..color = Colors.white);
  }

  void _drawReceiver(
    Canvas canvas,
    Offset c,
    double cell,
    LightColor requiredColor,
    LightColor incoming,
  ) {
    final req = rgbColorFor(requiredColor);
    final isLit = incoming == requiredColor;
    final r = cell * 0.37;

    if (isLit) {
      final glowScale = 1.45 + 0.35 * math.sin(victoryProgress * math.pi);
      canvas.drawCircle(
        c,
        r * glowScale,
        Paint()
          ..color = req.withValues(alpha: 0.45)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }

    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final a = (math.pi / 3) * i - math.pi / 6;
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        hex.moveTo(pt.dx, pt.dy);
      } else {
        hex.lineTo(pt.dx, pt.dy);
      }
    }
    hex.close();

    canvas.drawPath(
      hex,
      Paint()
        ..color = isLit
            ? req.withValues(alpha: 0.90)
            : const Color(0xFF0F172A).withValues(alpha: 0.90),
    );
    canvas.drawPath(
      hex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isLit ? 2.8 : 2.2
        ..color = req,
    );

    if (isLit) {
      canvas.drawCircle(c, r * 0.34, Paint()..color = Colors.white);
    } else if (!incoming.isNone) {
      canvas.drawCircle(
        c,
        r * 0.26,
        Paint()..color = rgbColorFor(incoming).withValues(alpha: 0.85),
      );
    }
  }

  void _drawMirror(Canvas canvas, Offset c, double cell, OpticalTile tile) {
    final r = cell * 0.34;
    canvas.drawCircle(
      c,
      r * 1.05,
      Paint()..color = const Color(0xFF1E293B).withValues(alpha: 0.65),
    );
    canvas.drawCircle(
      c,
      r * 1.05,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tile.playerPlaced ? 2.0 : 1.2
        ..color = tile.playerPlaced
            ? const Color(0xFF22E58B).withValues(alpha: 0.85)
            : Colors.white.withValues(alpha: 0.22),
    );
    final Offset a;
    final Offset b;
    if (tile.orientation == 0) {
      a = c + Offset(-r * 0.82, r * 0.82);
      b = c + Offset(r * 0.82, -r * 0.82);
    } else {
      a = c + Offset(-r * 0.82, -r * 0.82);
      b = c + Offset(r * 0.82, r * 0.82);
    }
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = const Color(0xFF64748B)
        ..strokeWidth = cell * 0.13
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = const Color(0xFFE0F2FE)
        ..strokeWidth = cell * 0.065
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawSplitter(Canvas canvas, Offset c, double cell, OpticalTile tile) {
    final r = cell * 0.35;
    canvas.drawCircle(
      c,
      r * 1.05,
      Paint()..color = const Color(0xFF0E2A47).withValues(alpha: 0.72),
    );
    canvas.drawCircle(
      c,
      r * 1.05,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tile.playerPlaced ? 2.2 : 1.5
        ..color = tile.playerPlaced
            ? const Color(0xFF22E58B).withValues(alpha: 0.90)
            : const Color(0xFF38BDF8).withValues(alpha: 0.65),
    );
    final Offset a;
    final Offset b;
    if (tile.orientation == 0) {
      a = c + Offset(-r * 0.82, r * 0.82);
      b = c + Offset(r * 0.82, -r * 0.82);
    } else {
      a = c + Offset(-r * 0.82, -r * 0.82);
      b = c + Offset(r * 0.82, r * 0.82);
    }
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..strokeWidth = cell * 0.12
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = const Color(0xFFFFE047)
        ..strokeWidth = cell * 0.055
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, cell * 0.065, Paint()..color = Colors.white);
  }

  void _drawFilter(Canvas canvas, Offset c, double cell, LightColor color) {
    final col = rgbColorFor(color);
    final r = cell * 0.34;
    final diamond = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r, c.dy)
      ..close();
    canvas.drawPath(diamond, Paint()..color = col.withValues(alpha: 0.32));
    canvas.drawPath(
      diamond,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = col,
    );
    canvas.drawCircle(c, r * 0.22, Paint()..color = col);
  }

  void _drawPortal(Canvas canvas, Offset c, double cell, int group) {
    final primary = group == 0
        ? const Color(0xFF22E8FF)
        : const Color(0xFFF04BFF);
    final secondary = group == 0
        ? const Color(0xFFFF9F1C)
        : const Color(0xFFFFE047);
    final r = cell * 0.36;
    final rot = reducedMotion ? 0.4 : phase * math.pi * 2;

    canvas.drawCircle(
      c,
      r * 1.25,
      Paint()
        ..color = primary.withValues(alpha: 0.30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(c, r * 0.85, Paint()..color = const Color(0xFF040817));

    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawArc(
      rect,
      rot,
      math.pi * 1.25,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round
        ..color = primary,
    );
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 0.65),
      -rot * 1.5,
      math.pi * 1.15,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = secondary,
    );
    canvas.drawCircle(c, r * 0.22, Paint()..color = Colors.white);
  }

  void _drawHazard(Canvas canvas, Offset c, double cell, bool tripped) {
    final r = cell * 0.36;
    final pulse = reducedMotion
        ? 0.9
        : 0.65 + 0.35 * math.sin(phase * math.pi * 6);

    if (tripped) {
      canvas.drawCircle(
        c,
        r * (1.35 + 0.25 * pulse),
        Paint()
          ..color = const Color(0xFFFF1E42).withValues(alpha: 0.55)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }

    // 8-point spiky dark overload crystal
    final star = Path();
    for (var i = 0; i < 16; i++) {
      final rad = i.isEven ? r : r * 0.52;
      final a = (math.pi / 8) * i;
      final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        star.moveTo(pt.dx, pt.dy);
      } else {
        star.lineTo(pt.dx, pt.dy);
      }
    }
    star.close();
    canvas.drawPath(
      star,
      Paint()
        ..color = tripped
            ? const Color(0xFFFF1E42)
            : const Color(0xFF3B0A18),
    );
    canvas.drawPath(
      star,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tripped ? 2.6 : 1.8
        ..color = const Color(0xFFFF4D6D).withValues(alpha: pulse),
    );
    canvas.drawCircle(
      c,
      r * 0.22,
      Paint()..color = tripped ? Colors.white : const Color(0xFFFF4D6D),
    );
  }

  void _drawVictoryShowcase(
    Canvas canvas,
    Rect boardRect,
    double ox,
    double oy,
    double cell,
    int w,
    int h,
  ) {
    final t = victoryProgress.clamp(0.0, 1.0);
    final fade = (1.0 - t).clamp(0.0, 1.0);

    // 1. Expanding iridescent shockwave rings from every energized receiver!
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final tile = engine.tileAt(x, y);
        if (tile.kind == OpticalTileKind.receiver) {
          final rc = Offset(ox + (x + 0.5) * cell, oy + (y + 0.5) * cell);
          final col = rgbColorFor(tile.color);
          canvas.drawCircle(
            rc,
            cell * (0.4 + 2.1 * Curves.easeOutCubic.transform(t)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2 * (0.3 + 0.7 * fade)
              ..color = col.withValues(alpha: 0.75 * fade),
          );
          canvas.drawCircle(
            rc,
            cell * (0.2 + 1.3 * Curves.easeOutCubic.transform(t)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0 * fade
              ..color = Colors.white.withValues(alpha: 0.85 * fade),
          );
        }
      }
    }

    // 2. Celebratory prism sparkles bursting across the board!
    const sparkColors = <Color>[
      Color(0xFF22E8FF),
      Color(0xFFFFE047),
      Color(0xFF22E58B),
      Color(0xFFF04BFF),
      Color(0xFFFFFFFF),
    ];
    for (var i = 0; i < 18; i++) {
      final angle = (i / 18.0) * math.pi * 2 + 0.3;
      final dist = boardRect.shortestSide * (0.12 + 0.38 * Curves.easeOut.transform(t)) * (0.65 + (i % 3) * 0.2);
      final pt = boardRect.center +
          Offset(math.cos(angle) * dist, math.sin(angle) * dist - t * 24);
      final sr = (3.5 + (i % 3) * 1.8) * (0.4 + 0.6 * fade);
      final col = sparkColors[i % sparkColors.length].withValues(alpha: 0.9 * fade);
      final star = Path()
        ..moveTo(pt.dx, pt.dy - sr)
        ..lineTo(pt.dx + sr * 0.3, pt.dy - sr * 0.3)
        ..lineTo(pt.dx + sr, pt.dy)
        ..lineTo(pt.dx + sr * 0.3, pt.dy + sr * 0.3)
        ..lineTo(pt.dx, pt.dy + sr)
        ..lineTo(pt.dx - sr * 0.3, pt.dy + sr * 0.3)
        ..lineTo(pt.dx - sr, pt.dy)
        ..lineTo(pt.dx - sr * 0.3, pt.dy - sr * 0.3)
        ..close();
      canvas.drawPath(star, Paint()..color = col);
    }
  }

  @override
  bool shouldRepaint(covariant OpticsBoardPainter oldDelegate) => true;
}
