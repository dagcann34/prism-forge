/// Interactive 4-Step Animated Visual Mastery Tutorial for PRISM FORGE.
///
/// Features a swipeable 4-step carousel with live CustomPainter mini-board
/// demonstrations showing exactly how to play:
/// 1. Drag, Snap & Clear Rows/Columns
/// 2. 4+ Same-Color Resonance (×1.5) & Shattering 🔒 Locked Keystones
/// 3. Golden Prism Anvil (3 Turns -> 🌈 Wildcard ★) & ★→★ Optical Lasers
/// 4. 1,000 Stages, 100 Boss Powers & Tactical Boosters (↩ 🔀 💡 ★ Nova)
library;

import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../engine/models.dart';
import '../../theme/prism_themes.dart';
import 'prism_juicy_button.dart';

class HowToPlaySheet extends StatefulWidget {
  const HowToPlaySheet({
    super.key,
    required this.palette,
    required this.locale,
    this.reducedMotion = false,
  });

  final PrismPalette palette;
  final AppLocale locale;
  final bool reducedMotion;

  @override
  State<HowToPlaySheet> createState() => _HowToPlaySheetState();
}

class _HowToPlaySheetState extends State<HowToPlaySheet>
    with SingleTickerProviderStateMixin {
  late final PageController _pageCtrl;
  late final AnimationController _demoCtrl;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    _demoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
      value: 0.45,
    );
    if (!widget.reducedMotion) {
      _demoCtrl.repeat();
    }
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _demoCtrl.dispose();
    super.dispose();
  }

  void _goToStep(int next) {
    final target = next.clamp(0, 3);
    setState(() => _step = target);
    _pageCtrl.animateToPage(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTr = widget.locale == AppLocale.tr;
    final p = widget.palette;

    final steps = <(String, String, String, Color)>[
      (
        '🧩',
        isTr ? '1. Sürükle, Yerleştir & Temizle' : '1. Drag, Snap & Clear Lines',
        isTr
            ? 'Alttaki renkli kristal parçaları 8×8 tahtaya sürükle. Yatay veya dikey bir sırayı tamamen doldurduğunda parlayarak temizlenir!'
            : 'Drag vibrant crystal pieces onto the 8×8 board. Fill any full row or column to shatter it for combo points and energy!',
        const Color(0xFF22E8FF),
      ),
      (
        '🌈',
        isTr
            ? '2. Renk Rezonansı (×1.5) & 🔒 Mühür'
            : '2. 4+ Color Resonance & 🔒 Seals',
        isTr
            ? 'Bir satırda en az 4 aynı renkli blok birleştirirsen ×1.5 Prizma Rezonansı patlar ve 🔒 Kilitli Mühürleri tek seferde kırar!'
            : 'Clear a line with 4+ matching colors to trigger ×1.5 Prism Resonance and shatter 🔒 Locked Keystones in one strike!',
        const Color(0xFFFF5C9F),
      ),
      (
        '⚒️',
        isTr ? '3. Altın Örs & ★→★ Lazer Zinciri' : '3. Golden Anvil & ★→★ Lasers',
        isTr
            ? 'Sıkıştığın parçayı sağdaki Örs’e bırak: 3 hamlede 🌈 Joker + ★ olur! Aynı hizadaki ★ çekirdekler patlayınca lazer sıçratır.'
            : 'Stash a piece in the Golden Anvil: in 3 turns it becomes a 🌈 Wildcard + ★! Aligned ★ Cores fire chain-reaction lasers.',
        const Color(0xFFFFC107),
      ),
      (
        '👑',
        isTr ? '4. Boss Savaşları & Taktik Güçler' : '4. Boss Battles & Power-Ups',
        isTr
            ? 'Her 10. bölümde özel Boss güçleriyle (❄️ 🔒 🌀) kapış! ↩ Geri Al, 🔀 Karıştır, 💡 İpucu ve %100 Enerjide 3×3 Nova senin yanında.'
            : 'Outsmart Boss powers (❄️ 🔒 🌀) every 10 stages! Use ↩ Undo, 🔀 Shuffle, 💡 Hint, and 3×3 Quantum Nova at 100% Energy.',
        const Color(0xFFC06CFF),
      ),
    ];

    final isLast = _step == steps.length - 1;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.84,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border.all(
          color: steps[_step].$4.withValues(alpha: 0.65),
          width: 1.6,
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[Color(0xFFFF4FC3), Color(0xFF22E8FF)],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              PrismMenuHeaderRibbon(
                title: isTr
                    ? '✨ Ustalık Rehberi — Nasıl Oynanır?'
                    : '✨ Mastery Guide — How to Play',
                subtitle: isTr
                    ? 'Adım ${_step + 1} / ${steps.length} • Görsel Anlatım'
                    : 'Step ${_step + 1} / ${steps.length} • Visual Guide',
                gradient: const <Color>[
                  Color(0xFFFF4FC3),
                  Color(0xFF7C3AED),
                  Color(0xFF22E8FF),
                ],
                reducedMotion: widget.reducedMotion,
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 12),

              // Interactive Visual Mini-Board Carousel
              SizedBox(
                height: 270,
                child: PageView.builder(
                  controller: _pageCtrl,
                  itemCount: steps.length,
                  onPageChanged: (idx) => setState(() => _step = idx),
                  itemBuilder: (context, idx) {
                    final item = steps[idx];
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[
                            item.$4.withValues(alpha: 0.2),
                            p.surfaceElevated,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: item.$4.withValues(alpha: 0.65),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: <Widget>[
                          // Live Animated Visual Mini-Board Diagram
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: double.infinity,
                                color: const Color(0xFF0E163A),
                                child: AnimatedBuilder(
                                  animation: _demoCtrl,
                                  builder: (context, _) => CustomPaint(
                                    painter: _TutorialVisualPainter(
                                      stepIndex: idx,
                                      phase: _demoCtrl.value,
                                      accent: item.$4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${item.$1} ${item.$2}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.$3,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: p.mutedInk,
                              fontSize: 11.8,
                              height: 1.38,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Interactive Step Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  for (var i = 0; i < steps.length; i++)
                    GestureDetector(
                      onTap: () => _goToStep(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: i == _step ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == _step
                              ? steps[i].$4
                              : p.mutedInk.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 14),

              // Prev / Next / Start Playing 3D Buttons
              Row(
                children: <Widget>[
                  if (_step > 0) ...<Widget>[
                    PrismJuicyButton(
                      style: PrismJuiceStyle.violet,
                      borderRadius: 13,
                      lipHeight: 3.0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      reducedMotion: widget.reducedMotion,
                      onTap: () => _goToStep(_step - 1),
                      child: Text(
                        isTr ? '← Geri' : '← Back',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: PrismJuicyButton(
                      key: const ValueKey<String>('tutorial_primary_button'),
                      style: isLast
                          ? PrismJuiceStyle.mint
                          : PrismJuiceStyle.lagoon,
                      borderRadius: 14,
                      lipHeight: 3.4,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      glow: isLast,
                      reducedMotion: widget.reducedMotion,
                      onTap: isLast
                          ? () => Navigator.of(context).pop()
                          : () => _goToStep(_step + 1),
                      child: Text(
                        isLast
                            ? (isTr
                                  ? '🚀 Anladım, Oynamaya Başla!'
                                  : '🚀 Got It, Let’s Play!')
                            : (isTr ? 'Sonraki Adım →' : 'Next Step →'),
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Live procedural mini-board diagram illustrating each core PRISM FORGE mechanic.
class _TutorialVisualPainter extends CustomPainter {
  const _TutorialVisualPainter({
    required this.stepIndex,
    required this.phase,
    required this.accent,
  });

  final int stepIndex;
  final double phase;
  final Color accent;

  void _drawMiniGem(
    Canvas canvas,
    Rect rect,
    Color base, {
    bool isStar = false,
    bool isLocked = false,
    bool isWild = false,
    double glow = 0,
  }) {
    final rr = RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(6));
    if (glow > 0) {
      canvas.drawRRect(
        rr.inflate(2),
        Paint()..color = base.withValues(alpha: 0.45 * glow),
      );
    }
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isWild
              ? const <Color>[
                  Color(0xFF00E5FF),
                  Color(0xFFFF4FC3),
                  Color(0xFFFFEE32),
                  Color(0xFF34F5A4),
                ]
              : <Color>[
                  Color.lerp(base, Colors.white, 0.38)!,
                  base,
                  Color.lerp(base, Colors.black, 0.24)!,
                ],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = Colors.white.withValues(alpha: 0.65),
    );
    if (isStar) {
      final c = rect.center;
      final r = rect.width * 0.28;
      final star = Path()
        ..moveTo(c.dx, c.dy - r)
        ..lineTo(c.dx + r * 0.35, c.dy - r * 0.35)
        ..lineTo(c.dx + r, c.dy)
        ..lineTo(c.dx + r * 0.35, c.dy + r * 0.35)
        ..lineTo(c.dx, c.dy + r)
        ..lineTo(c.dx - r * 0.35, c.dy + r * 0.35)
        ..lineTo(c.dx - r, c.dy)
        ..lineTo(c.dx - r * 0.35, c.dy - r * 0.35)
        ..close();
      canvas.drawPath(star, Paint()..color = const Color(0xFFFFEE58));
    }
    if (isLocked) {
      canvas.drawCircle(
        rect.center,
        rect.width * 0.22,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = const Color(0xFFFFE14D),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    const cols = 5;
    const rows = 3;
    final cell = math.min((size.width - 36) / cols, (size.height - 22) / rows);
    final ox = (size.width - cell * cols) / 2;
    final oy = (size.height - cell * rows) / 2;

    // Subtle 5x3 tutorial grid background with accent crystal frame
    final frameRect = Rect.fromLTWH(
      ox - 4,
      oy - 4,
      cell * cols + 8,
      cell * rows + 8,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(frameRect, const Radius.circular(10)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = accent.withValues(alpha: 0.42),
    );
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final rect = Rect.fromLTWH(ox + c * cell, oy + r * cell, cell, cell);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(2), const Radius.circular(6)),
          Paint()..color = Colors.white.withValues(alpha: 0.08),
        );
      }
    }

    Rect cellRect(int c, int r) =>
        Rect.fromLTWH(ox + c * cell, oy + r * cell, cell, cell);

    if (stepIndex == 0) {
      // Step 1: Piece slides smoothly into row 1 & lights up the full row!
      final snap = (phase * 1.4).clamp(0.0, 1.0);
      final ease = Curves.easeOutBack.transform(snap);
      final flash = phase > 0.65 ? math.sin((phase - 0.65) / 0.35 * math.pi) : 0.0;
      const colors = <Color>[
        Color(0xFF00D4FF),
        Color(0xFFFF5C9F),
        Color(0xFFFFC107),
      ];
      for (var c = 0; c < 3; c++) {
        _drawMiniGem(canvas, cellRect(c, 1), colors[c], glow: flash);
      }
      final dy = (1 - ease) * cell * 1.1;
      _drawMiniGem(
        canvas,
        cellRect(3, 1).shift(Offset(0, dy)),
        const Color(0xFF34F5A4),
        glow: flash,
      );
      _drawMiniGem(
        canvas,
        cellRect(4, 1).shift(Offset(0, dy)),
        const Color(0xFF34F5A4),
        glow: flash,
      );
      if (flash > 0.05) {
        final rowRect = Rect.fromLTWH(ox, oy + cell, cell * cols, cell);
        canvas.drawRRect(
          RRect.fromRectAndRadius(rowRect, const Radius.circular(8)),
          Paint()..color = const Color(0xFFFFEE58).withValues(alpha: 0.32 * flash),
        );
      }
    } else if (stepIndex == 1) {
      // Step 2: 4 matching magenta blocks + 1 Locked block -> Resonance beam!
      final pulse = 0.5 + 0.5 * math.sin(phase * math.pi * 2);
      for (var c = 0; c < 4; c++) {
        _drawMiniGem(
          canvas,
          cellRect(c, 1),
          const Color(0xFFFF4F9A),
          glow: pulse,
        );
      }
      _drawMiniGem(
        canvas,
        cellRect(4, 1),
        const Color(0xFF635BFF),
        isLocked: true,
        glow: pulse,
      );
      final beamY = oy + cell * 1.5;
      canvas.drawLine(
        Offset(ox + 6, beamY),
        Offset(ox + cell * cols - 6, beamY),
        Paint()
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFE14D).withValues(alpha: 0.55 * pulse),
      );
    } else if (stepIndex == 2) {
      // Step 3: Golden Anvil Wildcard + Aligned ★→★ Optical Laser!
      final beamT = (phase * 1.3).clamp(0.0, 1.0);
      _drawMiniGem(
        canvas,
        cellRect(0, 1),
        const Color(0xFFFFD60A),
        isWild: true,
        isStar: true,
        glow: 0.9,
      );
      _drawMiniGem(
        canvas,
        cellRect(4, 1),
        const Color(0xFF22E8FF),
        isStar: true,
        glow: 0.9,
      );
      final p1 = cellRect(0, 1).center;
      final p2 = cellRect(4, 1).center;
      final tip = Offset.lerp(p1, p2, Curves.easeOutCubic.transform(beamT))!;
      canvas.drawLine(
        p1,
        tip,
        Paint()
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFFFE14D).withValues(alpha: 0.6),
      );
      canvas.drawLine(
        p1,
        tip,
        Paint()
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..color = Colors.white,
      );
    } else {
      // Step 4: 3x3 Quantum Nova shockwave + vibrant booster blocks
      final wave = Curves.easeOutCubic.transform(phase);
      final center = cellRect(2, 1).center;
      const palette = <Color>[
        Color(0xFF4CC9FF),
        Color(0xFFFF9100),
        Color(0xFFFFEE32),
        Color(0xFFFF4FC3),
        Color(0xFF34F5A4),
      ];
      for (var c = 0; c < cols; c++) {
        _drawMiniGem(canvas, cellRect(c, 1), palette[c], isStar: c == 2);
      }
      canvas.drawCircle(
        center,
        cell * (0.4 + 1.45 * wave),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..color = const Color(0xFFFFE14D).withValues(alpha: (1 - wave) * 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TutorialVisualPainter oldDelegate) =>
      oldDelegate.stepIndex != stepIndex || oldDelegate.phase != phase;
}
