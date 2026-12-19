/// 60fps real-time RGB optical laser workbench CustomPainter for PRISM FORGE 2.0.
/// Renders multi-layer glowing laser beams with traveling photon pulses,
/// beveled emitters, rotatable mirrors, half-silvered prism splitters,
/// chromatic filters, obsidian barriers, and reactive crystal receivers.
library;

import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../optics/optics_engine.dart';

Color colorForLight(LightColor c) {
  switch (c.mask) {
    case 1:
      return const Color(0xFFFF3B6B); // Vivid Laser Red
    case 2:
      return const Color(0xFF22E58B); // Vivid Laser Green
    case 3:
      return const Color(0xFFFFE047); // Additive Yellow (R+G)
    case 4:
      return const Color(0xFF3B9BFF); // Vivid Laser Blue
    case 5:
      return const Color(0xFFF04BFF); // Additive Magenta (R+B)
    case 6:
      return const Color(0xFF22E8FF); // Additive Cyan (G+B)
    case 7:
      return const Color(0xFFFFFFFF); // Pure White (R+G+B)
    default:
      return const Color(0xFF64748B);
  }
}

class OpticsBoardPainter extends CustomPainter {
  const OpticsBoardPainter({
    required this.engine,
    required this.phase,
    required this.reducedMotion,
    this.hint,
    this.lastTappedCell,
  });

  final OpticsEngine engine;
  final double phase;
  final bool reducedMotion;
  final OpticalHint? hint;
  final (int, int)? lastTappedCell;

  static const double pad = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = engine.width;
    final h = engine.height;
    final cellW = (size.width - pad * 2) / w;
    final cellH = (size.height - pad * 2) / h;
    final cell = math.min(cellW, cellH);
    final boardW = cell * w;
    final boardH = cell * h;
    final ox = (size.width - boardW) / 2.0;
    final oy = (size.height - boardH) / 2.0;

    final benchRect = Rect.fromLTWH(
      ox - 8,
      oy - 8,
      boardW + 16,
      boardH + 16,
    );
    final benchRRect = RRect.fromRectAndRadius(
      benchRect,
      const Radius.circular(20),
    );

    // 1. Dark Obsidian Precision Optical Workbench surface & glowing rim.
    canvas.drawRRect(
      benchRRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF0A1228),
            Color(0xFF0D1B38),
            Color(0xFF091124),
          ],
        ).createShader(benchRect),
    );
    canvas.drawRRect(
      benchRRect,
      Paint()
        ..color = engine.isSolved
            ? const Color(0xFF34E870).withValues(alpha: 0.85)
            : const Color(0xFF38BDF8).withValues(alpha: 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = engine.isSolved ? 3.0 : 1.8,
    );

    // 2. Subtle precision laser-etched optical grid & calibration dots.
    final gridPaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.11)
      ..strokeWidth = 1.0;
    for (var y = 0; y <= h; y++) {
      final py = oy + y * cell;
      canvas.drawLine(Offset(ox, py), Offset(ox + boardW, py), gridPaint);
    }
    for (var x = 0; x <= w; x++) {
      final px = ox + x * cell;
      canvas.drawLine(Offset(px, oy), Offset(px, oy + boardH), gridPaint);
    }
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final cx = ox + (x + 0.5) * cell;
        final cy = oy + (y + 0.5) * cell;
        canvas.drawCircle(
          Offset(cx, cy),
          1.4,
          Paint()..color = const Color(0xFF7DD3FC).withValues(alpha: 0.18),
        );
      }
    }

    // 3. Real-time Multi-Layer Glowing Laser Beams (clipped cleanly to optical bench).
    canvas.save();
    canvas.clipRRect(RRect.fromRectAndRadius(
      Rect.fromLTWH(ox, oy, boardW, boardH),
      const Radius.circular(12),
    ));

    final trace = engine.trace;
    final pulse = reducedMotion
        ? 0.85
        : 0.72 + 0.28 * math.sin(phase * math.pi * 6).abs();

    for (var i = 0; i < trace.segments.length; i++) {
      final seg = trace.segments[i];
      final p1 = Offset(
        ox + (seg.fromX + 0.5) * cell,
        oy + (seg.fromY + 0.5) * cell,
      );
      final p2 = Offset(
        ox + (seg.toX + 0.5) * cell,
        oy + (seg.toY + 0.5) * cell,
      );
      final col = colorForLight(seg.color);

      // Wide outer bloom
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = col.withValues(alpha: 0.22 * pulse)
          ..strokeWidth = math.max(12.0, cell * 0.30)
          ..strokeCap = StrokeCap.round,
      );
      // Mid luminous beam
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = col.withValues(alpha: 0.78)
          ..strokeWidth = math.max(5.5, cell * 0.12)
          ..strokeCap = StrokeCap.round,
      );
      // Hot white laser core
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.94)
          ..strokeWidth = math.max(2.0, cell * 0.045)
          ..strokeCap = StrokeCap.round,
      );

      // Traveling photon bead along beam direction
      final dist = (p2 - p1).distance;
      if (dist > cell * 0.4) {
        final t = reducedMotion ? 0.5 : (phase * 2.4 + i * 0.19) % 1.0;
        final photon = Offset.lerp(p1, p2, t)!;
        canvas.drawCircle(
          photon,
          math.max(3.4, cell * 0.08),
          Paint()..color = Colors.white.withValues(alpha: 0.95),
        );
      }
    }
    canvas.restore();

    // 4. Optical Components (Walls, Emitters, Receivers, Mirrors, Splitters, Filters).
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final tile = engine.tileAt(x, y);
        if (tile.kind == OpticalTileKind.empty) continue;
        final rect = Rect.fromLTWH(ox + x * cell, oy + y * cell, cell, cell);
        final center = rect.center;

        switch (tile.kind) {
          case OpticalTileKind.wall:
            _paintWall(canvas, rect);
          case OpticalTileKind.emitter:
            _paintEmitter(canvas, rect, tile);
          case OpticalTileKind.receiver:
            final incoming = trace.receiverPower[y * 100 + x] ?? LightColor.none;
            _paintReceiver(canvas, rect, tile.color, incoming, pulse);
          case OpticalTileKind.mirror:
            _paintMirror(canvas, rect, tile.orientation);
          case OpticalTileKind.splitter:
            _paintSplitter(canvas, rect, tile.orientation, pulse);
          case OpticalTileKind.filter:
            _paintFilter(canvas, rect, tile.color);
          case OpticalTileKind.empty:
            break;
        }

        // Highlight active Hint tile with pulsing golden ring!
        final hnt = hint;
        if (hnt != null && hnt.x == x && hnt.y == y) {
          canvas.drawCircle(
            center,
            cell * 0.46,
            Paint()
              ..color = const Color(0xFFFFE047).withValues(alpha: 0.92 * pulse)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2,
          );
        }
      }
    }
  }

  void _paintWall(Canvas canvas, Rect rect) {
    final inner = rect.deflate(rect.width * 0.12);
    final rr = RRect.fromRectAndRadius(inner, Radius.circular(rect.width * 0.18));
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF334155), Color(0xFF1E293B)],
        ).createShader(inner),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..color = const Color(0xFF64748B).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final xPaint = Paint()
      ..color = const Color(0xFF94A3B8).withValues(alpha: 0.32)
      ..strokeWidth = 1.4;
    canvas.drawLine(inner.topLeft.translate(6, 6), inner.bottomRight.translate(-6, -6), xPaint);
    canvas.drawLine(inner.topRight.translate(-6, 6), inner.bottomLeft.translate(6, -6), xPaint);
  }

  void _paintEmitter(Canvas canvas, Rect rect, OpticalTile tile) {
    final c = rect.center;
    final col = colorForLight(tile.color);
    final r = rect.width * 0.36;

    // Directional nozzle barrel
    final nozzle = Offset(
      c.dx + tile.direction.dx * r * 0.95,
      c.dy + tile.direction.dy * r * 0.95,
    );
    canvas.drawLine(
      c,
      nozzle,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..strokeWidth = rect.width * 0.22
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      nozzle,
      rect.width * 0.08,
      Paint()..color = col,
    );

    // Emitter metallic housing
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[Color(0xFF475569), Color(0xFF1E293B)],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = col.withValues(alpha: 0.90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    // Glowing core aperture
    canvas.drawCircle(c, r * 0.44, Paint()..color = col);
    canvas.drawCircle(c, r * 0.20, Paint()..color = Colors.white);
  }

  void _paintReceiver(
    Canvas canvas,
    Rect rect,
    LightColor requiredColor,
    LightColor incomingColor,
    double pulse,
  ) {
    final c = rect.center;
    final targetCol = colorForLight(requiredColor);
    final isLit = incomingColor == requiredColor;
    final r = rect.width * 0.36;

    // Outer radiant aura when energized!
    if (isLit) {
      canvas.drawCircle(
        c,
        r * 1.45,
        Paint()
          ..shader = RadialGradient(
            colors: <Color>[
              targetCol.withValues(alpha: 0.55 * pulse),
              targetCol.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: c, radius: r * 1.45)),
      );
    }

    // Hexagonal crystal prism body
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final a = (math.pi / 3.0) * i - math.pi / 2.0;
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
            ? targetCol.withValues(alpha: 0.92)
            : targetCol.withValues(alpha: 0.16),
    );
    canvas.drawPath(
      hex,
      Paint()
        ..color = targetCol
        ..style = PaintingStyle.stroke
        ..strokeWidth = isLit ? 3.0 : 2.2,
    );

    // Center crystal star/gem
    canvas.drawCircle(
      c,
      isLit ? r * 0.36 : r * 0.22,
      Paint()
        ..color = isLit
            ? Colors.white.withValues(alpha: 0.95)
            : targetCol.withValues(alpha: 0.75),
    );
  }

  void _paintMirror(Canvas canvas, Rect rect, int orientation) {
    final c = rect.center;
    final r = rect.width * 0.36;

    // Interactive circular mount socket (signals tappable rotatable tile!)
    canvas.drawCircle(
      c,
      r * 1.05,
      Paint()..color = const Color(0xFF1E293B).withValues(alpha: 0.72),
    );
    canvas.drawCircle(
      c,
      r * 1.05,
      Paint()
        ..color = const Color(0xFF94A3B8).withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Diagonal reflective mirror blade ('/' if 0, '\' if 1)
    final p1 = orientation == 0
        ? Offset(c.dx - r * 0.78, c.dy + r * 0.78)
        : Offset(c.dx - r * 0.78, c.dy - r * 0.78);
    final p2 = orientation == 0
        ? Offset(c.dx + r * 0.78, c.dy - r * 0.78)
        : Offset(c.dx + r * 0.78, c.dy + r * 0.78);

    // Metallic backing
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = const Color(0xFF64748B)
        ..strokeWidth = math.max(7.0, rect.width * 0.16)
        ..strokeCap = StrokeCap.round,
    );
    // Bright silver reflective face
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = const Color(0xFFE0F2FE)
        ..strokeWidth = math.max(3.6, rect.width * 0.085)
        ..strokeCap = StrokeCap.round,
    );
    // Specular white highlight
    canvas.drawLine(
      Offset.lerp(p1, p2, 0.2)!,
      Offset.lerp(p1, p2, 0.8)!,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintSplitter(Canvas canvas, Rect rect, int orientation, double pulse) {
    final c = rect.center;
    final r = rect.width * 0.38;

    // Translucent prism mount
    canvas.drawCircle(
      c,
      r * 1.04,
      Paint()..color = const Color(0xFF0E7490).withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      c,
      r * 1.04,
      Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    final p1 = orientation == 0
        ? Offset(c.dx - r * 0.80, c.dy + r * 0.80)
        : Offset(c.dx - r * 0.80, c.dy - r * 0.80);
    final p2 = orientation == 0
        ? Offset(c.dx + r * 0.80, c.dy - r * 0.80)
        : Offset(c.dx + r * 0.80, c.dy + r * 0.80);

    // Half-silvered golden-cyan crystal splitter beam
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = const Color(0xFF38BDF8).withValues(alpha: 0.68)
        ..strokeWidth = math.max(8.0, rect.width * 0.18)
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      p1,
      p2,
      Paint()
        ..color = const Color(0xFFFFE047).withValues(alpha: 0.92)
        ..strokeWidth = math.max(2.6, rect.width * 0.06)
        ..strokeCap = StrokeCap.round,
    );

    // Center diamond prism node (distinguishes splitter from solid mirror!)
    final dr = r * 0.32;
    final diamond = Path()
      ..moveTo(c.dx, c.dy - dr)
      ..lineTo(c.dx + dr, c.dy)
      ..lineTo(c.dx, c.dy + dr)
      ..lineTo(c.dx - dr, c.dy)
      ..close();
    canvas.drawPath(
      diamond,
      Paint()..color = Colors.white.withValues(alpha: 0.88 * pulse),
    );
  }

  void _paintFilter(Canvas canvas, Rect rect, LightColor filterColor) {
    final c = rect.center;
    final col = colorForLight(filterColor);
    final r = rect.width * 0.34;

    canvas.drawCircle(
      c,
      r,
      Paint()..color = col.withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = col
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
    canvas.drawCircle(
      c,
      r * 0.45,
      Paint()..color = col.withValues(alpha: 0.80),
    );
  }

  @override
  bool shouldRepaint(covariant OpticsBoardPainter oldDelegate) => true;
}
