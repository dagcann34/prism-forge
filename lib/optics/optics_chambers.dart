/// 40 handcrafted, mathematically verified Optical Laser & Prism Routing Chambers
/// across 4 progressive realms for PRISM FORGE 2.0, plus Daily Optical Challenge.
library;

import 'optics_engine.dart';

class OpticalRealmMeta {
  const OpticalRealmMeta({
    required this.index,
    required this.nameTr,
    required this.nameEn,
    required this.subtitleTr,
    required this.subtitleEn,
  });

  final int index;
  final String nameTr;
  final String nameEn;
  final String subtitleTr;
  final String subtitleEn;
}

class OpticalChamberCatalog {
  const OpticalChamberCatalog._();

  static const List<OpticalRealmMeta> realms = <OpticalRealmMeta>[
    OpticalRealmMeta(
      index: 0,
      nameTr: 'Ayna Temelleri',
      nameEn: 'Mirror Foundations',
      subtitleTr: 'Aynaları 90° döndür, ışığı hedef kristale ulaştır',
      subtitleEn: 'Rotate mirrors 90° to guide laser beams to crystal receivers',
    ),
    OpticalRealmMeta(
      index: 1,
      nameTr: 'İkiz Bölücüler',
      nameEn: 'Twin Splitters',
      subtitleTr: 'Işın bölücülerle tek kaynaktan çoklu hedef besle',
      subtitleEn: 'Split one laser beam to energize multiple receivers at once',
    ),
    OpticalRealmMeta(
      index: 2,
      nameTr: 'Kromatik Karışım',
      nameEn: 'Chromatic Synthesis',
      subtitleTr: 'Kırmızı, Yeşil ve Mavi ışıkları birleştirip yeni renkler üret',
      subtitleEn: 'Combine Red, Green & Blue beams into Yellow, Magenta, Cyan & White',
    ),
    OpticalRealmMeta(
      index: 3,
      nameTr: 'Büyük Prizma Atölyesi',
      nameEn: 'Grand Prism Forge',
      subtitleTr: 'Filtre, bölücü ve RGB sentezini tek devrede ustaca birleştir',
      subtitleEn: 'Master filters, splitters, and RGB synthesis in one circuit',
    ),
  ];

  static int _k(int x, int y) => y * 100 + x;

  static OpticalTile _emit(LightDir dir, LightColor c) =>
      OpticalTile(kind: OpticalTileKind.emitter, direction: dir, color: c, locked: true);

  static OpticalTile _recv(LightColor c) =>
      OpticalTile(kind: OpticalTileKind.receiver, color: c, locked: true);

  static OpticalTile _wall() =>
      const OpticalTile(kind: OpticalTileKind.wall, locked: true);

  static OpticalTile _filter(LightColor c) =>
      OpticalTile(kind: OpticalTileKind.filter, color: c, locked: true);

  /// Defines rotatable tiles by their SOLVED orientation, and flips the
  /// specified `flipped` keys for the initial puzzle state so every chamber is
  /// guaranteed solvable in `flipped.length` par moves.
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
    required Map<int, (OpticalTileKind, int)> solvedRotatables,
    required Set<int> flipped,
  }) {
    final tiles = <int, OpticalTile>{...fixed};
    final solution = <int, int>{};
    for (final entry in solvedRotatables.entries) {
      final (kind, solvedOri) = entry.value;
      solution[entry.key] = solvedOri;
      final startOri = flipped.contains(entry.key) ? (solvedOri + 1) % 2 : solvedOri;
      tiles[entry.key] = OpticalTile(kind: kind, orientation: startOri);
    }
    return OpticalChamberSpec(
      id: id,
      realmIndex: realm,
      titleTr: titleTr,
      titleEn: titleEn,
      subtitleTr: subtitleTr,
      subtitleEn: subtitleEn,
      width: w,
      height: h,
      parMoves: flipped.length,
      tiles: tiles,
      solutionOrientations: solution,
    );
  }

  /// Complete, mathematically verified 40-chamber catalog (Chambers 1..40).
  static final List<OpticalChamberSpec> chambers40 = <OpticalChamberSpec>[
    // =========================================================================
    // REALM 0: MIRROR FOUNDATIONS (Chambers 1-10)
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
      subtitleTr: 'İlk diyarın finali: iki renkli optik devreyi tamamla.',
      subtitleEn: 'Realm I finale: complete both optical circuits simultaneously.',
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

    // =========================================================================
    // REALM 1: TWIN SPLITTERS (Chambers 11-20)
    // =========================================================================
    _chamber(
      id: 11,
      realm: 1,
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
      realm: 1,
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
      realm: 1,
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
      realm: 1,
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
      realm: 1,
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
      realm: 1,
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
      realm: 1,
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
      realm: 1,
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
      realm: 1,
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
      realm: 1,
      titleTr: 'Bölücü Ustası',
      titleEn: 'Splitter Master',
      subtitleTr: 'İkinci diyarın finali: 4 hedefi engellerin arkasından besle.',
      subtitleEn: 'Realm II finale: energize 4 shielded crystals simultaneously.',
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
    ),

    // =========================================================================
    // REALM 2: CHROMATIC SYNTHESIS — TRUE ADDITIVE RGB MIXING (Chambers 21-30)
    // =========================================================================
    _chamber(
      id: 21,
      realm: 2,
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
      realm: 2,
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
      realm: 2,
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
      realm: 2,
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
      realm: 2,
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
      realm: 2,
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
      realm: 2,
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
      realm: 2,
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
      realm: 2,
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
      realm: 2,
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

    // =========================================================================
    // REALM 3: GRAND PRISM FORGE (Chambers 31-40)
    // =========================================================================
    _chamber(
      id: 31,
      realm: 3,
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
      realm: 3,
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
      realm: 3,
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
      realm: 3,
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
      realm: 3,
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
      realm: 3,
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
      realm: 3,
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
      realm: 3,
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
      realm: 3,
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
      realm: 3,
      titleTr: 'Büyük Prizma Dökümü',
      titleEn: 'Grand Prism Forge',
      subtitleTr: 'Son sınav: tek kaynaktan iki Beyaz Prizmayı ateşle!',
      subtitleEn: 'Final mastery: ignite two White Prisms from a single laser!',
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
    ),
  ];

  static OpticalChamberSpec byId(int id) {
    final idx = (id - 1).clamp(0, chambers40.length - 1);
    return chambers40[idx];
  }

  /// Deterministic Daily Optical Challenge based on YYYY-MM-DD date key.
  static OpticalChamberSpec dailyForDate(DateTime date) {
    final seed = date.year * 10000 + date.month * 100 + date.day;
    final idx = 10 + (seed % (chambers40.length - 10));
    final base = chambers40[idx];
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
    );
  }
}
