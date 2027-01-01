/// Brand-new illustrated 6-Step Interactive Visual Guide for PRISM FORGE 3.0.
///
/// Each step pairs crystal-clear bilingual instructions (TR / EN) with a live
/// custom-painted mini optical diagram showing the exact beam & hardware physics!
library;

import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class OpticsHowToPlayDialog extends StatefulWidget {
  const OpticsHowToPlayDialog({
    super.key,
    required this.isTr,
  });

  final bool isTr;

  @override
  State<OpticsHowToPlayDialog> createState() => _OpticsHowToPlayDialogState();
}

class _OpticsHowToPlayDialogState extends State<OpticsHowToPlayDialog> {
  int _step = 0;

  static const int _totalSteps = 6;

  static const List<({
    Color accent,
    String titleTr,
    String titleEn,
    String bodyTr,
    String bodyEn,
    String tipTr,
    String tipEn,
  })> _pages = <({
    Color accent,
    String titleTr,
    String titleEn,
    String bodyTr,
    String bodyEn,
    String tipTr,
    String tipEn,
  })>[
    (
      accent: Color(0xFF22E8FF),
      titleTr: 'Aynalar & Işın Bölücüler',
      titleEn: 'Mirrors & Beam Splitters',
      bodyTr:
          'Aynalara dokunarak 90° döndür ve lazer ışınını kristal hedefe yönlendir. Altın-mavi Işın Bölücüler ise ışığı hem düz geçirir hem 90° yansıtarak tek lazerle iki hedefi aynı anda yakar!',
      bodyEn:
          'Tap Mirrors to rotate 90° and bounce lasers into crystal receivers. Half-silvered Beam Splitters transmit straight AND reflect 90° to power multiple crystals from one source!',
      tipTr: 'Kristal hedefler saydamdır — ışık içinden geçip arkadaki diğer hedefe ulaşabilir.',
      tipEn: 'Crystal receivers are translucent — beams pass through them to reach targets behind.',
    ),
    (
      accent: Color(0xFFFF8A00),
      titleTr: 'Buzul Erimesi & 3×3 Nova Patlaması',
      titleEn: 'Ice Melt & 3×3 Nova Detonation',
      bodyTr:
          'Lazeri buzlu kristal bloklara çevirdiğinde eriyip parçalanır ve yeni koridorlar açılır! Altın-eflatun Nova Bombasını vurduğunda ise 3×3 şok dalgasıyla çevresindeki tüm buzulları ve yakın bombaları zincirleme patlatır!',
      bodyEn:
          'Aim a laser at Frosted Ice Blocks to melt & shatter new corridors open! Strike a golden-magenta Nova Bomb to unleash a 3×3 shockwave that blasts surrounding ice and chains nearby bombs!',
      tipTr: 'Önce buzulları patlat, sonra açılan koridordan lazeri hedef kristale yönlendir!',
      tipEn: 'Shatter the ice barrier first, then route your beam through the newly opened lane!',
    ),
    (
      accent: Color(0xFF38BDF8),
      titleTr: '4 Açılı Zırhlı Köşe Prizması',
      titleEn: '4-Way Armored Corner Prism',
      bodyTr:
          'Klasik aynaların aksine üçgen Köşe Prizmaları 4 farklı açıya döner. Yalnızca parlak krom yüzü ışığı 90° yansıtır; koyu zırhlı arka yüzüne çarpan ışın durur!',
      bodyEn:
          'Unlike 2-sided mirrors, triangular Corner Prisms rotate across 4 angles. Only the gleaming chrome hypotenuse reflects light 90° — beams hitting the armored back are blocked!',
      tipTr: 'Her dokunuşta 90° döner — doğru açıyı ışının geldiği yöne göre hizala.',
      tipEn: 'Each tap rotates 90° — align the bright chrome face toward the incoming beam.',
    ),
    (
      accent: Color(0xFF22E58B),
      titleTr: 'Envanter & Kuantum Portallar',
      titleEn: 'Toolbelt & Quantum Portals',
      bodyTr:
          'Mühendislik odalarında alttaki envanterden Ayna veya Bölücü seçip boş karelere kendin yerleştir (Kaldır aracıyla geri alabilirsin). Dönen Kuantum Portallara giren ışın, duvar arkasındaki eş portaldan aynı yönde çıkar!',
      bodyEn:
          'In Engineering Labs, pick Mirrors or Splitters from your dock and place them on empty cells (use Pick Up to reclaim). Beams entering a spinning Quantum Portal exit its twin in the exact same direction!',
      tipTr: 'Yeşil çerçeveli parçalar senin yerleştirdiğin parçalardır.',
      tipEn: 'Green-rimmed fixtures mark the pieces you placed from your toolbelt.',
    ),
    (
      accent: Color(0xFFF04BFF),
      titleTr: 'RGB Işık Sentezi & Tehlike Kristali',
      titleEn: 'RGB Mixing & Dark Hazards',
      bodyTr:
          'Ana renkleri aynı hedefte birleştir: K+Y=Sarı, K+M=Eflatun, Y+M=Camgöbeği, K+Y+M=Saf Beyaz! Elmas filtreler ışının rengini dönüştürür. Sivri kırmızı Tehlike Kristaline tek bir ışın bile çarparsa devre kısa devre yapar!',
      bodyEn:
          'Combine primaries in one receiver: R+G=Yellow, R+B=Magenta, G+B=Cyan, R+G+B=Pure White! Diamond filters shift beam color. Never hit a spiky crimson Hazard Crystal — it short-circuits the bench!',
      tipTr: 'Hedef kristalin dışındaki renk halkaları hangi RGB kanalının eksik olduğunu gösterir.',
      tipEn: 'Colored arcs around composite receivers show which RGB channels are lit vs. missing.',
    ),
    (
      accent: Color(0xFFFFD84D),
      titleTr: '150 Oda, 🔥 ZOR Mod & Gözlemevi',
      titleEn: '150 Labs, 🔥 HARD Mode & Observatory',
      bodyTr:
          '7 Diyar boyunca 150 benzersiz odada 450 yıldız toplayıp Prizma Gözlemevi\'ndeki 7 Antik Anıtı ve 4 özel Lazer Stilini aç! Daha sert meydan okuma için üstteki "🔥 ZOR" modunu aç veya Sonsuz Lab\'da rekor kır!',
      bodyEn:
          'Conquer 150 uniquely themed labs across 7 Realms, earn 450 stars to light all 7 Prism Observatory Monuments, and unlock 4 Laser Styles! Toggle "🔥 HARD" mode for tight move limits or chase streaks in Endless Lab!',
      tipTr: 'Hedef hamlede (Par) bitirerek her odadan 3★ kazan!',
      tipEn: 'Solve within Par moves to earn 3★ on every single chamber!',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cur = _pages[_step];
    final isTr = widget.isTr;

    return AlertDialog(
      backgroundColor: const Color(0xFF0B132B),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: cur.accent.withValues(alpha: 0.78), width: 1.6),
      ),
      titlePadding: const EdgeInsets.fromLTRB(18, 16, 14, 8),
      contentPadding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
      title: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isTr
                      ? 'PRISM FORGE 3.0 REHBERİ • Adım ${_step + 1} / $_totalSteps'
                      : 'PRISM FORGE 3.0 GUIDE • Step ${_step + 1} / $_totalSteps',
                  style: TextStyle(
                    color: cur.accent,
                    fontSize: 10.8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isTr ? cur.titleTr : cur.titleEn,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey<String>('guide_close_button'),
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded, color: Colors.white60, size: 20),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // Live Illustrated Mini-Diagram Canvas!
            Container(
              height: 112,
              decoration: BoxDecoration(
                color: const Color(0xFF070D1F),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cur.accent.withValues(alpha: 0.40)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: CustomPaint(
                  painter: _GuideDiagramPainter(step: _step, accent: cur.accent),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isTr ? cur.bodyTr : cur.bodyEn,
              style: const TextStyle(
                color: Color(0xFFE2E8F0),
                fontSize: 12.8,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: cur.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: cur.accent.withValues(alpha: 0.35)),
              ),
              child: Text(
                isTr ? cur.tipTr : cur.tipEn,
                style: TextStyle(
                  color: cur.accent,
                  fontSize: 11.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (var i = 0; i < _totalSteps; i++)
                  Container(
                    width: i == _step ? 22 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: i == _step ? cur.accent : Colors.white24,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: <Widget>[
        if (_step > 0)
          TextButton(
            key: const ValueKey<String>('guide_prev_button'),
            onPressed: () => setState(() => _step--),
            child: Text(
              isTr ? '← Geri' : '← Back',
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        TextButton(
          key: const ValueKey<String>('guide_next_button'),
          onPressed: () {
            if (_step < _totalSteps - 1) {
              setState(() => _step++);
            } else {
              Navigator.of(context).pop();
            }
          },
          child: Text(
            _step < _totalSteps - 1
                ? (isTr ? 'İleri →' : 'Next →')
                : (isTr ? 'Başla! ✨' : 'Let\'s Play! ✨'),
            style: TextStyle(
              color: cur.accent,
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }
}

class _GuideDiagramPainter extends CustomPainter {
  const _GuideDiagramPainter({required this.step, required this.accent});

  final int step;
  final Color accent;

  void _beam(Canvas canvas, Offset a, Offset b, Color c) {
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = c.withValues(alpha: 0.35)
        ..strokeWidth = 11
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = c
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = Colors.white
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
  }

  void _hex(Canvas canvas, Offset c, double r, Color col, {bool filled = true}) {
    final p = Path();
    for (var i = 0; i < 6; i++) {
      final a = (math.pi / 3) * i - math.pi / 6;
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        p.moveTo(pt.dx, pt.dy);
      } else {
        p.lineTo(pt.dx, pt.dy);
      }
    }
    p.close();
    canvas.drawPath(p, Paint()..color = filled ? col.withValues(alpha: 0.85) : const Color(0xFF0F172A));
    canvas.drawPath(
      p,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = col,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cy = h * 0.54;

    // Subtle background grid
    final gp = Paint()
      ..color = accent.withValues(alpha: 0.12)
      ..strokeWidth = 1;
    for (var x = 24.0; x < w; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gp);
    }
    for (var y = 20.0; y < h; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gp);
    }

    switch (step) {
      case 0: // Mirror + Splitter
        final e = Offset(w * 0.16, cy);
        final s = Offset(w * 0.50, cy);
        final r1 = Offset(w * 0.84, cy);
        final r2 = Offset(w * 0.50, h * 0.18);
        _beam(canvas, e, r1, const Color(0xFF22E8FF));
        _beam(canvas, s, r2, const Color(0xFF22E8FF));
        canvas.drawCircle(e, 11, Paint()..color = const Color(0xFF22E8FF));
        canvas.drawCircle(e, 5, Paint()..color = Colors.white);
        canvas.drawLine(
          s + const Offset(-13, 13),
          s + const Offset(13, -13),
          Paint()
            ..color = const Color(0xFFFFE047)
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round,
        );
        _hex(canvas, r1, 13, const Color(0xFF22E8FF));
        _hex(canvas, r2, 12, const Color(0xFF22E8FF));

      case 1: // Ice Melt + 3x3 Nova Bomb Blast
        final e = Offset(w * 0.14, cy);
        final bomb = Offset(w * 0.50, cy);
        final r = Offset(w * 0.86, cy);
        _beam(canvas, e, bomb, const Color(0xFFFF3860));
        _beam(canvas, bomb, r, const Color(0xFFFF3860));
        // 3x3 blast shockwave
        canvas.drawCircle(
          bomb,
          36,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6
            ..color = const Color(0xFFFFD84D).withValues(alpha: 0.75),
        );
        // Shattering ice blocks around bomb
        for (final off in const <Offset>[Offset(-24, -22), Offset(24, -22), Offset(0, 26)]) {
          final rect = Rect.fromCenter(center: bomb + off, width: 18, height: 18);
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(4)),
            Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.55),
          );
        }
        canvas.drawCircle(bomb, 13, Paint()..color = const Color(0xFFFFD84D));
        canvas.drawCircle(bomb, 7, Paint()..color = Colors.white);
        canvas.drawCircle(e, 10, Paint()..color = const Color(0xFFFF3860));
        _hex(canvas, r, 13, const Color(0xFFFF3860));

      case 2: // 4-Way Armored Corner Prism
        final e = Offset(w * 0.18, cy + 12);
        final p = Offset(w * 0.52, cy + 12);
        final r = Offset(w * 0.52, h * 0.18);
        _beam(canvas, e, p, const Color(0xFF22E8FF));
        _beam(canvas, p, r, const Color(0xFF22E8FF));
        final tri = Path()
          ..moveTo(p.dx + 16, p.dy + 16)
          ..lineTo(p.dx + 16, p.dy - 16)
          ..lineTo(p.dx - 16, p.dy + 16)
          ..close();
        canvas.drawPath(tri, Paint()..color = const Color(0xFF1E293B));
        canvas.drawLine(
          Offset(p.dx - 16, p.dy + 16),
          Offset(p.dx + 16, p.dy - 16),
          Paint()
            ..color = const Color(0xFF22E8FF)
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round,
        );
        canvas.drawCircle(e, 10, Paint()..color = const Color(0xFF22E8FF));
        _hex(canvas, r, 12, const Color(0xFF22E8FF));

      case 3: // Quantum Portals across Obsidian Wall
        final e = Offset(w * 0.12, cy);
        final p1 = Offset(w * 0.34, cy);
        final p2 = Offset(w * 0.66, cy);
        final r = Offset(w * 0.88, cy);
        _beam(canvas, e, p1, const Color(0xFF22E58B));
        _beam(canvas, p2, r, const Color(0xFF22E58B));
        // Obsidian wall in center
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(w * 0.50, cy), width: 16, height: h * 0.72),
            const Radius.circular(5),
          ),
          Paint()..color = const Color(0xFF334155),
        );
        for (final pt in <Offset>[p1, p2]) {
          canvas.drawCircle(
            pt,
            13,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2
              ..color = const Color(0xFF22E8FF),
          );
          canvas.drawCircle(
            pt,
            8,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.2
              ..color = const Color(0xFFFF9F1C),
          );
        }
        canvas.drawCircle(e, 10, Paint()..color = const Color(0xFF22E58B));
        _hex(canvas, r, 13, const Color(0xFF22E58B));

      case 4: // RGB White Mixing + Dark Hazard
        final center = Offset(w * 0.48, cy);
        _beam(canvas, Offset(w * 0.14, cy - 20), center, const Color(0xFFFF3860));
        _beam(canvas, Offset(w * 0.14, cy + 20), center, const Color(0xFF22E58B));
        _beam(canvas, Offset(w * 0.48, h * 0.12), center, const Color(0xFF3B9BFF));
        _hex(canvas, center, 16, Colors.white);
        // Spiky red hazard on the right
        final hz = Offset(w * 0.80, cy);
        final star = Path();
        for (var i = 0; i < 16; i++) {
          final rad = i.isEven ? 14.0 : 7.0;
          final a = (math.pi / 8) * i;
          final pt = Offset(hz.dx + math.cos(a) * rad, hz.dy + math.sin(a) * rad);
          if (i == 0) {
            star.moveTo(pt.dx, pt.dy);
          } else {
            star.lineTo(pt.dx, pt.dy);
          }
        }
        star.close();
        canvas.drawPath(star, Paint()..color = const Color(0xFF450A18));
        canvas.drawPath(
          star,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0
            ..color = const Color(0xFFFF3860),
        );

      default: // Observatory 3-Star + 7 Realms Rainbow Fan
        final center = Offset(w * 0.50, cy + 8);
        const cols = <Color>[
          Color(0xFF22E8FF),
          Color(0xFF22E58B),
          Color(0xFFFFE047),
          Color(0xFFF04BFF),
          Color(0xFFFF3860),
        ];
        for (var i = 0; i < cols.length; i++) {
          final angle = -math.pi + (i + 1) * (math.pi / (cols.length + 1));
          _beam(
            canvas,
            center,
            center + Offset(math.cos(angle) * 76, math.sin(angle) * 52),
            cols[i],
          );
        }
        _hex(canvas, center, 16, const Color(0xFFFFD84D));
    }
  }

  @override
  bool shouldRepaint(covariant _GuideDiagramPainter oldDelegate) =>
      oldDelegate.step != step || oldDelegate.accent != accent;
}
