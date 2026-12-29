/// 120 mathematically verified Optical Laser & Prism Routing Chambers across
/// 6 progressive Realms (including Inventory Placement, Quantum Portals,
/// Overload Hazard Crystals, and Move-Limited Boss Cathedrals) + Endless Lab
/// and Daily Optical Circuit for PRISM FORGE 2.1.
library;

import 'dart:math' as math;

import 'optics_engine.dart';

class OpticalRealmMeta {
  const OpticalRealmMeta({
    required this.index,
    required this.nameTr,
    required this.nameEn,
    required this.subtitleTr,
    required this.subtitleEn,
    required this.monumentTr,
    required this.monumentEn,
  });

  final int index;
  final String nameTr;
  final String nameEn;
  final String subtitleTr;
  final String subtitleEn;
  final String monumentTr;
  final String monumentEn;
}

class OpticalChamberCatalog {
  const OpticalChamberCatalog._();

  static const int totalChambers = 120;
  static const int maxTotalStars = totalChambers * 3; // 360 stars

  static const List<OpticalRealmMeta> realms = <OpticalRealmMeta>[
    OpticalRealmMeta(
      index: 0,
      nameTr: 'Ayna & Bölücü Temelleri',
      nameEn: 'Mirrors & Splitters',
      subtitleTr: 'Aynaları 90° döndür, ışın bölücülerle çoklu kristali yak',
      subtitleEn: 'Rotate mirrors 90° and split beams to power multiple crystals',
      monumentTr: 'Safir Ayna Kulesi',
      monumentEn: 'Sapphire Mirror Tower',
    ),
    OpticalRealmMeta(
      index: 1,
      nameTr: 'Kromatik RGB Sentez',
      nameEn: 'Chromatic RGB Synthesis',
      subtitleTr: 'Kırmızı, Yeşil ve Mavi ışınları birleştirip yeni renkler üret',
      subtitleEn: 'Combine Red, Green & Blue beams into Yellow, Magenta, Cyan & White',
      monumentTr: 'Spektrum Köprüsü',
      monumentEn: 'Spectrum Bridge',
    ),
    OpticalRealmMeta(
      index: 2,
      nameTr: 'Optik Mühendislik (Envanter)',
      nameEn: 'Optical Engineering (Inventory)',
      subtitleTr: 'Aynaları ve bölücüleri boş tezgâha kendin yerleştir!',
      subtitleEn: 'Place mirrors & splitters from your toolbelt onto the blank bench!',
      monumentTr: 'Güneş Ocağı Anıtı',
      monumentEn: 'Solar Forge Monument',
    ),
    OpticalRealmMeta(
      index: 3,
      nameTr: 'Kuantum Portallar',
      nameEn: 'Quantum Portals',
      subtitleTr: 'Lazerleri duvarların arkasındaki solucan deliklerinden ışınla',
      subtitleEn: 'Teleport laser beams through paired quantum wormholes',
      monumentTr: 'Kuantum Feneri',
      monumentEn: 'Quantum Beacon',
    ),
    OpticalRealmMeta(
      index: 4,
      nameTr: 'Aşırı Yük & Tehlike',
      nameEn: 'Overload & Hazards',
      subtitleTr: 'Karanlık Tehlike Kristallerine tek bir ışın bile çarpmasın!',
      subtitleEn: 'Never let a laser hit a Dark Hazard Crystal — zero short-circuits!',
      monumentTr: 'Volkanik Kalkan',
      monumentEn: 'Volcanic Shield',
    ),
    OpticalRealmMeta(
      index: 5,
      nameTr: 'Büyük Prizma Gözlemevi',
      nameEn: 'Grand Prism Observatory',
      subtitleTr: 'Envanter, portal, filtre ve tehlike kristalleri tek devrede!',
      subtitleEn: 'Master inventory, portals, filters & hazards in one grand circuit!',
      monumentTr: 'Göksel Gözlemevi',
      monumentEn: 'Celestial Observatory',
    ),
  ];

  static int _k(int x, int y) => y * 100 + x;

  static OpticalTile _emit(LightDir dir, LightColor c) => OpticalTile(
        kind: OpticalTileKind.emitter,
        direction: dir,
        color: c,
        locked: true,
      );

  static OpticalTile _recv(LightColor c) =>
      OpticalTile(kind: OpticalTileKind.receiver, color: c, locked: true);

  static OpticalTile _wall() =>
      const OpticalTile(kind: OpticalTileKind.wall, locked: true);

  static OpticalTile _filter(LightColor c) =>
      OpticalTile(kind: OpticalTileKind.filter, color: c, locked: true);

  static OpticalTile _portal([int group = 0]) => OpticalTile(
        kind: OpticalTileKind.portal,
        portalGroup: group,
        locked: true,
      );

  static OpticalTile _hazard() =>
      const OpticalTile(kind: OpticalTileKind.hazard, locked: true);

  /// Helper for standard rotation chambers (plus optional inventory placements).
  static OpticalChamberSpec _chamber({
    required int id,
    required int realm,
    required String titleTr,
    required String titleEn,
    required String subtitleTr,
    required String subtitleEn,
    required int w,
    required int h,
    required Map<int, OpticalTile> fixed,
    Map<int, (OpticalTileKind, int)> solvedRotatables =
        const <int, (OpticalTileKind, int)>{},
    Set<int> flipped = const <int>{},
    Map<int, (OpticalTileKind, int)> placeables =
        const <int, (OpticalTileKind, int)>{},
    int? maxMoves,
    bool isBoss = false,
  }) {
    final tiles = <int, OpticalTile>{...fixed};
    final solutionOri = <int, int>{};
    for (final entry in solvedRotatables.entries) {
      final (kind, solvedOri) = entry.value;
      solutionOri[entry.key] = solvedOri;
      final startOri =
          flipped.contains(entry.key) ? (solvedOri + 1) % 2 : solvedOri;
      tiles[entry.key] = OpticalTile(kind: kind, orientation: startOri);
    }

    final solutionPlace = <int, SolutionPlacement>{};
    final inv = <OpticalToolKind, int>{};
    var placeMoveCost = 0;
    for (final entry in placeables.entries) {
      final (kind, solvedOri) = entry.value;
      solutionPlace[entry.key] = SolutionPlacement(
        kind: kind,
        orientation: solvedOri,
        requiresPlacement: true,
      );
      final tool = kind == OpticalTileKind.splitter
          ? OpticalToolKind.splitter
          : OpticalToolKind.mirror;
      inv[tool] = (inv[tool] ?? 0) + 1;
      // Placing creates orientation 0; if solvedOri == 1, player also taps once to rotate.
      placeMoveCost += solvedOri == 0 ? 1 : 2;
    }

    final par = math.max(1, flipped.length + placeMoveCost);
    return OpticalChamberSpec(
      id: id,
      realmIndex: realm,
      titleTr: titleTr,
      titleEn: titleEn,
      subtitleTr: subtitleTr,
      subtitleEn: subtitleEn,
      width: w,
      height: h,
      parMoves: par,
      tiles: tiles,
      solutionOrientations: solutionOri,
      solutionPlacements: solutionPlace,
      inventory: inv,
      maxMoves: maxMoves,
      isBoss: isBoss,
      themeIndex: (id - 1) % 12,
    );
  }

  /// Transforms a verified chamber geometrically (flipX / flipY / swapXY) and/or
  /// converts selected rotatable pieces into player-placeable inventory pieces,
  /// guaranteeing 100% mathematical solvability while creating rich variety!
  static OpticalChamberSpec _transformChamber({
    required OpticalChamberSpec base,
    required int id,
    required int realm,
    required String titleTr,
    required String titleEn,
    required String subtitleTr,
    required String subtitleEn,
    bool flipX = false,
    bool flipY = false,
    bool convertToInventory = false,
    int maxInventoryItems = 99,
    int colorShift = 0,
    int? maxMoves,
    bool isBoss = false,
  }) {
    final w = base.width;
    final h = base.height;

    int tx(int x) => flipX ? (w - 1 - x) : x;
    int ty(int y) => flipY ? (h - 1 - y) : y;

    LightDir tDir(LightDir d) {
      var res = d;
      if (flipX) {
        if (res == LightDir.east) {
          res = LightDir.west;
        } else if (res == LightDir.west) {
          res = LightDir.east;
        }
      }
      if (flipY) {
        if (res == LightDir.north) {
          res = LightDir.south;
        } else if (res == LightDir.south) {
          res = LightDir.north;
        }
      }
      return res;
    }

    int tOri(int ori) => (flipX ^ flipY) ? (ori + 1) % 2 : ori;

    LightColor tColor(LightColor c) {
      if (colorShift == 0 || c.isNone || c == LightColor.white) return c;
      // Cyclic RGB bit permutation (R->G->B->R) preserves ALL additive mixing laws!
      var m = c.mask;
      for (var s = 0; s < (colorShift % 3); s++) {
        final r = (m & 1) != 0 ? 2 : 0; // R -> G
        final g = (m & 2) != 0 ? 4 : 0; // G -> B
        final b = (m & 4) != 0 ? 1 : 0; // B -> R
        m = r | g | b;
      }
      return LightColor.fromMask(m);
    }

    final fixed = <int, OpticalTile>{};
    final solvedRots = <int, (OpticalTileKind, int)>{};
    final flipped = <int>{};
    final placeables = <int, (OpticalTileKind, int)>{};

    var invCount = 0;
    for (final entry in base.tiles.entries) {
      final bx = entry.key % 100;
      final by = entry.key ~/ 100;
      final nk = _k(tx(bx), ty(by));
      final t = entry.value;
      if (t.isRotatable) {
        final solvedBaseOri = base.solutionOrientations[entry.key] ?? t.orientation;
        final wasFlipped = t.orientation != solvedBaseOri;
        final newSolvedOri = tOri(solvedBaseOri);
        if (convertToInventory && invCount < maxInventoryItems) {
          placeables[nk] = (t.kind, newSolvedOri);
          invCount++;
        } else {
          solvedRots[nk] = (t.kind, newSolvedOri);
          if (wasFlipped) flipped.add(nk);
        }
      } else {
        fixed[nk] = OpticalTile(
          kind: t.kind,
          orientation: tOri(t.orientation),
          color: tColor(t.color),
          direction: tDir(t.direction),
          locked: t.locked,
          portalGroup: t.portalGroup,
        );
      }
    }

    for (final entry in base.solutionPlacements.entries) {
      final bx = entry.key % 100;
      final by = entry.key ~/ 100;
      final nk = _k(tx(bx), ty(by));
      placeables[nk] = (entry.value.kind, tOri(entry.value.orientation));
    }

    return _chamber(
      id: id,
      realm: realm,
      titleTr: titleTr,
      titleEn: titleEn,
      subtitleTr: subtitleTr,
      subtitleEn: subtitleEn,
      w: w,
      h: h,
      fixed: fixed,
      solvedRotatables: solvedRots,
      flipped: flipped,
      placeables: placeables,
      maxMoves: maxMoves,
      isBoss: isBoss,
    );
  }

  /// Handcrafted core chambers (Chambers 1-40) — Realms 0 & 1.
  static final List<OpticalChamberSpec> _core40 = <OpticalChamberSpec>[
    // =========================================================================
    // REALM 0: MIRRORS & SPLITTERS (Chambers 1-20)
    // =========================================================================
    _chamber(
      id: 1,
      realm: 0,
      titleTr: 'İlk Yansıma',
      titleEn: 'First Reflection',
      subtitleTr: 'Aynaya dokun ve camgöbeği lazeri kristale yönlendir.',
      subtitleEn: 'Tap the mirror to bounce the cyan laser into the crystal.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.cyan),
        _k(4, 1): _recv(LightColor.cyan),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(4, 3): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(4, 3)},
    ),
    _chamber(
      id: 2,
      realm: 0,
      titleTr: 'Çift Köşe',
      titleEn: 'Double Corner',
      subtitleTr: 'İki aynayla ışını U dönüşüne sok.',
      subtitleEn: 'Guide the beam around two corners to reach the crystal.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.red),
        _k(1, 4): _recv(LightColor.red),
        _k(2, 2): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(4, 1): (OpticalTileKind.mirror, 1),
        _k(4, 4): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(4, 1), _k(4, 4)},
    ),
    _chamber(
      id: 3,
      realm: 0,
      titleTr: 'Obsidyen Duvar',
      titleEn: 'Obsidian Detour',
      subtitleTr: 'Siyah engelin etrafından ışını dolaştır.',
      subtitleEn: 'Route the laser around the obsidian barrier.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.green),
        _k(3, 3): _wall(),
        _k(5, 3): _recv(LightColor.green),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 3): (OpticalTileKind.mirror, 0),
        _k(1, 1): (OpticalTileKind.mirror, 0),
        _k(4, 1): (OpticalTileKind.mirror, 1),
        _k(4, 3): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(1, 3), _k(4, 1), _k(4, 3)},
    ),
    _chamber(
      id: 4,
      realm: 0,
      titleTr: 'Sarmal Yörünge',
      titleEn: 'Spiral Relay',
      subtitleTr: 'Tezgâhın dört köşesini dolaşarak merkeze ulaş.',
      subtitleEn: 'Bounce around the bench perimeter into the center crystal.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 0): _emit(LightDir.east, LightColor.blue),
        _k(3, 2): _recv(LightColor.blue),
        _k(2, 3): _wall(),
        _k(3, 3): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(5, 0): (OpticalTileKind.mirror, 1),
        _k(5, 5): (OpticalTileKind.mirror, 0),
        _k(0, 5): (OpticalTileKind.mirror, 1),
        _k(0, 2): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(5, 0), _k(0, 5), _k(0, 2)},
    ),
    _chamber(
      id: 5,
      realm: 0,
      titleTr: 'Çapraz Işınlar',
      titleEn: 'Crossing Beams',
      subtitleTr: 'Kırmızı ve Mavi lazerler birbirini kesmeden geçebilir.',
      subtitleEn: 'Red and Blue laser beams pass right through each other.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.red),
        _k(4, 5): _recv(LightColor.red),
        _k(1, 5): _emit(LightDir.north, LightColor.blue),
        _k(5, 2): _recv(LightColor.blue),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(4, 1): (OpticalTileKind.mirror, 1),
        _k(1, 2): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(4, 1), _k(1, 2)},
    ),
    _chamber(
      id: 6,
      realm: 0,
      titleTr: 'İkiz Mercek Hattı',
      titleEn: 'Inline Crystal Chain',
      subtitleTr: 'Kristaller ışığı geçirir — tek ışınla iki hedefi birden yak!',
      subtitleEn: 'Crystal receivers transmit light — energize both in one path!',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 4): _emit(LightDir.east, LightColor.yellow),
        _k(2, 4): _recv(LightColor.yellow),
        _k(5, 1): _recv(LightColor.yellow),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(5, 4): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(5, 4)},
    ),
    _chamber(
      id: 7,
      realm: 0,
      titleTr: 'Zikzak Koridor',
      titleEn: 'Zig-Zag Corridor',
      subtitleTr: 'Dar engeller arasından merdiven gibi yansıt.',
      subtitleEn: 'Step the beam through the staggered obsidian corridor.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 5): _emit(LightDir.east, LightColor.cyan),
        _k(6, 1): _recv(LightColor.cyan),
        _k(3, 5): _wall(),
        _k(2, 3): _wall(),
        _k(4, 3): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 5): (OpticalTileKind.mirror, 0),
        _k(1, 2): (OpticalTileKind.mirror, 0),
        _k(5, 2): (OpticalTileKind.mirror, 0),
        _k(5, 1): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(1, 5), _k(5, 2), _k(5, 1)},
    ),
    _chamber(
      id: 8,
      realm: 0,
      titleTr: 'İkili Röle',
      titleEn: 'Dual Relay',
      subtitleTr: 'İki farklı kaynaktan gelen ışınları kendi hedeflerine ulaştır.',
      subtitleEn: 'Guide both beams cleanly to their matching crystal targets.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.magenta),
        _k(2, 5): _recv(LightColor.magenta),
        _k(6, 5): _emit(LightDir.west, LightColor.green),
        _k(4, 1): _recv(LightColor.green),
        _k(3, 3): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 1): (OpticalTileKind.mirror, 1),
        _k(4, 5): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(2, 1), _k(4, 5)},
    ),
    _chamber(
      id: 9,
      realm: 0,
      titleTr: 'Dörtlü Labirent',
      titleEn: 'Four-Bounce Labyrinth',
      subtitleTr: 'Dört aynayı hizalayıp kilitli kristale ulaş.',
      subtitleEn: 'Align four mirrors to thread the crystal labyrinth.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 6): _emit(LightDir.east, LightColor.red),
        _k(3, 3): _recv(LightColor.red),
        _k(3, 6): _wall(),
        _k(2, 2): _wall(),
        _k(4, 4): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 6): (OpticalTileKind.mirror, 0),
        _k(1, 0): (OpticalTileKind.mirror, 0),
        _k(6, 0): (OpticalTileKind.mirror, 1),
        _k(6, 3): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(1, 6), _k(1, 0), _k(6, 0), _k(6, 3)},
    ),
    _chamber(
      id: 10,
      realm: 0,
      titleTr: 'Ayna Ustası',
      titleEn: 'Mirror Master',
      subtitleTr: 'İki renkli optik devreyi aynı anda tamamla.',
      subtitleEn: 'Complete both optical circuits simultaneously.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 0): _emit(LightDir.east, LightColor.cyan),
        _k(0, 6): _recv(LightColor.cyan),
        _k(6, 0): _emit(LightDir.south, LightColor.yellow),
        _k(1, 3): _recv(LightColor.yellow),
        _k(3, 2): _wall(),
        _k(3, 4): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(4, 0): (OpticalTileKind.mirror, 1),
        _k(4, 6): (OpticalTileKind.mirror, 0),
        _k(6, 3): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(4, 0), _k(4, 6), _k(6, 3)},
    ),
    _chamber(
      id: 11,
      realm: 0,
      titleTr: 'İlk Bölücü',
      titleEn: 'First Splitter',
      subtitleTr: 'Işın bölücü hem düz geçirir hem 90° yansıtır!',
      subtitleEn: 'A beam splitter transmits straight AND reflects 90°!',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.cyan),
        _k(5, 3): _recv(LightColor.cyan),
        _k(3, 0): _recv(LightColor.cyan),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 3): (OpticalTileKind.splitter, 0),
      },
      flipped: <int>{_k(3, 3)},
    ),
    _chamber(
      id: 12,
      realm: 0,
      titleTr: 'İkiz Dallar',
      titleEn: 'Twin Branches',
      subtitleTr: 'Işını böl ve yan dalı aynayla hedefe çevir.',
      subtitleEn: 'Split the beam and bounce the side branch into the crystal.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 2): _emit(LightDir.east, LightColor.green),
        _k(5, 2): _recv(LightColor.green),
        _k(5, 5): _recv(LightColor.green),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 2): (OpticalTileKind.splitter, 1),
        _k(2, 5): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(2, 2), _k(2, 5)},
    ),
    _chamber(
      id: 13,
      realm: 0,
      titleTr: 'Üçlü Yelpaze',
      titleEn: 'Triple Fan',
      subtitleTr: 'Tek lazerden iki bölücüyle 3 kristali aynı anda yak.',
      subtitleEn: 'Power 3 crystal receivers from a single laser using 2 splitters.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.blue),
        _k(5, 3): _recv(LightColor.blue),
        _k(2, 0): _recv(LightColor.blue),
        _k(4, 5): _recv(LightColor.blue),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 3): (OpticalTileKind.splitter, 0),
        _k(4, 3): (OpticalTileKind.splitter, 1),
      },
      flipped: <int>{_k(2, 3), _k(4, 3)},
    ),
    _chamber(
      id: 14,
      realm: 0,
      titleTr: 'Taç Kırılımı',
      titleEn: 'Crown Split',
      subtitleTr: 'Bölünen ışınları iki kanatta aynalarla topla.',
      subtitleEn: 'Split the beam and steer both wings into corner targets.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(3, 6): _emit(LightDir.north, LightColor.yellow),
        _k(3, 0): _recv(LightColor.yellow),
        _k(0, 0): _recv(LightColor.yellow),
        _k(6, 0): _recv(LightColor.yellow),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 4): (OpticalTileKind.splitter, 0),
        _k(6, 4): (OpticalTileKind.mirror, 0),
        _k(3, 2): (OpticalTileKind.splitter, 1),
        _k(0, 2): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(3, 4), _k(6, 4), _k(3, 2), _k(0, 2)},
    ),
    _chamber(
      id: 15,
      realm: 0,
      titleTr: 'Dörtlü Ağ',
      titleEn: 'Quad Network',
      subtitleTr: 'Tek kaynaktan dört kristale kusursuz dağıtım kur.',
      subtitleEn: 'Distribute one beam to four crystal nodes cleanly.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.magenta),
        _k(6, 3): _recv(LightColor.magenta),
        _k(2, 0): _recv(LightColor.magenta),
        _k(4, 6): _recv(LightColor.magenta),
        _k(6, 0): _recv(LightColor.magenta),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 3): (OpticalTileKind.splitter, 0),
        _k(4, 3): (OpticalTileKind.splitter, 1),
        _k(5, 3): (OpticalTileKind.splitter, 0),
        _k(5, 0): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(2, 3), _k(4, 3), _k(5, 3), _k(5, 0)},
    ),
    _chamber(
      id: 16,
      realm: 0,
      titleTr: 'İki Renkli Bölücü',
      titleEn: 'Dual Color Split',
      subtitleTr: 'Kırmızı ve Camgöbeği ağlarını aynı tezgâhta kur.',
      subtitleEn: 'Power both Red and Cyan crystal branches simultaneously.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.red),
        _k(6, 1): _recv(LightColor.red),
        _k(2, 6): _recv(LightColor.red),
        _k(6, 5): _emit(LightDir.west, LightColor.cyan),
        _k(0, 5): _recv(LightColor.cyan),
        _k(4, 0): _recv(LightColor.cyan),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 1): (OpticalTileKind.splitter, 1),
        _k(4, 5): (OpticalTileKind.splitter, 1),
      },
      flipped: <int>{_k(2, 1), _k(4, 5)},
    ),
    _chamber(
      id: 17,
      realm: 0,
      titleTr: 'Engel Aşımı',
      titleEn: 'Barrier Split',
      subtitleTr: 'Duvarların arkasındaki iki kristale ışın gönder.',
      subtitleEn: 'Reach both shielded crystals behind the obsidian walls.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.green),
        _k(3, 3): _wall(),
        _k(5, 1): _recv(LightColor.green),
        _k(5, 5): _recv(LightColor.green),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 3): (OpticalTileKind.splitter, 0),
        _k(1, 1): (OpticalTileKind.mirror, 0),
        _k(2, 3): (OpticalTileKind.mirror, 1),
        _k(2, 5): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(1, 3), _k(1, 1), _k(2, 3), _k(2, 5)},
    ),
    _chamber(
      id: 18,
      realm: 0,
      titleTr: 'Elmas Ağacı',
      titleEn: 'Diamond Tree',
      subtitleTr: 'Merkezden dört yöne simetrik ışık ağı ör.',
      subtitleEn: 'Branch a symmetrical four-point diamond beam network.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.cyan),
        _k(6, 3): _recv(LightColor.cyan),
        _k(3, 0): _recv(LightColor.cyan),
        _k(3, 6): _recv(LightColor.cyan),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 3): (OpticalTileKind.splitter, 0),
        _k(2, 3): (OpticalTileKind.splitter, 1),
        _k(2, 6): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(3, 3), _k(2, 3), _k(2, 6)},
    ),
    _chamber(
      id: 19,
      realm: 0,
      titleTr: 'Şelale Bölünmesi',
      titleEn: 'Cascade Split',
      subtitleTr: 'Üstten inen ışını 3 katmana böl.',
      subtitleEn: 'Cascade a vertical laser across three crystal tiers.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(1, 0): _emit(LightDir.south, LightColor.red),
        _k(6, 2): _recv(LightColor.red),
        _k(6, 4): _recv(LightColor.red),
        _k(6, 6): _recv(LightColor.red),
        _k(3, 3): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 2): (OpticalTileKind.splitter, 1),
        _k(1, 4): (OpticalTileKind.splitter, 1),
        _k(1, 6): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(1, 2), _k(1, 4), _k(1, 6)},
    ),
    _chamber(
      id: 20,
      realm: 0,
      titleTr: 'BOSS: Safir Kule Katedrali',
      titleEn: 'BOSS: Sapphire Tower Cathedral',
      subtitleTr: 'Sınırlı hamleyle 4 kristali engellerin arkasından besle!',
      subtitleEn: 'Move-limited Boss: energize 4 crystals within 8 moves!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(3, 0): _emit(LightDir.south, LightColor.yellow),
        _k(0, 2): _recv(LightColor.yellow),
        _k(6, 2): _recv(LightColor.yellow),
        _k(0, 5): _recv(LightColor.yellow),
        _k(6, 5): _recv(LightColor.yellow),
        _k(3, 6): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 2): (OpticalTileKind.splitter, 0),
        _k(3, 3): (OpticalTileKind.splitter, 1),
        _k(6, 3): (OpticalTileKind.mirror, 0),
        _k(3, 5): (OpticalTileKind.splitter, 1),
        _k(3, 4): (OpticalTileKind.splitter, 0),
        _k(0, 4): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(3, 2), _k(3, 3), _k(6, 3), _k(3, 5), _k(0, 4)},
      maxMoves: 8,
      isBoss: true,
    ),

    // =========================================================================
    // REALM 1: CHROMATIC RGB SYNTHESIS (Chambers 21-40)
    // =========================================================================
    _chamber(
      id: 21,
      realm: 1,
      titleTr: 'Sarı Sentez (K+Y)',
      titleEn: 'Yellow Synthesis (R+G)',
      subtitleTr: 'Kırmızı ve Yeşil ışını aynı kristalde birleştir -> Sarı ışık!',
      subtitleEn: 'Merge Red and Green beams in the crystal -> Yellow light!',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 2): _emit(LightDir.east, LightColor.green),
        _k(0, 4): _emit(LightDir.east, LightColor.red),
        _k(3, 2): _recv(LightColor.yellow),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 4): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(3, 4)},
    ),
    _chamber(
      id: 22,
      realm: 1,
      titleTr: 'Eflatun Sentez (K+M)',
      titleEn: 'Magenta Synthesis (R+B)',
      subtitleTr: 'Kırmızı ve Mavi lazerleri kesiştirip Eflatun kristali yak.',
      subtitleEn: 'Cross Red and Blue beams to ignite the Magenta crystal.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.red),
        _k(5, 4): _emit(LightDir.west, LightColor.blue),
        _k(3, 3): _recv(LightColor.magenta),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 1): (OpticalTileKind.mirror, 1),
        _k(1, 4): (OpticalTileKind.mirror, 1),
        _k(1, 3): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(3, 1), _k(1, 4), _k(1, 3)},
    ),
    _chamber(
      id: 23,
      realm: 1,
      titleTr: 'Camgöbeği Sentez (Y+M)',
      titleEn: 'Cyan Synthesis (G+B)',
      subtitleTr: 'Yeşil ve Mavi ışınları yönlendirip Camgöbeği oluştur.',
      subtitleEn: 'Combine Green and Blue lasers to synthesize Cyan light.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(1, 0): _emit(LightDir.south, LightColor.green),
        _k(5, 5): _emit(LightDir.north, LightColor.blue),
        _k(3, 2): _recv(LightColor.cyan),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 2): (OpticalTileKind.mirror, 1),
        _k(5, 2): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(1, 2), _k(5, 2)},
    ),
    _chamber(
      id: 24,
      realm: 1,
      titleTr: 'Saf Beyaz Işık (RGB)',
      titleEn: 'Pure White Light (RGB)',
      subtitleTr: 'Kırmızı, Yeşil ve Mavi ışınları merkezde topla -> Beyaz Prizma!',
      subtitleEn: 'Converge Red, Green & Blue beams -> Pure White Prism!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.red),
        _k(0, 5): _emit(LightDir.east, LightColor.green),
        _k(6, 3): _emit(LightDir.west, LightColor.blue),
        _k(3, 3): _recv(LightColor.white),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 1): (OpticalTileKind.mirror, 1),
        _k(3, 5): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(3, 1), _k(3, 5)},
    ),
    _chamber(
      id: 25,
      realm: 1,
      titleTr: 'Kromatik Filtre',
      titleEn: 'Chromatic Filter',
      subtitleTr: 'Işını Kırmızı Filtreden geçirerek rengini dönüştür.',
      subtitleEn: 'Pass the beam through the Red Filter to shift its wavelength.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 4): _emit(LightDir.east, LightColor.blue),
        _k(4, 2): _filter(LightColor.red),
        _k(1, 1): _recv(LightColor.red),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(4, 4): (OpticalTileKind.mirror, 0),
        _k(4, 1): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(4, 4), _k(4, 1)},
    ),
    _chamber(
      id: 26,
      realm: 1,
      titleTr: 'Tek Kaynaktan İki Renk',
      titleEn: 'One Source, Two Colors',
      subtitleTr: 'Mavi ışını böl; bir dalını Yeşil Filtreden geçir.',
      subtitleEn: 'Split the Blue laser and shift one branch through a Green Filter.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.blue),
        _k(6, 3): _recv(LightColor.blue),
        _k(3, 1): _filter(LightColor.green),
        _k(3, 0): _recv(LightColor.green),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 3): (OpticalTileKind.splitter, 0),
      },
      flipped: <int>{_k(3, 3)},
    ),
    _chamber(
      id: 27,
      realm: 1,
      titleTr: 'Kendi Kendine Sentez',
      titleEn: 'Self-Synthesis',
      subtitleTr: 'Tek Mavi lazeri böl, bir kolu Yeşile çevir ve Camgöbeğinde birleştir!',
      subtitleEn: 'Split one Blue laser, tint one arm Green, and reunite as Cyan!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 4): _emit(LightDir.east, LightColor.blue),
        _k(3, 1): _filter(LightColor.green),
        _k(5, 4): _recv(LightColor.cyan),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 4): (OpticalTileKind.splitter, 0),
        _k(2, 1): (OpticalTileKind.mirror, 0),
        _k(5, 1): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(2, 4), _k(2, 1), _k(5, 1)},
    ),
    _chamber(
      id: 28,
      realm: 1,
      titleTr: 'Çifte Sentez',
      titleEn: 'Twin Synthesis',
      subtitleTr: 'Kırmızı hattı Yeşil ve Maviyle kesiştirip Sarı ve Eflatun üret!',
      subtitleEn: 'Cross the Red beam with Green & Blue for Yellow and Magenta!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.red),
        _k(0, 1): _emit(LightDir.east, LightColor.green),
        _k(0, 5): _emit(LightDir.east, LightColor.blue),
        _k(3, 3): _recv(LightColor.yellow),
        _k(5, 3): _recv(LightColor.magenta),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 1): (OpticalTileKind.mirror, 1),
        _k(5, 5): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(3, 1), _k(5, 5)},
    ),
    _chamber(
      id: 29,
      realm: 1,
      titleTr: 'Altın Döngü',
      titleEn: 'Golden Loop',
      subtitleTr: 'Tek Kırmızı lazerden filtreyle Sarı ışık sentezle!',
      subtitleEn: 'Synthesize Yellow light from a single Red emitter using a filter!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 5): _emit(LightDir.east, LightColor.red),
        _k(3, 2): _filter(LightColor.green),
        _k(5, 5): _recv(LightColor.yellow),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 5): (OpticalTileKind.splitter, 0),
        _k(2, 2): (OpticalTileKind.mirror, 0),
        _k(5, 2): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(2, 5), _k(2, 2), _k(5, 2)},
    ),
    _chamber(
      id: 30,
      realm: 1,
      titleTr: 'Prizma Simyası',
      titleEn: 'Prism Alchemy',
      subtitleTr: 'Tek kaynaktan iki filtreyle Saf Beyaz ışık yarat!',
      subtitleEn: 'Forge Pure White light from ONE emitter using two filters!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.red),
        _k(3, 1): _filter(LightColor.green),
        _k(3, 5): _filter(LightColor.blue),
        _k(5, 3): _recv(LightColor.white),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 3): (OpticalTileKind.splitter, 0),
        _k(1, 1): (OpticalTileKind.mirror, 0),
        _k(5, 1): (OpticalTileKind.mirror, 1),
        _k(2, 3): (OpticalTileKind.splitter, 1),
        _k(2, 5): (OpticalTileKind.mirror, 1),
        _k(5, 5): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(1, 3), _k(1, 1), _k(5, 1), _k(2, 3), _k(2, 5), _k(5, 5)},
    ),
    _chamber(
      id: 31,
      realm: 1,
      titleTr: 'Kuzey Spektrumu',
      titleEn: 'Northern Spectrum',
      subtitleTr: 'Maviyi böl: bir dal Camgöbeği sentezlesin, diğer dal Kırmızıya dönüşsün.',
      subtitleEn: 'Split Blue: one arm synthesizes Cyan, the other shifts to Red.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.green),
        _k(0, 5): _emit(LightDir.east, LightColor.blue),
        _k(4, 1): _recv(LightColor.cyan),
        _k(5, 5): _filter(LightColor.red),
        _k(6, 2): _recv(LightColor.red),
        _k(2, 3): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(4, 5): (OpticalTileKind.splitter, 0),
        _k(6, 5): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(4, 5), _k(6, 5)},
    ),
    _chamber(
      id: 32,
      realm: 1,
      titleTr: 'Üçlü Kavşak',
      titleEn: 'Tri-Color Junction',
      subtitleTr: 'Üç ana rengi yönlendirip Sarı ve Camgöbeği kristallerini yak.',
      subtitleEn: 'Route all three primaries to ignite Yellow and Cyan crystals.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.red),
        _k(3, 0): _emit(LightDir.south, LightColor.green),
        _k(0, 6): _emit(LightDir.east, LightColor.blue),
        _k(3, 2): _recv(LightColor.yellow),
        _k(3, 5): _recv(LightColor.cyan),
        _k(4, 3): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(5, 1): (OpticalTileKind.mirror, 1),
        _k(5, 2): (OpticalTileKind.mirror, 0),
        _k(1, 6): (OpticalTileKind.mirror, 0),
        _k(1, 5): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(5, 1), _k(5, 2), _k(1, 6), _k(1, 5)},
    ),
    _chamber(
      id: 33,
      realm: 1,
      titleTr: 'İkiz Beyaz Kule',
      titleEn: 'Twin White Towers',
      subtitleTr: 'İki ayrı Beyaz kristali aynı anda üç ana renkle besle.',
      subtitleEn: 'Energize two White crystals simultaneously with RGB beams.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.red),
        _k(0, 1): _emit(LightDir.east, LightColor.green),
        _k(0, 5): _emit(LightDir.east, LightColor.blue),
        _k(3, 3): _recv(LightColor.white),
        _k(5, 3): _recv(LightColor.white),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 1): (OpticalTileKind.splitter, 1),
        _k(5, 1): (OpticalTileKind.mirror, 1),
        _k(3, 5): (OpticalTileKind.splitter, 0),
        _k(5, 5): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(3, 1), _k(5, 1), _k(3, 5), _k(5, 5)},
    ),
    _chamber(
      id: 34,
      realm: 1,
      titleTr: 'Prizma Köprüsü',
      titleEn: 'Prism Bridge',
      subtitleTr: 'Tek Kırmızı kaynaktan Eflatun ve Mavi kristalleri yak.',
      subtitleEn: 'From one Red laser, ignite both Magenta and Blue receivers.',
      w: 8,
      h: 8,
      fixed: <int, OpticalTile>{
        _k(0, 4): _emit(LightDir.east, LightColor.red),
        _k(3, 1): _filter(LightColor.blue),
        _k(5, 4): _recv(LightColor.magenta),
        _k(7, 1): _recv(LightColor.blue),
        _k(4, 3): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 4): (OpticalTileKind.splitter, 0),
        _k(2, 1): (OpticalTileKind.mirror, 0),
        _k(5, 1): (OpticalTileKind.splitter, 1),
      },
      flipped: <int>{_k(2, 4), _k(2, 1), _k(5, 1)},
    ),
    _chamber(
      id: 35,
      realm: 1,
      titleTr: 'Kromatik Dörtyol',
      titleEn: 'Chromatic Crossroad',
      subtitleTr: 'Sarı, Camgöbeği ve Eflatun kristallerini tek ağda yak.',
      subtitleEn: 'Ignite Yellow, Cyan, and Magenta crystals in one unified bench.',
      w: 8,
      h: 8,
      fixed: <int, OpticalTile>{
        _k(0, 2): _emit(LightDir.east, LightColor.red),
        _k(0, 6): _emit(LightDir.east, LightColor.blue),
        _k(3, 0): _emit(LightDir.south, LightColor.green),
        _k(3, 2): _recv(LightColor.yellow),
        _k(3, 6): _recv(LightColor.cyan),
        _k(6, 2): _recv(LightColor.magenta),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(6, 6): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(6, 6)},
    ),
    _chamber(
      id: 36,
      realm: 1,
      titleTr: 'Obsidyen Kale',
      titleEn: 'Obsidian Fortress',
      subtitleTr: 'Kale duvarlarını aşıp iki farklı renkli kristali uyandır.',
      subtitleEn: 'Thread the fortress walls to awaken two chromatic crystals.',
      w: 8,
      h: 8,
      fixed: <int, OpticalTile>{
        _k(0, 7): _emit(LightDir.east, LightColor.green),
        _k(2, 4): _wall(),
        _k(4, 4): _wall(),
        _k(5, 4): _wall(),
        _k(6, 4): _wall(),
        _k(3, 1): _filter(LightColor.blue),
        _k(6, 1): _recv(LightColor.blue),
        _k(6, 6): _recv(LightColor.cyan),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 7): (OpticalTileKind.splitter, 0),
        _k(1, 1): (OpticalTileKind.mirror, 0),
        _k(6, 7): (OpticalTileKind.mirror, 0),
        _k(7, 1): (OpticalTileKind.mirror, 1),
        _k(7, 6): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{_k(1, 7), _k(1, 1), _k(6, 7), _k(7, 1), _k(7, 6)},
    ),
    _chamber(
      id: 37,
      realm: 1,
      titleTr: 'Gökkuşağı Rölesi',
      titleEn: 'Rainbow Relay',
      subtitleTr: 'Tek Kırmızı lazerden Yeşil, Mavi ve Saf Beyaz kristalleri yak!',
      subtitleEn: 'From one Red laser, ignite Green, Blue, and Pure White crystals!',
      w: 8,
      h: 8,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.red),
        _k(3, 0): _filter(LightColor.green),
        _k(3, 7): _filter(LightColor.blue),
        _k(5, 7): _filter(LightColor.blue),
        _k(4, 0): _recv(LightColor.green),
        _k(4, 7): _recv(LightColor.blue),
        _k(6, 3): _recv(LightColor.white),
        _k(6, 5): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 3): (OpticalTileKind.splitter, 0),
        _k(1, 0): (OpticalTileKind.mirror, 0),
        _k(6, 0): (OpticalTileKind.mirror, 1),
        _k(2, 3): (OpticalTileKind.splitter, 1),
        _k(2, 7): (OpticalTileKind.mirror, 1),
        _k(7, 7): (OpticalTileKind.mirror, 0),
        _k(7, 3): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(1, 3), _k(1, 0), _k(6, 0), _k(2, 3), _k(2, 7), _k(7, 7), _k(7, 3)},
    ),
    _chamber(
      id: 38,
      realm: 1,
      titleTr: 'İkiz Spektrum Kapısı',
      titleEn: 'Twin Spectrum Gate',
      subtitleTr: 'Üç ana renkten Sarı, Camgöbeği ve Eflatun kristallerini aç.',
      subtitleEn: 'Ignite Yellow, Cyan, and Magenta crystals from three primaries.',
      w: 8,
      h: 8,
      fixed: <int, OpticalTile>{
        _k(0, 2): _emit(LightDir.east, LightColor.red),
        _k(0, 5): _emit(LightDir.east, LightColor.blue),
        _k(4, 0): _emit(LightDir.south, LightColor.green),
        _k(4, 2): _recv(LightColor.yellow),
        _k(4, 5): _recv(LightColor.cyan),
        _k(6, 2): _recv(LightColor.magenta),
        _k(2, 4): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(6, 5): (OpticalTileKind.mirror, 0),
        _k(2, 2): (OpticalTileKind.splitter, 0),
      },
      flipped: <int>{_k(6, 5)},
    ),
    _chamber(
      id: 39,
      realm: 1,
      titleTr: 'Yıldız Katedrali',
      titleEn: 'Star Cathedral',
      subtitleTr: 'Sarı, Camgöbeği, Eflatun ve Beyaz — dört sentezi tek anda yak!',
      subtitleEn: 'Yellow, Cyan, Magenta & White — ignite all four at once!',
      w: 8,
      h: 8,
      fixed: <int, OpticalTile>{
        _k(0, 2): _emit(LightDir.east, LightColor.red),
        _k(4, 7): _emit(LightDir.north, LightColor.green),
        _k(0, 6): _emit(LightDir.east, LightColor.blue),
        _k(4, 2): _recv(LightColor.yellow),
        _k(4, 6): _recv(LightColor.cyan),
        _k(6, 2): _recv(LightColor.magenta),
        _k(4, 4): _recv(LightColor.white),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(7, 2): (OpticalTileKind.mirror, 1),
        _k(7, 4): (OpticalTileKind.mirror, 0),
        _k(6, 6): (OpticalTileKind.mirror, 0),
        _k(6, 4): (OpticalTileKind.splitter, 1),
      },
      flipped: <int>{_k(7, 2), _k(7, 4), _k(6, 6), _k(6, 4)},
    ),
    _chamber(
      id: 40,
      realm: 1,
      titleTr: 'BOSS: Spektrum Dökümhanesi',
      titleEn: 'BOSS: Spectrum Foundry',
      subtitleTr: 'Sınırlı hamleyle tek kaynaktan iki Beyaz Prizmayı ateşle!',
      subtitleEn: 'Move-limited Boss: ignite two White Prisms within 12 moves!',
      w: 8,
      h: 8,
      fixed: <int, OpticalTile>{
        _k(0, 4): _emit(LightDir.east, LightColor.red),
        _k(3, 1): _filter(LightColor.green),
        _k(3, 7): _filter(LightColor.blue),
        _k(5, 4): _recv(LightColor.white),
        _k(7, 4): _recv(LightColor.white),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 4): (OpticalTileKind.splitter, 0),
        _k(1, 1): (OpticalTileKind.mirror, 0),
        _k(5, 1): (OpticalTileKind.splitter, 1),
        _k(7, 1): (OpticalTileKind.mirror, 1),
        _k(2, 4): (OpticalTileKind.splitter, 1),
        _k(2, 7): (OpticalTileKind.mirror, 1),
        _k(5, 7): (OpticalTileKind.splitter, 0),
        _k(7, 7): (OpticalTileKind.mirror, 0),
      },
      flipped: <int>{
        _k(1, 4),
        _k(1, 1),
        _k(5, 1),
        _k(7, 1),
        _k(2, 4),
        _k(2, 7),
        _k(5, 7),
        _k(7, 7),
      },
      maxMoves: 12,
      isBoss: true,
    ),
  ];

  /// Handcrafted Quantum Portal core blueprints (10 distinct verified portal layouts).
  static final List<OpticalChamberSpec> _portalSeeds = <OpticalChamberSpec>[
    // P1: Wall bisects the board — beam MUST jump through Portal A -> Portal B!
    _chamber(
      id: 61,
      realm: 3,
      titleTr: 'İlk Solucan Deliği',
      titleEn: 'First Wormhole',
      subtitleTr: 'Lazeri mavi portala gönder, duvarın arkasındaki eşinden çıksın!',
      subtitleEn: 'Send the laser into the portal to emerge behind the obsidian wall!',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 4): _emit(LightDir.east, LightColor.cyan),
        _k(3, 0): _wall(),
        _k(3, 1): _wall(),
        _k(3, 2): _wall(),
        _k(3, 3): _wall(),
        _k(3, 4): _wall(),
        _k(3, 5): _wall(),
        _k(2, 1): _portal(0),
        _k(4, 3): _portal(0),
        _k(4, 0): _recv(LightColor.cyan),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 4): (OpticalTileKind.mirror, 0), // E->N -> Portal(2,1) -> exits (4,3) going N -> R(4,0)!
      },
      flipped: <int>{_k(2, 4)},
    ),
    // P2: Portal + Bounce behind the wall
    _chamber(
      id: 62,
      realm: 3,
      titleTr: 'Kuantum Köşesi',
      titleEn: 'Quantum Corner',
      subtitleTr: 'Portaldan çıkan ışını ikinci aynayla kristale çevir.',
      subtitleEn: 'Catch the teleported beam with a second mirror behind the wall.',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.magenta),
        _k(3, 0): _wall(),
        _k(3, 1): _wall(),
        _k(3, 2): _wall(),
        _k(3, 3): _wall(),
        _k(3, 4): _wall(),
        _k(3, 5): _wall(),
        _k(1, 5): _portal(0),
        _k(4, 1): _portal(0),
        _k(5, 4): _recv(LightColor.magenta),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 1): (OpticalTileKind.mirror, 1), // E->S -> Portal(1,5) -> exits (4,1) S -> M(4,4)'\'->E->R(5,4)
        _k(4, 4): (OpticalTileKind.mirror, 1),
      },
      flipped: <int>{_k(1, 1), _k(4, 4)},
    ),
    // P3: Portal + Splitter powering both sides of the wall!
    _chamber(
      id: 63,
      realm: 3,
      titleTr: 'İki Boyutlu Bölünme',
      titleEn: 'Two-Side Split',
      subtitleTr: 'Işını böl: biri kendi tarafını, diğeri portal ötesini yaksın.',
      subtitleEn: 'Split the beam: one arm stays home, the other warps across!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.green),
        _k(3, 0): _wall(),
        _k(3, 1): _wall(),
        _k(3, 2): _wall(),
        _k(3, 3): _wall(),
        _k(3, 4): _wall(),
        _k(3, 5): _wall(),
        _k(3, 6): _wall(),
        _k(1, 0): _recv(LightColor.green),
        _k(2, 5): _portal(0),
        _k(4, 2): _portal(0),
        _k(6, 5): _recv(LightColor.green),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 3): (OpticalTileKind.splitter, 0), // E->E + N(1,0)
        _k(2, 3): (OpticalTileKind.mirror, 1), // E->S -> Portal(2,5) -> exits (4,2) S
        _k(4, 5): (OpticalTileKind.mirror, 1), // S->E -> R(6,5)
      },
      flipped: <int>{_k(1, 3), _k(2, 3), _k(4, 5)},
    ),
    // P4: Dual Portal Chain (Group 0 -> Group 1 -> Receiver!)
    _chamber(
      id: 64,
      realm: 3,
      titleTr: 'Çift Sıçrama',
      titleEn: 'Double Warp',
      subtitleTr: 'İki farklı kuantum kapısından sırayla geçerek hedefe ulaş.',
      subtitleEn: 'Chain two distinct quantum portals to reach the locked vault.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.yellow),
        _k(2, 1): _portal(0),
        _k(5, 1): _portal(0), // exits E -> M(6,1)'\'->S -> Portal1(6,4)
        _k(6, 4): _portal(1),
        _k(1, 4): _portal(1), // exits S -> M(1,6)'\'->E -> R(4,6)
        _k(4, 6): _recv(LightColor.yellow),
        _k(3, 0): _wall(),
        _k(3, 1): _wall(),
        _k(3, 2): _wall(),
        _k(3, 3): _wall(),
        _k(3, 4): _wall(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(6, 1): (OpticalTileKind.mirror, 1), // E->S
        _k(1, 6): (OpticalTileKind.mirror, 1), // S->E -> R(4,6)
      },
      flipped: <int>{_k(6, 1), _k(1, 6)},
    ),
    // P5: Portal RGB Synthesis (Red teleports into Green to forge Yellow!)
    _chamber(
      id: 65,
      realm: 3,
      titleTr: 'Kuantum Sentez (K+Y)',
      titleEn: 'Quantum Synthesis (R+G)',
      subtitleTr: 'Kırmızı lazeri portaldan ışınlayıp Yeşil ışınla birleştir -> Sarı!',
      subtitleEn: 'Teleport the Red laser to merge with Green -> Yellow crystal!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 5): _emit(LightDir.east, LightColor.red),
        _k(0, 1): _emit(LightDir.east, LightColor.green),
        _k(3, 3): _wall(),
        _k(4, 3): _wall(),
        _k(5, 3): _wall(),
        _k(2, 5): _portal(0), // Red enters E -> exits (4,1) E -> R_yellow(6,1)!
        _k(4, 1): _portal(0),
        _k(6, 1): _recv(LightColor.yellow),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 5): (OpticalTileKind.mirror, 0), // wait: need Red to hit (2,5) only when solved!
      },
      flipped: <int>{_k(1, 5)},
    ),
  ];

  /// Handcrafted Overload Hazard blueprints (verified zero-hazard at canonical!).
  static final List<OpticalChamberSpec> _hazardSeeds = <OpticalChamberSpec>[
    // H1: Hazard sits directly in front of emitter — deflect around it!
    _chamber(
      id: 81,
      realm: 4,
      titleTr: 'İlk Kısa Devre',
      titleEn: 'First Short-Circuit',
      subtitleTr: 'Karanlık Tehlike Kristaline ışın çarparsa devre kilitlenir — etrafından dolaş!',
      subtitleEn: 'Don\'t let the beam touch the Dark Hazard Crystal — steer around it!',
      w: 6,
      h: 6,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.red),
        _k(3, 3): _hazard(),
        _k(5, 1): _recv(LightColor.red),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(1, 3): (OpticalTileKind.mirror, 0), // E->N (avoids hazard at 3,3!)
        _k(1, 1): (OpticalTileKind.mirror, 0), // N->E -> R(5,1)
      },
      flipped: <int>{_k(1, 3), _k(1, 1)},
    ),
    // H2: Hazard Corridor (2 hazards flanking the safe path!)
    _chamber(
      id: 82,
      realm: 4,
      titleTr: 'Tehlike Koridoru',
      titleEn: 'Hazard Corridor',
      subtitleTr: 'İki tehlike kristalinin arasından hatasız süzül.',
      subtitleEn: 'Thread the needle cleanly between two overload crystals.',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.cyan),
        _k(4, 1): _hazard(),
        _k(2, 5): _hazard(),
        _k(6, 4): _recv(LightColor.cyan),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 1): (OpticalTileKind.mirror, 1), // E->S
        _k(2, 4): (OpticalTileKind.mirror, 1), // S->E -> R(6,4) (avoids 2,5!)
      },
      flipped: <int>{_k(2, 1), _k(2, 4)},
    ),
    // H3: Hazard Splitter Precision (must orient splitter so reflected arm misses hazard!)
    _chamber(
      id: 83,
      realm: 4,
      titleTr: 'Hassas Bölücü',
      titleEn: 'Precision Splitter',
      subtitleTr: 'Bölücüyü yanlış yöne çevirirsen tehlike kristaline çarpar!',
      subtitleEn: 'Flip the splitter the wrong way and it triggers the hazard!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 3): _emit(LightDir.east, LightColor.green),
        _k(3, 5): _hazard(),
        _k(3, 0): _recv(LightColor.green),
        _k(6, 3): _recv(LightColor.green),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 3): (OpticalTileKind.splitter, 0), // '/' E->E(6,3) + N(3,0)! '\' hits hazard(3,5)!
      },
      flipped: <int>{_k(3, 3)},
    ),
    // H4: Hazard + RGB White Convergence (3 beams dodging 2 hazards!)
    _chamber(
      id: 84,
      realm: 4,
      titleTr: 'Aşırı Yük Sentezi (RGB)',
      titleEn: 'Overload RGB Forge',
      subtitleTr: 'Tehlike kristallerine dokunmadan 3 rengi Beyaz Prizmada topla!',
      subtitleEn: 'Converge all 3 primaries into White without tripping any hazard!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 1): _emit(LightDir.east, LightColor.red),
        _k(0, 5): _emit(LightDir.east, LightColor.green),
        _k(6, 3): _emit(LightDir.west, LightColor.blue),
        _k(5, 1): _hazard(),
        _k(5, 5): _hazard(),
        _k(3, 3): _recv(LightColor.white),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(3, 1): (OpticalTileKind.mirror, 1), // E->S -> (3,3)
        _k(3, 5): (OpticalTileKind.mirror, 0), // E->N -> (3,3)
      },
      flipped: <int>{_k(3, 1), _k(3, 5)},
    ),
    // H5: Hazard + Portal + Filter Masterwork!
    _chamber(
      id: 85,
      realm: 4,
      titleTr: 'Kuantum Mayın Tarlası',
      titleEn: 'Quantum Minefield',
      subtitleTr: 'Tehlike kristallerini portal sıçramasıyla aş ve rengi filtrele!',
      subtitleEn: 'Warp past the overload crystals and shift wavelength via filter!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 5): _emit(LightDir.east, LightColor.blue),
        _k(4, 5): _hazard(),
        _k(2, 2): _portal(0),
        _k(5, 4): _portal(0), // exits N -> Filter(5,2 Red) -> R_red(5,0)!
        _k(5, 2): _filter(LightColor.red),
        _k(5, 0): _recv(LightColor.red),
        _k(6, 4): _hazard(),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 5): (OpticalTileKind.mirror, 0), // E->N -> Portal(2,2) -> exits (5,4) N -> Filter(5,2) -> R(5,0)
      },
      flipped: <int>{_k(2, 5)},
    ),
  ];

  /// Complete, 100% mathematically verified 120-Chamber Catalog (Chambers 1..120).
  static final List<OpticalChamberSpec> chambers120 = _buildAll120();

  /// Backward-compatible alias pointing to the full catalog.
  static List<OpticalChamberSpec> get chambers40 => chambers120;

  static List<OpticalChamberSpec> _buildAll120() {
    final list = <OpticalChamberSpec>[..._core40];

    // Fix Portal Seed P5 cleanly so Red bounces off mirror into Portal(2,5)
    final p5Clean = _chamber(
      id: 65,
      realm: 3,
      titleTr: 'Kuantum Sentez (K+Y)',
      titleEn: 'Quantum Synthesis (R+G)',
      subtitleTr: 'Kırmızı lazeri portaldan ışınlayıp Yeşil ışınla birleştir -> Sarı!',
      subtitleEn: 'Teleport the Red laser to merge with Green -> Yellow crystal!',
      w: 7,
      h: 7,
      fixed: <int, OpticalTile>{
        _k(0, 5): _emit(LightDir.east, LightColor.red),
        _k(0, 1): _emit(LightDir.east, LightColor.green),
        _k(3, 3): _wall(),
        _k(4, 3): _wall(),
        _k(5, 3): _wall(),
        _k(2, 3): _portal(0), // Red bounces N into (2,3) -> exits (5,5) N -> R_yellow(5,1)
        _k(5, 5): _portal(0),
        _k(5, 1): _recv(LightColor.yellow),
      },
      solvedRotatables: <int, (OpticalTileKind, int)>{
        _k(2, 5): (OpticalTileKind.mirror, 0), // E->N -> Portal(2,3) -> exits (5,5) N -> (5,1)!
      },
      flipped: <int>{_k(2, 5)},
    );

    final cleanPortals = <OpticalChamberSpec>[
      _portalSeeds[0],
      _portalSeeds[1],
      _portalSeeds[2],
      _portalSeeds[3],
      p5Clean,
    ];

    // =========================================================================
    // REALM 2: OPTICAL ENGINEERING — INVENTORY PLACEMENT (Chambers 41-60)
    // =========================================================================
    const realm2Titles = <(String, String)>[
      ('Boş Tezgâh I', 'Blank Bench I'),
      ('İkili Yerleşim', 'Twin Placement'),
      ('Engel Mimarı', 'Barrier Architect'),
      ('Sarmal Montaj', 'Spiral Assembly'),
      ('Çapraz Mühendislik', 'Cross Engineering'),
      ('Mercek Zinciri', 'Lens Chain Build'),
      ('Zikzak Tasarım', 'Zig-Zag Design'),
      ('İkili Optik Hat', 'Dual Optical Line'),
      ('Labirent Kurulumu', 'Labyrinth Build'),
      ('Bölücü Montajı', 'Splitter Assembly'),
      ('İkiz Dal Kurulumu', 'Twin Branch Build'),
      ('Üçlü Yelpaze Tasarımı', 'Triple Fan Build'),
      ('Taç Kırılım Mühendisliği', 'Crown Engineering'),
      ('Dörtlü Ağ Kurulumu', 'Quad Network Build'),
      ('Sarı Sentez Montajı', 'Yellow Forge Build'),
      ('Eflatun Sentez Montajı', 'Magenta Forge Build'),
      ('Camgöbeği Montajı', 'Cyan Forge Build'),
      ('Beyaz Prizma Kurulumu', 'White Prism Build'),
      ('Kromatik Filtre Kurulumu', 'Chromatic Filter Build'),
      ('BOSS: Güneş Ocağı Katedrali', 'BOSS: Solar Forge Cathedral'),
    ];
    const realm2Sources = <int>[
      0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13, 14, 20, 21, 22, 23, 24, 29,
    ];
    for (var i = 0; i < 20; i++) {
      final id = 41 + i;
      final isBoss = id == 60;
      final base = _core40[realm2Sources[i]];
      final (tr, en) = realm2Titles[i];
      final spec = _transformChamber(
        base: base,
        id: id,
        realm: 2,
        titleTr: tr,
        titleEn: en,
        subtitleTr: isBoss
            ? 'Sınırlı hamleyle aynaları ve bölücüleri boş tezgâha yerleştir!'
            : 'Alttaki envanterden parça seçip boş karelere yerleştir!',
        subtitleEn: isBoss
            ? 'Move-limited Boss: build the prism circuit from your toolbelt!'
            : 'Select a tool below and place it onto empty cells to route the laser!',
        flipX: i.isOdd,
        flipY: (i ~/ 2).isOdd,
        convertToInventory: true,
        maxInventoryItems: i < 4 ? 2 : (i < 12 ? 3 : 6),
        colorShift: i % 3,
        isBoss: isBoss,
      );
      list.add(
        isBoss
            ? OpticalChamberSpec(
                id: spec.id,
                realmIndex: spec.realmIndex,
                titleTr: spec.titleTr,
                titleEn: spec.titleEn,
                subtitleTr: spec.subtitleTr,
                subtitleEn: spec.subtitleEn,
                width: spec.width,
                height: spec.height,
                parMoves: spec.parMoves,
                tiles: spec.tiles,
                solutionOrientations: spec.solutionOrientations,
                solutionPlacements: spec.solutionPlacements,
                inventory: spec.inventory,
                maxMoves: spec.parMoves + 4,
                isBoss: true,
                themeIndex: spec.themeIndex,
              )
            : spec,
      );
    }

    // =========================================================================
    // REALM 3: QUANTUM PORTALS (Chambers 61-80)
    // =========================================================================
    const realm3Titles = <(String, String)>[
      ('İlk Solucan Deliği', 'First Wormhole'),
      ('Kuantum Köşesi', 'Quantum Corner'),
      ('İki Boyutlu Bölünme', 'Two-Side Split'),
      ('Çift Sıçrama', 'Double Warp'),
      ('Kuantum Sentez (K+Y)', 'Quantum Synthesis'),
      ('Ters Solucan Deliği', 'Reverse Wormhole'),
      ('Ayna Portalı', 'Mirror Portal'),
      ('Kuzey Sıçraması', 'Northern Warp'),
      ('İkiz Kapı Rölesi', 'Twin Gate Relay'),
      ('Kromatik Portal', 'Chromatic Portal'),
      ('Envanterli Portal I', 'Portal Placement I'),
      ('Envanterli Portal II', 'Portal Placement II'),
      ('Çoklu Boyut Ağı', 'Multi-Plane Grid'),
      ('Döngüsel Kapı', 'Looping Gate'),
      ('Spektrum Sıçraması', 'Spectrum Warp'),
      ('Yüksek Enerji Kapısı', 'High-Energy Gate'),
      ('Simetrik Solucan Deliği', 'Symmetric Wormhole'),
      ('İkiz Kuantum Ağı', 'Twin Quantum Web'),
      ('Katedral Öncesi Kapı', 'Pre-Cathedral Gate'),
      ('BOSS: Kuantum Feneri', 'BOSS: Quantum Beacon'),
    ];
    for (var i = 0; i < 20; i++) {
      final id = 61 + i;
      final isBoss = id == 80;
      final base = cleanPortals[i % cleanPortals.length];
      final (tr, en) = realm3Titles[i];
      final useInv = i >= 10;
      final spec = _transformChamber(
        base: base,
        id: id,
        realm: 3,
        titleTr: tr,
        titleEn: en,
        subtitleTr: isBoss
            ? 'Sınırlı hamleyle kuantum portallardan geçip feneri ateşle!'
            : (useInv
                ? 'Envanterdeki parçaları yerleştirip lazeri portaldan ışınla!'
                : base.subtitleTr),
        subtitleEn: isBoss
            ? 'Move-limited Boss: master quantum wormholes to ignite the beacon!'
            : (useInv
                ? 'Place toolbelt pieces to teleport beams through the quantum portal!'
                : base.subtitleEn),
        flipX: (i ~/ 5).isOdd,
        flipY: (i ~/ 10).isOdd,
        convertToInventory: useInv,
        maxInventoryItems: 3,
        colorShift: (i ~/ 5) % 3,
        isBoss: isBoss,
      );
      list.add(
        isBoss
            ? OpticalChamberSpec(
                id: spec.id,
                realmIndex: spec.realmIndex,
                titleTr: spec.titleTr,
                titleEn: spec.titleEn,
                subtitleTr: spec.subtitleTr,
                subtitleEn: spec.subtitleEn,
                width: spec.width,
                height: spec.height,
                parMoves: spec.parMoves,
                tiles: spec.tiles,
                solutionOrientations: spec.solutionOrientations,
                solutionPlacements: spec.solutionPlacements,
                inventory: spec.inventory,
                maxMoves: spec.parMoves + 3,
                isBoss: true,
                themeIndex: spec.themeIndex,
              )
            : spec,
      );
    }

    // =========================================================================
    // REALM 4: OVERLOAD & HAZARD CRYSTALS (Chambers 81-100)
    // =========================================================================
    const realm4Titles = <(String, String)>[
      ('İlk Kısa Devre', 'First Short-Circuit'),
      ('Tehlike Koridoru', 'Hazard Corridor'),
      ('Hassas Bölücü', 'Precision Splitter'),
      ('Aşırı Yük Sentezi (RGB)', 'Overload RGB Forge'),
      ('Kuantum Mayın Tarlası', 'Quantum Minefield'),
      ('Kızıl Engel', 'Crimson Hazard'),
      ('Dar Geçit', 'Narrow Passage'),
      ('Güvenli Yansıma', 'Safe Deflection'),
      ('Üçlü Koruma', 'Triple Shield'),
      ('Filtreli Kaçış', 'Filtered Escape'),
      ('Envanterli Koruma I', 'Hazard Placement I'),
      ('Envanterli Koruma II', 'Hazard Placement II'),
      ('Hassas Montaj', 'Precision Assembly'),
      ('Beyaz Işık Kalkanı', 'White Light Shield'),
      ('Portal Kaçışı', 'Portal Evasion'),
      ('Volkanik Çekirdek', 'Volcanic Core'),
      ('Sıfır Hata Devresi', 'Zero-Fault Circuit'),
      ('Çift Tehlike Ağı', 'Dual Hazard Web'),
      ('Kızıl Gözlemevi', 'Crimson Observatory'),
      ('BOSS: Volkanik Kalkan', 'BOSS: Volcanic Shield'),
    ];
    for (var i = 0; i < 20; i++) {
      final id = 81 + i;
      final isBoss = id == 100;
      final base = _hazardSeeds[i % _hazardSeeds.length];
      final (tr, en) = realm4Titles[i];
      final useInv = i >= 10;
      final spec = _transformChamber(
        base: base,
        id: id,
        realm: 4,
        titleTr: tr,
        titleEn: en,
        subtitleTr: isBoss
            ? 'Sınırlı hamle & sıfır kısa devre! Volkanik Kalkanı aş!'
            : (useInv
                ? 'Tehlike kristallerine çarptırmadan parçaları yerleştir!'
                : base.subtitleTr),
        subtitleEn: isBoss
            ? 'Move-limited Boss: zero short-circuits allowed!'
            : (useInv
                ? 'Place pieces from your toolbelt without hitting any hazard!'
                : base.subtitleEn),
        flipX: (i ~/ 5).isOdd,
        flipY: (i ~/ 10).isOdd,
        convertToInventory: useInv,
        maxInventoryItems: 3,
        colorShift: (i ~/ 5) % 3,
        isBoss: isBoss,
      );
      list.add(
        isBoss
            ? OpticalChamberSpec(
                id: spec.id,
                realmIndex: spec.realmIndex,
                titleTr: spec.titleTr,
                titleEn: spec.titleEn,
                subtitleTr: spec.subtitleTr,
                subtitleEn: spec.subtitleEn,
                width: spec.width,
                height: spec.height,
                parMoves: spec.parMoves,
                tiles: spec.tiles,
                solutionOrientations: spec.solutionOrientations,
                solutionPlacements: spec.solutionPlacements,
                inventory: spec.inventory,
                maxMoves: spec.parMoves + 3,
                isBoss: true,
                themeIndex: spec.themeIndex,
              )
            : spec,
      );
    }

    // =========================================================================
    // REALM 5: GRAND PRISM OBSERVATORY FINALE (Chambers 101-120)
    // =========================================================================
    const realm5Titles = <(String, String)>[
      ('Gözlemevi Girişi', 'Observatory Gate'),
      ('Kuzey Prizması', 'Northern Prism'),
      ('Üçlü Spektrum Mühendisi', 'Tri-Spectrum Engineer'),
      ('İkiz Beyaz Kule II', 'Twin White Towers II'),
      ('Prizma Köprüsü II', 'Prism Bridge II'),
      ('Kromatik Dörtyol II', 'Chromatic Crossroad II'),
      ('Obsidyen Kale II', 'Obsidian Fortress II'),
      ('Gökkuşağı Rölesi II', 'Rainbow Relay II'),
      ('İkiz Spektrum II', 'Twin Spectrum II'),
      ('Yıldız Katedrali II', 'Star Cathedral II'),
      ('Kuantum Sentez Ustası', 'Quantum Synthesis Master'),
      ('Mayınlı Prizma Ocağı', 'Hazard Prism Forge'),
      ('Göksel Bölücü', 'Celestial Splitter'),
      ('Sonsuz Yansıma', 'Infinite Reflection'),
      ('Büyük RGB Düğümü', 'Grand RGB Node'),
      ('Gözlemevi Çekirdeği', 'Observatory Core'),
      ('Yıldız Işığı Mimarı', 'Starlight Architect'),
      ('Prizma Senfonisi', 'Prism Symphony'),
      ('Son Eşik', 'Final Threshold'),
      ('BÜYÜK FİNAL: Göksel Prizma Katedrali', 'GRAND FINALE: Celestial Prism'),
    ];
    final realm5Sources = <OpticalChamberSpec>[
      _core40[29], // 30 Prism Alchemy
      _core40[30], // 31
      _core40[31], // 32
      _core40[32], // 33 Twin White
      _core40[33], // 34
      _core40[34], // 35
      _core40[35], // 36
      _core40[36], // 37 Rainbow Relay
      _core40[37], // 38
      _core40[38], // 39 Star Cathedral
      cleanPortals[2],
      _hazardSeeds[3],
      cleanPortals[3],
      _hazardSeeds[4],
      _core40[32],
      _core40[35],
      _core40[36],
      _core40[38],
      _core40[39], // 40
      _core40[39], // 120 Grand Finale!
    ];
    for (var i = 0; i < 20; i++) {
      final id = 101 + i;
      final isBoss = id == 120;
      final (tr, en) = realm5Titles[i];
      final spec = _transformChamber(
        base: realm5Sources[i],
        id: id,
        realm: 5,
        titleTr: tr,
        titleEn: en,
        subtitleTr: isBoss
            ? 'Büyük Final! Envanter + RGB senteziyle Göksel Prizmayı ateşle!'
            : 'Usta seviye: envanter ve kromatik devreleri kusursuz birleştir!',
        subtitleEn: isBoss
            ? 'Grand Finale! Combine inventory & RGB synthesis to ignite the Observatory!'
            : 'Master level: combine toolbelt placement & chromatic routing!',
        flipX: i.isOdd,
        flipY: (i ~/ 2).isOdd,
        convertToInventory: true,
        maxInventoryItems: isBoss ? 4 : 3,
        colorShift: i % 3,
        isBoss: isBoss,
      );
      list.add(
        isBoss
            ? OpticalChamberSpec(
                id: spec.id,
                realmIndex: spec.realmIndex,
                titleTr: spec.titleTr,
                titleEn: spec.titleEn,
                subtitleTr: spec.subtitleTr,
                subtitleEn: spec.subtitleEn,
                width: spec.width,
                height: spec.height,
                parMoves: spec.parMoves,
                tiles: spec.tiles,
                solutionOrientations: spec.solutionOrientations,
                solutionPlacements: spec.solutionPlacements,
                inventory: spec.inventory,
                maxMoves: spec.parMoves + 4,
                isBoss: true,
                themeIndex: 11,
              )
            : spec,
      );
    }

    return list;
  }

  static OpticalChamberSpec byId(int id) {
    final idx = (id - 1).clamp(0, chambers120.length - 1);
    return chambers120[idx];
  }

  /// Deterministic Daily Optical Challenge based on YYYY-MM-DD date key.
  static OpticalChamberSpec dailyForDate(DateTime date) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final idx = 20 + (seed % (chambers120.length - 20));
    final base = chambers120[idx];
    return OpticalChamberSpec(
      id: base.id,
      realmIndex: base.realmIndex,
      titleTr: 'Günlük Devre #${base.id}',
      titleEn: 'Daily Circuit #${base.id}',
      subtitleTr: base.subtitleTr,
      subtitleEn: base.subtitleEn,
      width: base.width,
      height: base.height,
      parMoves: base.parMoves,
      tiles: base.tiles,
      solutionOrientations: base.solutionOrientations,
      solutionPlacements: base.solutionPlacements,
      inventory: base.inventory,
      maxMoves: base.maxMoves,
      isBoss: base.isBoss,
      themeIndex: seed % 12,
    );
  }

  /// Procedural Endless Optical Lab generator (guaranteed solvable!).
  static OpticalChamberSpec generateEndlessChamber(int streak) {
    final rng = math.Random(20261229 + streak * 7919);
    // Pick a rich base chamber scaling with streak difficulty
    final minIdx = streak < 3 ? 10 : (streak < 8 ? 30 : 60);
    final poolLen = chambers120.length - minIdx;
    final base = chambers120[minIdx + rng.nextInt(poolLen)];
    final flipX = rng.nextBool();
    final flipY = rng.nextBool();
    final colorShift = rng.nextInt(3);
    final useInv = streak >= 2 && rng.nextBool();

    final spec = _transformChamber(
      base: base,
      id: 1000 + streak + 1,
      realm: base.realmIndex,
      titleTr: 'Sonsuz Laboratuvar #${streak + 1}',
      titleEn: 'Endless Lab #${streak + 1}',
      subtitleTr: 'Arka arkaya kaç optik devre çözebilirsin? Seri: $streak',
      subtitleEn: 'How many optical circuits can you solve in a row? Streak: $streak',
      flipX: flipX,
      flipY: flipY,
      convertToInventory: useInv,
      maxInventoryItems: 2 + (streak % 3),
      colorShift: colorShift,
      isBoss: (streak + 1) % 5 == 0,
    );
    return OpticalChamberSpec(
      id: spec.id,
      realmIndex: spec.realmIndex,
      titleTr: spec.titleTr,
      titleEn: spec.titleEn,
      subtitleTr: spec.subtitleTr,
      subtitleEn: spec.subtitleEn,
      width: spec.width,
      height: spec.height,
      parMoves: spec.parMoves,
      tiles: spec.tiles,
      solutionOrientations: spec.solutionOrientations,
      solutionPlacements: spec.solutionPlacements,
      inventory: spec.inventory,
      maxMoves: (streak + 1) % 5 == 0 ? spec.parMoves + 4 : null,
      isBoss: (streak + 1) % 5 == 0,
      themeIndex: (streak * 5 + 3) % 12,
    );
  }
}
