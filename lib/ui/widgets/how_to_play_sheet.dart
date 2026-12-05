/// Visual bilingual Quick-Rules & Mastery Guide sheet for PRISM FORGE.
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../engine/models.dart';
import '../../theme/prism_themes.dart';
import 'prism_juicy_button.dart';

class HowToPlaySheet extends StatelessWidget {
  const HowToPlaySheet({
    super.key,
    required this.palette,
    required this.locale,
  });

  final PrismPalette palette;
  final AppLocale locale;

  @override
  Widget build(BuildContext context) {
    final isTr = locale == AppLocale.tr;
    final items = <(String, String, String, Color)>[
      (
        '🌈',
        isTr ? '4+ Prizma Rezonansı (×1.5)' : '4+ Color Resonance (×1.5)',
        isTr
            ? 'Bir satır veya sütunu en az 4 aynı renkli blokla temizle: ×1.5 puan, ekstra enerji kazan ve 🔒 Kilitli Mühürleri parçala!'
            : 'Clear a line containing 4+ matching colors for ×1.5 points, bonus energy, and instant 🔒 Locked Keystone shattering!',
        const Color(0xFFFF5C9F),
      ),
      (
        '⚒️',
        isTr ? 'Altın Prizma Örsü (3 Tur = 🌈★)' : 'Golden Prism Anvil (3t = 🌈★)',
        isTr
            ? 'Sıkıştığın parçayı sağdaki Örs’e bırak. 3 hamle bekledikten sonra tüm renklerle eşleşen gökkuşağı Joker + ★ Çekirdek olur.'
            : 'Stash any piece in the Anvil slot. After 3 placements it tempers into an Iridescent 🌈 Wildcard + ★ Prism Core!',
        const Color(0xFFFFC107),
      ),
      (
        '★',
        isTr ? '2×2 Kristal Döküm & ★→★ Lazer' : '2×2 Synthesis & ★→★ Lasers',
        isTr
            ? 'Aynı renkten 2×2 kare oluşturduğunda yeni ★ Çekirdek doğar. Hizalanmış ★ çekirdekler patlayınca birbirine lazer sıçratır!'
            : 'Form a 2×2 same-color quad to forge a brand-new ★ Core. Aligned ★ Cores fire chain-reaction optical lasers across the board!',
        const Color(0xFF22E8FF),
      ),
      (
        '👑',
        isTr ? '1.000 Bölüm, 100 Boss & Güçlendiriciler' : '1,000 Stages, 100 Bosses & Boosters',
        isTr
            ? '↩ Geri Al, 🔀 Karıştır ve 💡 İpucu ile taktik kur! Her 10. Boss bölümünde özel Boss güçlerini alt edip %100 Enerjiyle Nova patlat.'
            : 'Use ↩ Undo, 🔀 Shuffle & 💡 Hint! Outsmart real Boss abilities on every 10th stage and unleash 100% Energy for a 3×3 Nova.',
        const Color(0xFFC06CFF),
      ),
    ];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.84,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        border: Border.all(
          color: const Color(0xFFFF4FC3).withValues(alpha: 0.55),
          width: 1.6,
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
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
                gradient: const <Color>[
                  Color(0xFFFF4FC3),
                  Color(0xFF7C3AED),
                  Color(0xFF22E8FF),
                ],
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < items.length; i++)
                PrismPopIn(
                  delayIndex: i,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 9),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          items[i].$4.withValues(alpha: 0.22),
                          palette.surfaceElevated,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: items[i].$4.withValues(alpha: 0.65),
                        width: 1.4,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: <Color>[
                                items[i].$4,
                                items[i].$4.withValues(alpha: 0.68),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: items[i].$4.withValues(alpha: 0.42),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            items[i].$1,
                            style: const TextStyle(fontSize: 19),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                items[i].$2,
                                style: TextStyle(
                                  color: palette.ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                items[i].$3,
                                style: TextStyle(
                                  color: palette.mutedInk,
                                  fontSize: 11.5,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              PrismJuicyButton(
                style: PrismJuiceStyle.mint,
                borderRadius: 14,
                lipHeight: 3.5,
                padding: const EdgeInsets.symmetric(vertical: 12),
                glow: true,
                onTap: () => Navigator.of(context).pop(),
                child: Text(
                  isTr ? '🚀 Anladım, Oynayalım!' : '🚀 Got It, Let’s Play!',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
