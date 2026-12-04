/// Visual bilingual Quick-Rules & Mastery Guide sheet for PRISM FORGE.
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../engine/models.dart';
import '../../theme/prism_themes.dart';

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
    final items = <(String, String, String)>[
      (
        '🌈',
        isTr ? '4+ Prizma Rezonansı (×1.5)' : '4+ Color Resonance (×1.5)',
        isTr
            ? 'Bir satır veya sütunu en az 4 aynı renkli blokla temizle: ×1.5 puan, ekstra enerji kazan ve 🔒 Kilitli Mühürleri parçala!'
            : 'Clear a line containing 4+ matching colors for ×1.5 points, bonus energy, and instant 🔒 Locked Keystone shattering!',
      ),
      (
        '⚒️',
        isTr ? 'Altın Prizma Örsü (3 Tur = 🌈★)' : 'Golden Prism Anvil (3t = 🌈★)',
        isTr
            ? 'Sıkıştığın parçayı sağdaki Örs’e bırak. 3 hamle bekledikten sonra tüm renklerle eşleşen gökkuşağı Joker + ★ Çekirdek olur.'
            : 'Stash any piece in the Anvil slot. After 3 placements it tempers into an Iridescent 🌈 Wildcard + ★ Prism Core!',
      ),
      (
        '★',
        isTr ? '2×2 Kristal Döküm & ★→★ Lazer' : '2×2 Synthesis & ★→★ Lasers',
        isTr
            ? 'Aynı renkten 2×2 kare oluşturduğunda yeni ★ Çekirdek doğar. Hizalanmış ★ çekirdekler patlayınca birbirine lazer sıçratır!'
            : 'Form a 2×2 same-color quad to forge a brand-new ★ Core. Aligned ★ Cores fire chain-reaction optical lasers across the board!',
      ),
      (
        '🎯',
        isTr ? '1.000 Bölüm, 100 Boss & İpucu' : '1,000 Stages, 100 Bosses & Hints',
        isTr
            ? 'İleri bölümlerde hamle bütçeni akıllıca kullan! Takıldığında 💡 İpucu ile en iyi hamleyi gör, %100 Enerji ile 3×3 Nova patlat.'
            : 'Manage your move budget on Master & Boss stages! Tap 💡 Hint for the optimal move or unleash 100% Energy for a 3×3 Nova.',
      ),
    ];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.82,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: palette.ink.withValues(alpha: 0.16)),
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
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.mutedInk.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      isTr
                          ? '✨ Ustalık Rehberi — Nasıl Oynanır?'
                          : '✨ Mastery Guide — How to Play',
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: palette.mutedInk),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final item in items) ...<Widget>[
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: palette.accent.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: palette.prismGold.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          item.$1,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.$2,
                              style: TextStyle(
                                color: palette.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.$3,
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
              ],
              const SizedBox(height: 4),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: palette.accentInk,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  isTr ? 'Anladım, Oynayalım!' : 'Got It, Let’s Play!',
                  style: const TextStyle(
                    fontSize: 13,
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
