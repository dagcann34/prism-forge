/// 12 lavish visual chamber themes, 4 unlockable Laser Beam Styles, and
/// Prism Observatory meta-progression ranks for PRISM FORGE 2.1.
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class OpticalChamberTheme {
  const OpticalChamberTheme({
    required this.index,
    required this.nameTr,
    required this.nameEn,
    required this.backdropAsset,
    required this.bgTop,
    required this.bgMid,
    required this.bgBottom,
    required this.boardSurface,
    required this.boardCenterGlow,
    required this.gridLine,
    required this.accent,
    required this.secondaryAccent,
    required this.cardBg,
  });

  final int index;
  final String nameTr;
  final String nameEn;
  final String backdropAsset;
  final Color bgTop;
  final Color bgMid;
  final Color bgBottom;
  final Color boardSurface;
  final Color boardCenterGlow;
  final Color gridLine;
  final Color accent;
  final Color secondaryAccent;
  final Color cardBg;
}

class LaserBeamStyle {
  const LaserBeamStyle({
    required this.index,
    required this.nameTr,
    required this.nameEn,
    required this.requiredStars,
    required this.outerWidthScale,
    required this.coreTint,
    required this.photonShape,
    required this.swatch,
  });

  final int index;
  final String nameTr;
  final String nameEn;
  final int requiredStars;
  final double outerWidthScale;
  final Color coreTint;
  final String photonShape; // 'orb', 'diamond', 'aurora', 'plasma'
  final Color swatch;
}

class ObservatoryRank {
  const ObservatoryRank({
    required this.titleTr,
    required this.titleEn,
    required this.minStars,
    required this.accent,
  });

  final String titleTr;
  final String titleEn;
  final int minStars;
  final Color accent;
}

class OpticalThemeCatalog {
  const OpticalThemeCatalog._();

  /// 12 distinct, show-stopping optical workbench themes.
  static const List<OpticalChamberTheme> themes = <OpticalChamberTheme>[
    // 0: Cosmic Sapphire
    OpticalChamberTheme(
      index: 0,
      nameTr: 'Kozmik Safir',
      nameEn: 'Cosmic Sapphire',
      backdropAsset: 'assets/themes/realm_0_sapphire.jpg',
      bgTop: Color(0xFF070D24),
      bgMid: Color(0xFF0F1E4D),
      bgBottom: Color(0xFF08122B),
      boardSurface: Color(0xFF09142F),
      boardCenterGlow: Color(0xFF1D4ED8),
      gridLine: Color(0xFF38BDF8),
      accent: Color(0xFF22E8FF),
      secondaryAccent: Color(0xFF818CF8),
      cardBg: Color(0xFF111D40),
    ),
    // 1: Aurora Borealis
    OpticalChamberTheme(
      index: 1,
      nameTr: 'Kutup Işıkları',
      nameEn: 'Aurora Borealis',
      backdropAsset: 'assets/themes/realm_1_aurora.jpg',
      bgTop: Color(0xFF041D1D),
      bgMid: Color(0xFF0A3238),
      bgBottom: Color(0xFF0D1433),
      boardSurface: Color(0xFF072126),
      boardCenterGlow: Color(0xFF0D9488),
      gridLine: Color(0xFF2DD4BF),
      accent: Color(0xFF34F5A4),
      secondaryAccent: Color(0xFFA855F7),
      cardBg: Color(0xFF0C2A31),
    ),
    // 2: Solar Gold Forge
    OpticalChamberTheme(
      index: 2,
      nameTr: 'Altın Güneş Ocağı',
      nameEn: 'Solar Gold Forge',
      backdropAsset: 'assets/themes/realm_2_solar.jpg',
      bgTop: Color(0xFF1F1205),
      bgMid: Color(0xFF3B2108),
      bgBottom: Color(0xFF170D06),
      boardSurface: Color(0xFF221407),
      boardCenterGlow: Color(0xFFD97706),
      gridLine: Color(0xFFFBBF24),
      accent: Color(0xFFFFD84D),
      secondaryAccent: Color(0xFFFF7A1A),
      cardBg: Color(0xFF2D1B0B),
    ),
    // 3: Cyber Magenta
    OpticalChamberTheme(
      index: 3,
      nameTr: 'Siber Eflatun',
      nameEn: 'Cyber Magenta',
      backdropAsset: 'assets/themes/realm_3_quantum.jpg',
      bgTop: Color(0xFF1A0729),
      bgMid: Color(0xFF330F52),
      bgBottom: Color(0xFF110A29),
      boardSurface: Color(0xFF1C0A30),
      boardCenterGlow: Color(0xFFC026D3),
      gridLine: Color(0xFFE879F9),
      accent: Color(0xFFF04BFF),
      secondaryAccent: Color(0xFF22E8FF),
      cardBg: Color(0xFF260F40),
    ),
    // 4: Volcanic Crimson
    OpticalChamberTheme(
      index: 4,
      nameTr: 'Volkanik Kor',
      nameEn: 'Volcanic Ember',
      backdropAsset: 'assets/themes/realm_4_volcanic.jpg',
      bgTop: Color(0xFF24070D),
      bgMid: Color(0xFF470F1B),
      bgBottom: Color(0xFF180812),
      boardSurface: Color(0xFF260A12),
      boardCenterGlow: Color(0xFFE11D48),
      gridLine: Color(0xFFFB7185),
      accent: Color(0xFFFF4D6D),
      secondaryAccent: Color(0xFFFFB703),
      cardBg: Color(0xFF340E18),
    ),
    // 5: Glacial Crystal
    OpticalChamberTheme(
      index: 5,
      nameTr: 'Buzul Kristali',
      nameEn: 'Glacial Crystal',
      backdropAsset: 'assets/themes/realm_0_sapphire.jpg',
      bgTop: Color(0xFF061B2E),
      bgMid: Color(0xFF0D3554),
      bgBottom: Color(0xFF071B2C),
      boardSurface: Color(0xFF08233A),
      boardCenterGlow: Color(0xFF0284C7),
      gridLine: Color(0xFF7DD3FC),
      accent: Color(0xFF7DF9FF),
      secondaryAccent: Color(0xFFE0F2FE),
      cardBg: Color(0xFF0E2C47),
    ),
    // 6: Royal Amethyst
    OpticalChamberTheme(
      index: 6,
      nameTr: 'Kraliyet Ametisti',
      nameEn: 'Royal Amethyst',
      backdropAsset: 'assets/themes/realm_3_quantum.jpg',
      bgTop: Color(0xFF140A33),
      bgMid: Color(0xFF281666),
      bgBottom: Color(0xFF10092B),
      boardSurface: Color(0xFF170D3D),
      boardCenterGlow: Color(0xFF7C3AED),
      gridLine: Color(0xFFA78BFA),
      accent: Color(0xFFC084FC),
      secondaryAccent: Color(0xFFFDE047),
      cardBg: Color(0xFF211354),
    ),
    // 7: Jade Sanctuary
    OpticalChamberTheme(
      index: 7,
      nameTr: 'Yeşim Tapınağı',
      nameEn: 'Jade Sanctuary',
      backdropAsset: 'assets/themes/realm_1_aurora.jpg',
      bgTop: Color(0xFF051C12),
      bgMid: Color(0xFF0B3B24),
      bgBottom: Color(0xFF061A13),
      boardSurface: Color(0xFF072418),
      boardCenterGlow: Color(0xFF10B981),
      gridLine: Color(0xFF34D399),
      accent: Color(0xFF22E58B),
      secondaryAccent: Color(0xFFFACC15),
      cardBg: Color(0xFF0C3020),
    ),
    // 8: Supernova Rose
    OpticalChamberTheme(
      index: 8,
      nameTr: 'Süpernova Gülü',
      nameEn: 'Supernova Rose',
      backdropAsset: 'assets/themes/realm_4_volcanic.jpg',
      bgTop: Color(0xFF260921),
      bgMid: Color(0xFF4C1442),
      bgBottom: Color(0xFF1B0A24),
      boardSurface: Color(0xFF2A0C26),
      boardCenterGlow: Color(0xFFEC4899),
      gridLine: Color(0xFFF472B6),
      accent: Color(0xFFFF6EC7),
      secondaryAccent: Color(0xFF38BDF8),
      cardBg: Color(0xFF381033),
    ),
    // 9: Desert Mirage
    OpticalChamberTheme(
      index: 9,
      nameTr: 'Çöl Serabı',
      nameEn: 'Desert Mirage',
      backdropAsset: 'assets/themes/realm_2_solar.jpg',
      bgTop: Color(0xFF21110A),
      bgMid: Color(0xFF452414),
      bgBottom: Color(0xFF1A0F14),
      boardSurface: Color(0xFF29160E),
      boardCenterGlow: Color(0xFFEA580C),
      gridLine: Color(0xFFFB923C),
      accent: Color(0xFFFFA94D),
      secondaryAccent: Color(0xFF38BDF8),
      cardBg: Color(0xFF361D12),
    ),
    // 10: Bioluminescent Abyss
    OpticalChamberTheme(
      index: 10,
      nameTr: 'Derin Biyolüminesans',
      nameEn: 'Bioluminescent Abyss',
      backdropAsset: 'assets/themes/realm_5_celestial.jpg',
      bgTop: Color(0xFF031426),
      bgMid: Color(0xFF06294A),
      bgBottom: Color(0xFF051829),
      boardSurface: Color(0xFF051C33),
      boardCenterGlow: Color(0xFF06B6D4),
      gridLine: Color(0xFF22D3EE),
      accent: Color(0xFF00F5D4),
      secondaryAccent: Color(0xFF818CF8),
      cardBg: Color(0xFF082440),
    ),
    // 11: Celestial Prism Cathedral
    OpticalChamberTheme(
      index: 11,
      nameTr: 'Göksel Prizma Katedrali',
      nameEn: 'Celestial Prism',
      backdropAsset: 'assets/themes/realm_5_celestial.jpg',
      bgTop: Color(0xFF100E2E),
      bgMid: Color(0xFF221D5C),
      bgBottom: Color(0xFF0B1C3D),
      boardSurface: Color(0xFF141338),
      boardCenterGlow: Color(0xFF6366F1),
      gridLine: Color(0xFFC4B5FD),
      accent: Color(0xFFFFFFFF),
      secondaryAccent: Color(0xFF22E8FF),
      cardBg: Color(0xFF1C1A4D),
    ),
  ];

  static OpticalChamberTheme forIndex(int index) =>
      themes[index.abs() % themes.length];

  /// 4 Unlockable Laser Beam Styles rewarded by Observatory Stars.
  static const List<LaserBeamStyle> laserStyles = <LaserBeamStyle>[
    LaserBeamStyle(
      index: 0,
      nameTr: 'Klasik Neon',
      nameEn: 'Classic Neon',
      requiredStars: 0,
      outerWidthScale: 1.0,
      coreTint: Colors.white,
      photonShape: 'orb',
      swatch: Color(0xFF22E8FF),
    ),
    LaserBeamStyle(
      index: 1,
      nameTr: 'Altın Simya',
      nameEn: 'Golden Alchemy',
      requiredStars: 15,
      outerWidthScale: 1.18,
      coreTint: Color(0xFFFFF7CC),
      photonShape: 'diamond',
      swatch: Color(0xFFFFD84D),
    ),
    LaserBeamStyle(
      index: 2,
      nameTr: 'Kutup Işıkları',
      nameEn: 'Aurora Veil',
      requiredStars: 45,
      outerWidthScale: 1.28,
      coreTint: Color(0xFFD6FFF6),
      photonShape: 'aurora',
      swatch: Color(0xFF34F5A4),
    ),
    LaserBeamStyle(
      index: 3,
      nameTr: 'Kuantum Plazma',
      nameEn: 'Quantum Plasma',
      requiredStars: 90,
      outerWidthScale: 1.36,
      coreTint: Color(0xFFF5D0FE),
      photonShape: 'plasma',
      swatch: Color(0xFFF04BFF),
    ),
  ];

  static const List<ObservatoryRank> ranks = <ObservatoryRank>[
    ObservatoryRank(
      titleTr: 'Işık Çırağı',
      titleEn: 'Light Apprentice',
      minStars: 0,
      accent: Color(0xFF38BDF8),
    ),
    ObservatoryRank(
      titleTr: 'Optik Teknisyen',
      titleEn: 'Optics Technician',
      minStars: 30,
      accent: Color(0xFF34F5A4),
    ),
    ObservatoryRank(
      titleTr: 'Prizma Mimarı',
      titleEn: 'Prism Architect',
      minStars: 90,
      accent: Color(0xFFFFD84D),
    ),
    ObservatoryRank(
      titleTr: 'Kuantum Mühendisi',
      titleEn: 'Quantum Engineer',
      minStars: 180,
      accent: Color(0xFFF04BFF),
    ),
    ObservatoryRank(
      titleTr: 'Büyük Işık Ustası',
      titleEn: 'Grand Light Master',
      minStars: 280,
      accent: Color(0xFFFFFFFF),
    ),
  ];

  static ObservatoryRank rankForStars(int stars) {
    var current = ranks.first;
    for (final r in ranks) {
      if (stars >= r.minStars) current = r;
    }
    return current;
  }
}
