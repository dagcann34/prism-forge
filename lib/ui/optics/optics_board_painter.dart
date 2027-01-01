/// AAA 60fps 3D-Beveled Real-Time RGB Optical Laser & Explosive Shatter Painter
/// for PRISM FORGE 3.0.
///
/// Renders:
/// - Recessed metallic optical workbench sockets + 12 lush chamber themes
/// - 4 unlockable Laser Beam Styles with volumetric multi-layer glow & photon streams
/// - 3D-beveled Emitters, Translucent Hexagonal Receivers with live RGB channel arcs,
///   Metallic Mirrors, Half-Silvered Splitters, 4-Way One-Sided Corner Prisms (`prism4`),
///   Quantum Wormhole Portals, Dark Overload Hazard Crystals,
///   Frosted Crystal Ice Blocks (`iceBlock`), and Volatile 3x3 Nova Bombs (`bombCrystal`)!
/// - Live Physics Shatter Particles, Expanding Plasma Shockwaves & Victory Showcase Animation!
library;

import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../optics/optics_engine.dart';
import '../../optics/optics_themes.dart';

/// Physics-driven flying crystal shard / spark particle in normalized board coords (0..w, 0..h).
class OpticalShatterParticle {
  OpticalShatterParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    required this.maxLife,
    required this.rotation,
    required this.vRot,
    this.isShard = true,
  }) : life = maxLife;

  double x;
  double y;
  double vx;
  double vy;
  final double size;
  final Color color;
  double life;
  final double maxLife;
  double rotation;
  final double vRot;
  final bool isShard;

  double get alpha => (life / maxLife).clamp(0.0, 1.0);
}

/// Expanding plasma blast shockwave + floating shatter/combo label.
class OpticalShockwave {
  OpticalShockwave({
    required this.gridX,
    required this.gridY,
    required this.color,
    required this.maxRadiusCells,
    required this.duration,
    this.label = '',
  });

  final double gridX;
  final double gridY;
  final Color color;
  final double maxRadiusCells;
  final double duration;
  final String label;
  double age = 0.0;

  double get progress => (age / duration).clamp(0.0, 1.0);
  bool get isDone => age >= duration;
}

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
    this.particles = const <OpticalShatterParticle>[],
    this.shockwaves = const <OpticalShockwave>[],
  });

  final OpticsEngine engine;
  final OpticalChamberTheme theme;
  final LaserBeamStyle beamStyle;
  final double phase;
  final bool reducedMotion;
  final OpticalHint? hint;
  final (int, int)? lastTappedCell;
  final double victoryProgress;
  final List<OpticalShatterParticle> particles;
  final List<OpticalShockwave> shockwaves;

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

    // 1. Lush Glassmorphic Optical Workbench Surface
    final rrect = RRect.fromRectAndRadius(boardRect, const Radius.circular(22));
    canvas.drawRRect(
      rrect,
      Paint()..color = theme.boardSurface.withValues(alpha: 0.92),
    );

    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawCircle(
      boardRect.center,
      boardRect.shortestSide * 0.68,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            theme.boardCenterGlow.withValues(
              alpha: 0.28 + 0.18 * victoryProgress,
            ),
            theme.secondaryAccent.withValues(alpha: 0.10),
            Colors.transparent,
          ],
        ).createShader(
          Rect.fromCircle(
            center: boardRect.center,
            radius: boardRect.shortestSide * 0.68,
          ),
        ),
    );

    // 2. Recessed 3D Metallic Optical Sockets per cell!
    final socketFill = Paint()..color = Colors.black.withValues(alpha: 0.22);
    final socketBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..color = theme.gridLine.withValues(alpha: 0.18);
    final dotPaint = Paint()..color = theme.gridLine.withValues(alpha: 0.28);
    final inset = cell * 0.08;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final cellRect = Rect.fromLTWH(
          ox + x * cell + inset,
          oy + y * cell + inset,
          cell - inset * 2,
          cell - inset * 2,
        );
        final cr = RRect.fromRectAndRadius(
          cellRect,
          Radius.circular(cell * 0.18),
        );
        canvas.drawRRect(cr, socketFill);
        canvas.drawRRect(cr, socketBorder);
        canvas.drawCircle(cellRect.center, 1.3, dotPaint);
      }
    }

    // 3. Volumetric Multi-Layer Laser Beams
    final trace = engine.trace;
    for (final seg in trace.segments) {
      _drawLaserBeam(canvas, seg, ox, oy, cell);
    }

    // 4. 3D-Beveled Optical Hardware Tiles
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
          case OpticalTileKind.prism4:
            _drawPrism4(canvas, center, cell, tile);
          case OpticalTileKind.splitter:
            _drawSplitter(canvas, center, cell, tile);
          case OpticalTileKind.filter:
            _drawFilter(canvas, center, cell, tile.color);
          case OpticalTileKind.portal:
            _drawPortal(canvas, center, cell, tile.portalGroup);
          case OpticalTileKind.hazard:
            final tripped = trace.triggeredHazards.contains(key);
            _drawHazard(canvas, center, cell, tripped);
          case OpticalTileKind.iceBlock:
            _drawIceBlock(canvas, center, cell);
          case OpticalTileKind.bombCrystal:
            _drawBombCrystal(canvas, center, cell);
          case OpticalTileKind.empty:
            break;
        }
      }
    }

    // 5. Pulsing Gold Hint Halo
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

    // 6. Tap Feedback Halo
    if (lastTappedCell != null && victoryProgress == 0) {
      final (tx, ty) = lastTappedCell!;
      final tc = Offset(ox + (tx + 0.5) * cell, oy + (ty + 0.5) * cell);
      canvas.drawCircle(
        tc,
        cell * 0.44,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = theme.accent.withValues(alpha: 0.45),
      );
    }

    // 7. Live Expanding Plasma Shockwaves & Floating Shatter Combo Labels!
    for (final sw in shockwaves) {
      final t = sw.progress;
      final fade = (1.0 - t).clamp(0.0, 1.0);
      final center = Offset(ox + sw.gridX * cell, oy + sw.gridY * cell);
      final radius = cell * (0.25 + sw.maxRadiusCells * Curves.easeOutCubic.transform(t));
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (4.5 * fade).clamp(0.8, 5.0)
          ..color = sw.color.withValues(alpha: 0.85 * fade),
      );
      canvas.drawCircle(
        center,
        radius * 0.72,
        Paint()
          ..color = sw.color.withValues(alpha: 0.22 * fade)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
      if (sw.label.isNotEmpty) {
        final tp = TextPainter(
          text: TextSpan(
            text: sw.label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: fade),
              fontSize: (cell * 0.30).clamp(11.0, 18.0),
              fontWeight: FontWeight.w900,
              shadows: <Shadow>[
                Shadow(
                  color: sw.color.withValues(alpha: 0.9 * fade),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset(
            center.dx - tp.width / 2,
            center.dy - cell * (0.45 + 0.65 * t) - tp.height / 2,
          ),
        );
      }
    }

    // 8. Live Physics Flying Crystal Shards & Sparks!
    for (final p in particles) {
      final pos = Offset(ox + p.x * cell, oy + p.y * cell);
      final a = p.alpha;
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.rotation);
      if (p.isShard) {
        final s = p.size * (0.4 + 0.6 * a);
        final shard = Path()
          ..moveTo(0, -s)
          ..lineTo(s * 0.65, 0)
          ..lineTo(0, s * 0.85)
          ..lineTo(-s * 0.55, 0)
          ..close();
        canvas.drawPath(shard, Paint()..color = p.color.withValues(alpha: 0.92 * a));
        canvas.drawPath(
          shard,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0
            ..color = Colors.white.withValues(alpha: 0.8 * a),
        );
      } else {
        canvas.drawCircle(
          Offset.zero,
          p.size * a,
          Paint()..color = p.color.withValues(alpha: 0.95 * a),
        );
      }
      canvas.restore();
    }

    // 9. Radiant Victory Showcase Animation!
    if (victoryProgress > 0.0) {
      _drawVictoryShowcase(canvas, boardRect, ox, oy, cell, w, h);
    }

    canvas.restore();

    // Glowing Outer Workbench Frame
    final borderColor = victoryProgress > 0
        ? Color.lerp(
            theme.accent,
            const Color(0xFF22E58B),
            victoryProgress.clamp(0.0, 1.0),
          )!
        : (engine.trace.hasHazardShortCircuit
            ? const Color(0xFFFF3860)
            : theme.accent.withValues(alpha: 0.65));
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = victoryProgress > 0 ? 3.0 : 2.0
        ..color = borderColor,
    );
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
    final surge = 1.0 + 0.60 * math.sin(victoryProgress * math.pi);
    final scale = beamStyle.outerWidthScale * surge;

    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = c.withValues(alpha: (0.32 + 0.18 * victoryProgress).clamp(0.0, 0.7))
        ..strokeWidth = cell * 0.32 * scale
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = c.withValues(alpha: 0.90)
        ..strokeWidth = cell * 0.125 * scale
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = beamStyle.coreTint.withValues(alpha: 0.96)
        ..strokeWidth = cell * 0.05 * scale
        ..strokeCap = StrokeCap.round,
    );

    final dist = (p2 - p1).distance;
    if (dist > 8) {
      final count = math.max(1, (dist / (cell * 1.25)).floor());
      final speedBoost = victoryProgress > 0 ? 2.6 : 1.0;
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
            cell * (beamStyle.photonShape == 'plasma' ? 0.08 : 0.062),
            Paint()..color = beamStyle.coreTint.withValues(alpha: 0.95),
          );
        }
      }
    }
  }

  void _drawWall(Canvas canvas, Offset c, double cell) {
    final s = cell * 0.80;
    final rect = Rect.fromCenter(center: c, width: s, height: s);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.18));
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF475569), Color(0xFF1E293B), Color(0xFF090E1A)],
        ).createShader(rect),
    );
    // 3D top-left metallic specular highlight
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = theme.gridLine.withValues(alpha: 0.48),
    );
    final inner = s * 0.22;
    final xPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c + Offset(-inner, -inner), c + Offset(inner, inner), xPaint);
    canvas.drawLine(c + Offset(inner, -inner), c + Offset(-inner, inner), xPaint);
  }

  /// v3.0 Frosted Crystal Ice Block — melts & shatters in crystal shards when hit by a laser!
  void _drawIceBlock(Canvas canvas, Offset c, double cell) {
    final s = cell * 0.82;
    final rect = Rect.fromCenter(center: c, width: s, height: s);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(cell * 0.20));
    final shimmer = reducedMotion
        ? 0.8
        : 0.68 + 0.25 * math.sin(phase * math.pi * 4);

    canvas.drawRRect(
      rr,
      Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            const Color(0xFFE0F9FF).withValues(alpha: 0.85),
            const Color(0xFF38BDF8).withValues(alpha: 0.62),
            const Color(0xFF0369A1).withValues(alpha: 0.78),
          ],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = Colors.white.withValues(alpha: shimmer),
    );
    // Internal ice fracture lines + specular crystal facet
    final crack = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c + Offset(-s * 0.28, -s * 0.24), c + Offset(s * 0.08, s * 0.04), crack);
    canvas.drawLine(c + Offset(s * 0.08, s * 0.04), c + Offset(s * 0.26, -s * 0.16), crack);
    canvas.drawLine(c + Offset(-s * 0.14, s * 0.26), c + Offset(s * 0.12, s * 0.05), crack);
  }

  /// v3.0 Volatile 3x3 Prism Nova Bomb — detonates in a huge shockwave shattering adjacent ice!
  void _drawBombCrystal(Canvas canvas, Offset c, double cell) {
    final r = cell * 0.36;
    final pulse = reducedMotion
        ? 0.9
        : 0.70 + 0.30 * math.sin(phase * math.pi * 8);
    final rot = reducedMotion ? 0.5 : phase * math.pi * 3;

    canvas.drawCircle(
      c,
      r * (1.35 + 0.2 * pulse),
      Paint()
        ..color = const Color(0xFFFF8A00).withValues(alpha: 0.42 * pulse)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    // Outer rotating plasma ring
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r * 1.05),
      rot,
      math.pi * 1.4,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFE047),
    );
    // Faceted magenta-gold volatile core
    final core = Path();
    for (var i = 0; i < 8; i++) {
      final rad = i.isEven ? r * 0.85 : r * 0.52;
      final a = (math.pi / 4) * i + rot * 0.4;
      final pt = Offset(c.dx + math.cos(a) * rad, c.dy + math.sin(a) * rad);
      if (i == 0) {
        core.moveTo(pt.dx, pt.dy);
      } else {
        core.lineTo(pt.dx, pt.dy);
      }
    }
    core.close();
    canvas.drawPath(
      core,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0xFFFFFFFF), Color(0xFFFFD84D), Color(0xFFF04BFF)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawPath(
      core,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Colors.white,
    );
  }

  /// v3.0 4-Orientation One-Sided Corner Prism — armored obsidian back + gleaming chrome reflecting face!
  void _drawPrism4(Canvas canvas, Offset c, double cell, OpticalTile tile) {
    final r = cell * 0.37;
    final ori = tile.orientation % 4;
    // Triangle corners: blocked corner vs open reflecting diagonal
    final Offset blockedCorner;
    final Offset faceA;
    final Offset faceB;
    switch (ori) {
      case 0: // open NE (reflects S->E, W->N), armored SW corner
        blockedCorner = c + Offset(-r * 0.85, r * 0.85);
        faceA = c + Offset(-r * 0.85, -r * 0.85);
        faceB = c + Offset(r * 0.85, r * 0.85);
      case 1: // open SE (reflects N->E, W->S), armored NW corner
        blockedCorner = c + Offset(-r * 0.85, -r * 0.85);
        faceA = c + Offset(r * 0.85, -r * 0.85);
        faceB = c + Offset(-r * 0.85, r * 0.85);
      case 2: // open SW (reflects N->W, E->S), armored NE corner
        blockedCorner = c + Offset(r * 0.85, -r * 0.85);
        faceA = c + Offset(-r * 0.85, -r * 0.85);
        faceB = c + Offset(r * 0.85, r * 0.85);
      default: // 3: open NW (reflects S->W, E->N), armored SE corner
        blockedCorner = c + Offset(r * 0.85, r * 0.85);
        faceA = c + Offset(r * 0.85, -r * 0.85);
        faceB = c + Offset(-r * 0.85, r * 0.85);
    }

    final tri = Path()
      ..moveTo(blockedCorner.dx, blockedCorner.dy)
      ..lineTo(faceA.dx, faceA.dy)
      ..lineTo(faceB.dx, faceB.dy)
      ..close();
    canvas.drawPath(
      tri,
      Paint()
        ..shader = const LinearGradient(
          colors: <Color>[Color(0xFF334155), Color(0xFF0F172A)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawPath(
      tri,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFF64748B),
    );
    // Gleaming bright cyan-chrome reflective hypotenuse face!
    canvas.drawLine(
      faceA,
      faceB,
      Paint()
        ..color = const Color(0xFF22E8FF)
        ..strokeWidth = cell * 0.13
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      faceA,
      faceB,
      Paint()
        ..color = Colors.white
        ..strokeWidth = cell * 0.055
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawEmitter(Canvas canvas, Offset c, double cell, OpticalTile tile) {
    final col = rgbColorFor(tile.color);
    final r = cell * 0.37;
    canvas.drawCircle(
      c,
      r * 1.22,
      Paint()
        ..color = col.withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: <Color>[Color(0xFF334155), Color(0xFF0F172A)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..color = col,
    );
    final nozzle = Offset(tile.direction.dx * r * 0.88, tile.direction.dy * r * 0.88);
    canvas.drawLine(
      c,
      c + nozzle,
      Paint()
        ..color = col
        ..strokeWidth = cell * 0.17
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, r * 0.46, Paint()..color = col);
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
    final r = cell * 0.38;

    if (isLit) {
      final glowScale = 1.50 + 0.38 * math.sin(victoryProgress * math.pi);
      canvas.drawCircle(
        c,
        r * glowScale,
        Paint()
          ..color = req.withValues(alpha: 0.48)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 11),
      );
    }

    // Live RGB Channel Arcs for composite colors (Yellow, Magenta, Cyan, White)
    final channels = <LightColor>[
      if (requiredColor.hasRed) LightColor.red,
      if (requiredColor.hasGreen) LightColor.green,
      if (requiredColor.hasBlue) LightColor.blue,
    ];
    if (channels.length > 1 && !isLit) {
      final sweep = (math.pi * 2) / channels.length;
      for (var i = 0; i < channels.length; i++) {
        final ch = channels[i];
        final hasCh = (incoming.mask & ch.mask) != 0;
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r * 1.14),
          -math.pi / 2 + i * sweep + 0.12,
          sweep - 0.24,
          false,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = hasCh ? 3.2 : 1.8
            ..strokeCap = StrokeCap.round
            ..color = rgbColorFor(ch).withValues(alpha: hasCh ? 1.0 : 0.32),
        );
      }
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
            ? req.withValues(alpha: 0.92)
            : const Color(0xFF0B1226).withValues(alpha: 0.92),
    );
    canvas.drawPath(
      hex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isLit ? 2.8 : 2.3
        ..color = req,
    );

    if (isLit) {
      canvas.drawCircle(c, r * 0.36, Paint()..color = Colors.white);
    } else if (!incoming.isNone) {
      canvas.drawCircle(
        c,
        r * 0.26,
        Paint()..color = rgbColorFor(incoming).withValues(alpha: 0.85),
      );
    }
  }

  void _drawMirror(Canvas canvas, Offset c, double cell, OpticalTile tile) {
    final r = cell * 0.35;
    canvas.drawCircle(
      c,
      r * 1.06,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.3, -0.3),
          colors: <Color>[Color(0xFF334155), Color(0xFF0F172A)],
        ).createShader(Rect.fromCircle(center: c, radius: r * 1.06)),
    );
    canvas.drawCircle(
      c,
      r * 1.06,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tile.playerPlaced ? 2.2 : 1.3
        ..color = tile.playerPlaced
            ? const Color(0xFF22E58B).withValues(alpha: 0.90)
            : Colors.white.withValues(alpha: 0.28),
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
        ..strokeWidth = cell * 0.14
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = const Color(0xFFE0F9FF)
        ..strokeWidth = cell * 0.068
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawSplitter(Canvas canvas, Offset c, double cell, OpticalTile tile) {
    final r = cell * 0.35;
    canvas.drawCircle(
      c,
      r * 1.06,
      Paint()..color = const Color(0xFF0E2A47).withValues(alpha: 0.80),
    );
    canvas.drawCircle(
      c,
      r * 1.06,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = tile.playerPlaced ? 2.2 : 1.6
        ..color = tile.playerPlaced
            ? const Color(0xFF22E58B).withValues(alpha: 0.92)
            : const Color(0xFF38BDF8).withValues(alpha: 0.72),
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
        ..strokeWidth = cell * 0.13
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = const Color(0xFFFFE047)
        ..strokeWidth = cell * 0.058
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(c, cell * 0.07, Paint()..color = Colors.white);
  }

  void _drawFilter(Canvas canvas, Offset c, double cell, LightColor color) {
    final col = rgbColorFor(color);
    final r = cell * 0.35;
    final diamond = Path()
      ..moveTo(c.dx, c.dy - r)
      ..lineTo(c.dx + r, c.dy)
      ..lineTo(c.dx, c.dy + r)
      ..lineTo(c.dx - r, c.dy)
      ..close();
    canvas.drawPath(diamond, Paint()..color = col.withValues(alpha: 0.34));
    canvas.drawPath(
      diamond,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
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
        ..color = primary.withValues(alpha: 0.32)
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
        r * (1.40 + 0.25 * pulse),
        Paint()
          ..color = const Color(0xFFFF1E42).withValues(alpha: 0.58)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }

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
        ..strokeWidth = tripped ? 2.6 : 1.9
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

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final tile = engine.tileAt(x, y);
        if (tile.kind == OpticalTileKind.receiver) {
          final rc = Offset(ox + (x + 0.5) * cell, oy + (y + 0.5) * cell);
          final col = rgbColorFor(tile.color);
          canvas.drawCircle(
            rc,
            cell * (0.4 + 2.2 * Curves.easeOutCubic.transform(t)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.4 * (0.3 + 0.7 * fade)
              ..color = col.withValues(alpha: 0.78 * fade),
          );
          canvas.drawCircle(
            rc,
            cell * (0.2 + 1.35 * Curves.easeOutCubic.transform(t)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0 * fade
              ..color = Colors.white.withValues(alpha: 0.85 * fade),
          );
        }
      }
    }

    const sparkColors = <Color>[
      Color(0xFF22E8FF),
      Color(0xFFFFE047),
      Color(0xFF22E58B),
      Color(0xFFF04BFF),
      Color(0xFFFFFFFF),
    ];
    for (var i = 0; i < 20; i++) {
      final angle = (i / 20.0) * math.pi * 2 + 0.3;
      final dist = boardRect.shortestSide *
          (0.12 + 0.40 * Curves.easeOut.transform(t)) *
          (0.65 + (i % 3) * 0.2);
      final pt = boardRect.center +
          Offset(math.cos(angle) * dist, math.sin(angle) * dist - t * 26);
      final sr = (3.8 + (i % 3) * 1.8) * (0.4 + 0.6 * fade);
      final col = sparkColors[i % sparkColors.length].withValues(alpha: 0.92 * fade);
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
