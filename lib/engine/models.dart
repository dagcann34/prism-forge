/// Core immutable data models for PRISM FORGE (Prizma Döküm).
///
/// Pure Dart with zero Flutter dependencies so the entire tactical rules engine
/// (Resonance, Prism Cores, Optical Chain-Refraction, 2x2 Prism Synthesis,
/// Prism Anvil Tempering, 2-Hit Frost, Locked Keystones) can be verified offline.
library;

/// Supported bilingual locales.
enum AppLocale { tr, en }

/// Four distinct gameplay modes designed for depth and App Store 4.3 originality.
enum GameMode {
  /// Infinite zen-combo score chase with 3-turn streak grace & All-Clear bonuses.
  endless,

  /// 24 handcrafted architectural stages introducing Prism Cores, Frost & Seals.
  quest,

  /// Deterministic date-seeded (YYYY-MM-DD) daily board & deck shared offline.
  daily,

  /// 90-second speed duel where clears add +3s and Resonance adds +5s.
  blitz,
}

/// Curated vibrant glass/crystal art palettes (12 dazzling atmospheres).
/// Keep the first 4 values in exact order for save-file & test compatibility.
enum PrismThemeId {
  /// 1. Tropik Mercan / Coral Lagoon (sunlit turquoise & coral)
  ceramic,

  /// 2. Şeker Vitray / Candy Prism (joyful stained-glass candy)
  atelier,

  /// 3. Bahar Bahçesi / Sakura Blossom (blooming spring meadow)
  aurora,

  /// 4. Karnaval Neon / Neon Carnival (electric festival twilight)
  obsidian,

  /// 5. Altın Şafak / Solar Amber (warm sun-gold radiance)
  solarAmber,

  /// 6. Kuzey Işığı / Polar Aurora (emerald/cyan northern curtains)
  polarAurora,

  /// 7. Buzul Kristali / Glacier Quartz (crystalline frost shimmer)
  glacierCrystal,

  /// 8. Derin Mercan / Biolume Reef (bioluminescent ocean depths)
  abyssalReef,

  /// 9. Zümrüt Orman / Emerald Canopy (golden-lime firefly sanctuary)
  emeraldCanopy,

  /// 10. Ametist Vitray / Amethyst Cathedral (refracted violet prism rain)
  amethystDusk,

  /// 11. Yakut Ocak / Crimson Forge (molten embers & ruby glow)
  crimsonForge,

  /// 12. Göksel Prizma / Celestial Nebula (starlight & astral gold)
  celestialCrown,
}

/// Localized string pair (Turkish + English).
class LocalizedText {
  const LocalizedText({required this.tr, required this.en});

  final String tr;
  final String en;

  String resolve(AppLocale locale) => locale == AppLocale.tr ? tr : en;
}

/// Integer 2D coordinate on the 8x8 Prism Forge grid.
class GridPoint {
  const GridPoint(this.x, this.y);

  final int x;
  final int y;

  @override
  bool operator ==(Object other) =>
      other is GridPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x,$y)';
}

/// A cardinal optical laser ricochet link between two aligned ★ Prism Cores.
class RefractionBeam {
  const RefractionBeam({
    required this.from,
    required this.to,
    required this.depth,
  });

  final GridPoint from;
  final GridPoint to;

  /// Cascade hop depth (1 = first jump, 2 = second ricochet, etc.).
  final int depth;
}

/// A single occupied tile on the 8x8 forge grid.
class BoardCell {
  const BoardCell({
    required this.colorIndex,
    this.isPrismCore = false,
    this.frostHits = 0,
    this.isLocked = false,
    this.isWildcard = false,
  });

  /// Palette color index (0..5) participating in 4+ Harmonic Color Resonance.
  final int colorIndex;

  /// ★ Prism Core: clearing this cell unleashes Cross-Wave + Chain-Refraction.
  final bool isPrismCore;

  /// ❄ Frosted Crystal: 1 means encased in frost (hit 1 cracks it; hit 2 clears).
  final int frostHits;

  /// 🔒 Locked Keystone: immune to ordinary line clears; breaks via Resonance,
  /// Prism Core Cross-Wave / Optical Beam, or 3x3 Quantum Nova.
  final bool isLocked;

  /// 🌈 Tempered Rainbow Wildcard Glass (forged in the Prism Anvil): matches
  /// ALL 6 colors simultaneously for 4+ Resonance and 2x2 Prism Synthesis.
  final bool isWildcard;

  BoardCell copyWith({
    int? colorIndex,
    bool? isPrismCore,
    int? frostHits,
    bool? isLocked,
    bool? isWildcard,
  }) {
    return BoardCell(
      colorIndex: colorIndex ?? this.colorIndex,
      isPrismCore: isPrismCore ?? this.isPrismCore,
      frostHits: frostHits ?? this.frostHits,
      isLocked: isLocked ?? this.isLocked,
      isWildcard: isWildcard ?? this.isWildcard,
    );
  }
}

/// A polyomino piece sitting in the 3-slot tray or the Prism Anvil slot.
class PrismPiece {
  const PrismPiece({
    required this.cells,
    required this.colorIndex,
    this.prismCellIndex = -1,
    this.isWildcard = false,
  });

  final List<GridPoint> cells;
  final int colorIndex;

  /// Index inside [cells] carrying a ★ Prism Core, or -1 if none.
  final int prismCellIndex;

  /// True once tempered for 3 turns in the Prism Anvil (iridescent wildcard).
  final bool isWildcard;

  int get cols {
    var maxX = 0;
    for (final c in cells) {
      if (c.x > maxX) maxX = c.x;
    }
    return maxX + 1;
  }

  int get rows {
    var maxY = 0;
    for (final c in cells) {
      if (c.y > maxY) maxY = c.y;
    }
    return maxY + 1;
  }

  PrismPiece copyWith({
    List<GridPoint>? cells,
    int? colorIndex,
    int? prismCellIndex,
    bool? isWildcard,
  }) {
    return PrismPiece(
      cells: cells ?? this.cells,
      colorIndex: colorIndex ?? this.colorIndex,
      prismCellIndex: prismCellIndex ?? this.prismCellIndex,
      isWildcard: isWildcard ?? this.isWildcard,
    );
  }
}

/// Pre-drop live tactical preview computed while hovering a piece over the board.
class PlacementPreview {
  const PlacementPreview({
    required this.anchor,
    required this.rowsToClear,
    required this.colsToClear,
    required this.triggersResonance,
    required this.triggeredPrisms,
    required this.frostToCrack,
    required this.locksToBreak,
    this.refractionBeams = const <RefractionBeam>[],
    this.synthesizedCores = const <GridPoint>[],
    this.synthesisQuadOrigins = const <GridPoint>[],
  });

  final GridPoint anchor;
  final List<int> rowsToClear;
  final List<int> colsToClear;
  final bool triggersResonance;
  final List<GridPoint> triggeredPrisms;
  final List<GridPoint> frostToCrack;
  final List<GridPoint> locksToBreak;
  final List<RefractionBeam> refractionBeams;
  final List<GridPoint> synthesizedCores;
  final List<GridPoint> synthesisQuadOrigins;

  bool get hasLineClear => rowsToClear.isNotEmpty || colsToClear.isNotEmpty;
  bool get hasSynthesis => synthesizedCores.isNotEmpty;
  bool get hasRefraction => refractionBeams.isNotEmpty;
}

/// Active Boss behavior on every 10th milestone Boss Stage (#10, #20, ..., #1000).
enum BossAbility {
  /// Standard non-Boss stage.
  none,

  /// Every 4 placements, chills 1 random normal block with ❄ Frost.
  frostWeaver,

  /// Every 5 placements, seals 1 random unlocked normal block with 🔒 Lock.
  sealWarden,

  /// Every 4 placements, shifts the colors of 2 random board blocks.
  prismShifter,
}

extension BossAbilityMeta on BossAbility {
  int get cooldownMoves => switch (this) {
    BossAbility.none => 0,
    BossAbility.frostWeaver => 4,
    BossAbility.sealWarden => 5,
    BossAbility.prismShifter => 4,
  };

  String get emoji => switch (this) {
    BossAbility.none => '',
    BossAbility.frostWeaver => '❄️',
    BossAbility.sealWarden => '🔒',
    BossAbility.prismShifter => '🌀',
  };

  LocalizedText get title => switch (this) {
    BossAbility.none => const LocalizedText(tr: '', en: ''),
    BossAbility.frostWeaver => const LocalizedText(
      tr: 'Buz Örücü',
      en: 'Frost Weaver',
    ),
    BossAbility.sealWarden => const LocalizedText(
      tr: 'Mühür Muhafızı',
      en: 'Seal Warden',
    ),
    BossAbility.prismShifter => const LocalizedText(
      tr: 'Prizma Aynası',
      en: 'Prism Shifter',
    ),
  };

  LocalizedText get strikeBanner => switch (this) {
    BossAbility.none => const LocalizedText(tr: '', en: ''),
    BossAbility.frostWeaver => const LocalizedText(
      tr: '❄️ BUZ ÖRÜCÜ DONDURDU!',
      en: '❄️ FROST WEAVER CHILLED A BLOCK!',
    ),
    BossAbility.sealWarden => const LocalizedText(
      tr: '🔒 MÜHÜR MUHAFIZI KİLİTLEDİ!',
      en: '🔒 SEAL WARDEN LOCKED A BLOCK!',
    ),
    BossAbility.prismShifter => const LocalizedText(
      tr: '🌀 PRİZMA AYNASI RENK KAYDIRDI!',
      en: '🌀 PRISM SHIFTER WARPED COLORS!',
    ),
  };
}

/// Detailed result of placing a piece or unleashing Quantum Nova.
class MoveOutcome {
  const MoveOutcome({
    required this.placed,
    this.pointsEarned = 0,
    this.linesCleared = 0,
    this.clearedRows = const <int>[],
    this.clearedCols = const <int>[],
    this.triggeredResonance = false,
    this.triggeredPrisms = const <GridPoint>[],
    this.refractionBeams = const <RefractionBeam>[],
    this.synthesizedCores = const <GridPoint>[],
    this.forgeTempered = false,
    this.enteredFever = false,
    this.crackedFrostCount = 0,
    this.brokenLockCount = 0,
    this.clearedCells = const <GridPoint>[],
    this.allClearBonus = false,
    this.blitzSecondsAdded = 0,
    this.bossTriggered = BossAbility.none,
    this.bossAffectedCells = const <GridPoint>[],
    this.objectiveCompleted = false,
    this.gameOver = false,
  });

  final bool placed;
  final int pointsEarned;
  final int linesCleared;
  final List<int> clearedRows;
  final List<int> clearedCols;
  final bool triggeredResonance;
  final List<GridPoint> triggeredPrisms;
  final List<RefractionBeam> refractionBeams;
  final List<GridPoint> synthesizedCores;
  final bool forgeTempered;
  final bool enteredFever;
  final int crackedFrostCount;
  final int brokenLockCount;
  final List<GridPoint> clearedCells;
  final bool allClearBonus;
  final int blitzSecondsAdded;
  final BossAbility bossTriggered;
  final List<GridPoint> bossAffectedCells;
  final bool objectiveCompleted;
  final bool gameOver;
}

/// Stage blueprint for the 1,000-stage Prizma Görevi (Prism Quest) odyssey.
class QuestStageSpec {
  const QuestStageSpec({
    required this.stageNumber,
    required this.chapterNumber,
    required this.title,
    required this.subtitle,
    required this.themeId,
    required this.targetCores,
    required this.targetFrost,
    required this.targetLocks,
    required this.initialClutter,
    required this.twoStarScore,
    required this.threeStarScore,
    this.moveLimit = 0,
    this.difficultyTier = 1,
    this.isBossStage = false,
    this.backgroundVariant = 0,
  });

  final int stageNumber;
  final int chapterNumber;
  final LocalizedText title;
  final LocalizedText subtitle;
  final PrismThemeId themeId;
  final int targetCores;
  final int targetFrost;
  final int targetLocks;
  final int initialClutter;
  final int twoStarScore;
  final int threeStarScore;

  /// Move budget (0 = unlimited for onboarding stages; >0 = tactical move limit).
  final int moveLimit;

  /// Escalating difficulty tier (1..10) influencing board density & piece weights.
  final int difficultyTier;

  /// True on every 10th milestone Boss Stage (#10, #20, ..., #1000).
  final bool isBossStage;

  /// Deterministic per-stage vibrant hue/bloom variant index.
  final int backgroundVariant;

  int get totalTargets => targetCores + targetFrost + targetLocks;

  /// Deterministic Boss behavior assigned to every 10th Boss stage.
  BossAbility get bossAbility {
    if (!isBossStage) return BossAbility.none;
    final bossOrdinal = ((stageNumber ~/ 10) - 1).abs();
    const rotation = <BossAbility>[
      BossAbility.frostWeaver,
      BossAbility.sealWarden,
      BossAbility.prismShifter,
    ];
    return rotation[bossOrdinal % rotation.length];
  }
}

/// Optimal tactical placement computed by `PrismEngine.findBestMoveHint()`.
class PrismHint {
  const PrismHint({
    required this.slotIndex,
    required this.piece,
    required this.anchor,
    required this.preview,
    required this.heuristicScore,
  });

  /// `0..2` for tray slot, `-1` for Prism Anvil slot.
  final int slotIndex;
  final PrismPiece piece;
  final GridPoint anchor;
  final PlacementPreview preview;
  final int heuristicScore;
}

/// Complete serializable mid-run board snapshot for Undo & App Resume.
class PrismRunSnapshot {
  const PrismRunSnapshot({
    required this.mode,
    required this.questStageNumber,
    required this.dailyDateKey,
    required this.score,
    required this.streak,
    required this.streakTurnsLeft,
    required this.energy,
    required this.targetCores,
    required this.collectedCores,
    required this.targetFrost,
    required this.collectedFrost,
    required this.targetLocks,
    required this.collectedLocks,
    required this.moveLimit,
    required this.movesUsed,
    required this.currentDifficultyTier,
    required this.isBossStage,
    required this.bossAbility,
    required this.bossTurnCounter,
    required this.blitzSecondsLeft,
    required this.reviveUsedInRun,
    required this.forgeCharge,
    required this.forgeUsedThisTurn,
    required this.grid,
    required this.tray,
    required this.forgedPiece,
  });

  final GameMode mode;
  final int questStageNumber;
  final String dailyDateKey;
  final int score;
  final int streak;
  final int streakTurnsLeft;
  final int energy;
  final int targetCores;
  final int collectedCores;
  final int targetFrost;
  final int collectedFrost;
  final int targetLocks;
  final int collectedLocks;
  final int moveLimit;
  final int movesUsed;
  final int currentDifficultyTier;
  final bool isBossStage;
  final BossAbility bossAbility;
  final int bossTurnCounter;
  final double blitzSecondsLeft;
  final bool reviveUsedInRun;
  final int forgeCharge;
  final bool forgeUsedThisTurn;
  final List<List<BoardCell?>> grid;
  final List<PrismPiece?> tray;
  final PrismPiece? forgedPiece;

  static Map<String, Object?> _cellToJson(BoardCell c) => <String, Object?>{
    'c': c.colorIndex,
    if (c.isPrismCore) 'p': 1,
    if (c.frostHits > 0) 'f': c.frostHits,
    if (c.isLocked) 'l': 1,
    if (c.isWildcard) 'w': 1,
  };

  static BoardCell? _cellFromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    final c = raw['c'];
    if (c is! int) return null;
    return BoardCell(
      colorIndex: c.clamp(0, 5),
      isPrismCore: raw['p'] == 1,
      frostHits: raw['f'] is int ? (raw['f']! as int).clamp(0, 2) : 0,
      isLocked: raw['l'] == 1,
      isWildcard: raw['w'] == 1,
    );
  }

  static Map<String, Object?> _pieceToJson(PrismPiece p) => <String, Object?>{
    'cells': <List<int>>[
      for (final pt in p.cells) <int>[pt.x, pt.y],
    ],
    'c': p.colorIndex,
    'p': p.prismCellIndex,
    if (p.isWildcard) 'w': 1,
  };

  static PrismPiece? _pieceFromJson(Object? raw) {
    if (raw is! Map<Object?, Object?>) return null;
    final rawCells = raw['cells'];
    if (rawCells is! List<Object?> || rawCells.isEmpty) return null;
    final pts = <GridPoint>[];
    for (final item in rawCells) {
      if (item is List<Object?> &&
          item.length >= 2 &&
          item[0] is int &&
          item[1] is int) {
        pts.add(GridPoint(item[0]! as int, item[1]! as int));
      }
    }
    if (pts.isEmpty) return null;
    return PrismPiece(
      cells: pts,
      colorIndex: raw['c'] is int ? (raw['c']! as int).clamp(0, 5) : 0,
      prismCellIndex: raw['p'] is int ? raw['p']! as int : -1,
      isWildcard: raw['w'] == 1,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'mode': mode.name,
    'questStageNumber': questStageNumber,
    'dailyDateKey': dailyDateKey,
    'score': score,
    'streak': streak,
    'streakTurnsLeft': streakTurnsLeft,
    'energy': energy,
    'targetCores': targetCores,
    'collectedCores': collectedCores,
    'targetFrost': targetFrost,
    'collectedFrost': collectedFrost,
    'targetLocks': targetLocks,
    'collectedLocks': collectedLocks,
    'moveLimit': moveLimit,
    'movesUsed': movesUsed,
    'currentDifficultyTier': currentDifficultyTier,
    'isBossStage': isBossStage,
    'bossAbility': bossAbility.name,
    'bossTurnCounter': bossTurnCounter,
    'blitzSecondsLeft': blitzSecondsLeft,
    'reviveUsedInRun': reviveUsedInRun,
    'forgeCharge': forgeCharge,
    'forgeUsedThisTurn': forgeUsedThisTurn,
    'grid': <List<Object?>>[
      for (final row in grid)
        <Object?>[for (final c in row) c == null ? null : _cellToJson(c)],
    ],
    'tray': <Object?>[
      for (final p in tray) p == null ? null : _pieceToJson(p),
    ],
    'forgedPiece': forgedPiece == null ? null : _pieceToJson(forgedPiece!),
  };

  static PrismRunSnapshot? fromJson(Map<Object?, Object?> json) {
    final rawGrid = json['grid'];
    final rawTray = json['tray'];
    if (rawGrid is! List<Object?> || rawGrid.length != 8) return null;
    if (rawTray is! List<Object?> || rawTray.length != 3) return null;

    final parsedGrid = <List<BoardCell?>>[];
    for (final rawRow in rawGrid) {
      if (rawRow is! List<Object?> || rawRow.length != 8) return null;
      parsedGrid.add(<BoardCell?>[for (final c in rawRow) _cellFromJson(c)]);
    }

    final parsedTray = <PrismPiece?>[for (final p in rawTray) _pieceFromJson(p)];
    final modeName = json['mode'] is String ? json['mode']! as String : '';
    final parsedMode = GameMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => GameMode.quest,
    );
    final bossName = json['bossAbility'] is String
        ? json['bossAbility']! as String
        : '';
    final parsedBoss = BossAbility.values.firstWhere(
      (b) => b.name == bossName,
      orElse: () => BossAbility.none,
    );

    int readInt(String k, [int fallback = 0]) =>
        json[k] is int ? json[k]! as int : fallback;

    return PrismRunSnapshot(
      mode: parsedMode,
      questStageNumber: readInt('questStageNumber', 1).clamp(1, 1000),
      dailyDateKey: json['dailyDateKey'] is String
          ? json['dailyDateKey']! as String
          : '',
      score: readInt('score'),
      streak: readInt('streak'),
      streakTurnsLeft: readInt('streakTurnsLeft'),
      energy: readInt('energy', 50).clamp(0, 100),
      targetCores: readInt('targetCores'),
      collectedCores: readInt('collectedCores'),
      targetFrost: readInt('targetFrost'),
      collectedFrost: readInt('collectedFrost'),
      targetLocks: readInt('targetLocks'),
      collectedLocks: readInt('collectedLocks'),
      moveLimit: readInt('moveLimit'),
      movesUsed: readInt('movesUsed'),
      currentDifficultyTier: readInt('currentDifficultyTier', 1).clamp(1, 10),
      isBossStage: json['isBossStage'] == true,
      bossAbility: parsedBoss,
      bossTurnCounter: readInt('bossTurnCounter'),
      blitzSecondsLeft: json['blitzSecondsLeft'] is num
          ? (json['blitzSecondsLeft']! as num).toDouble().clamp(0.0, 99.0)
          : 90.0,
      reviveUsedInRun: json['reviveUsedInRun'] == true,
      forgeCharge: readInt('forgeCharge').clamp(0, 3),
      forgeUsedThisTurn: json['forgeUsedThisTurn'] == true,
      grid: parsedGrid,
      tray: parsedTray,
      forgedPiece: _pieceFromJson(json['forgedPiece']),
    );
  }
}
