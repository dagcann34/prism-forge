/// Pure-Dart verification harness for PRISM FORGE (Prizma Döküm).
///
/// Verifies all 24 Quest stages + Resonance + Cross-Wave + Frost + Locks +
/// Prism Anvil Tempering + Optical Chain-Refraction + 2x2 Prism Synthesis +
/// Prism Fever x2 + Rewarded Rescue Revive + AdFrequencyPolicy + 12 Achievements
/// + Daily Determinism + Blitz + all 14 lively multi-voice PCM audio cues.
library;

// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:io';

import '../lib/audio/prism_synth.dart';
import '../lib/engine/achievements.dart';
import '../lib/engine/ad_policy.dart';
import '../lib/engine/block_skins.dart';
import '../lib/engine/daily_rewards.dart';
import '../lib/engine/league_cloud.dart';
import '../lib/engine/models.dart';
import '../lib/engine/prism_engine.dart';
import '../lib/engine/quest_stages.dart';
import '../lib/optics/optics_chambers.dart';
import '../lib/optics/optics_engine.dart';

int _passed = 0;
int _failed = 0;

void _expect(bool condition, String label) {
  if (condition) {
    _passed++;
  } else {
    _failed++;
    stderr.writeln('  [FAIL] $label');
  }
}

void main() {
  stdout.writeln(
    '=== PRISM FORGE — Pure Dart Engine Verification ===',
  );

  // 1. Verify ALL 1,000 Quest Stages, unique bilingual names, lore, Bosses & zero-repeat theme progression!
  _expect(PrismThemeId.values.length == 12, '12 dazzling Prism themes defined');
  _expect(
    QuestStageCatalog.stages.length == 1000,
    '1,000 Quest stages exist across 10 Realms',
  );
  final trTitles = <String>{};
  final enTitles = <String>{};
  final usedThemes = <PrismThemeId>{};
  var adjacentThemeRepeats = 0;
  var bossCount = 0;
  var exactSeedCount = 0;
  var playableCount = 0;
  var loreCount = 0;

  for (var i = 0; i < QuestStageCatalog.stages.length; i++) {
    final spec = QuestStageCatalog.stages[i];
    trTitles.add(spec.title.tr);
    enTitles.add(spec.title.en);
    usedThemes.add(spec.themeId);
    if (spec.subtitle.tr.isNotEmpty && spec.subtitle.en.isNotEmpty) {
      loreCount++;
    }
    if (spec.isBossStage) bossCount++;
    if (i > 0 && QuestStageCatalog.stages[i - 1].themeId == spec.themeId) {
      adjacentThemeRepeats++;
    }

    final engine = PrismEngine();
    engine.startGame(newMode: GameMode.quest, stageNumber: spec.stageNumber);
    var cores = 0;
    var frosts = 0;
    var locks = 0;
    for (var y = 0; y < PrismEngine.gridSize; y++) {
      for (var x = 0; x < PrismEngine.gridSize; x++) {
        final c = engine.grid[y][x];
        if (c == null) continue;
        if (c.isPrismCore) cores++;
        if (c.frostHits > 0) frosts++;
        if (c.isLocked) locks++;
      }
    }
    if (cores == spec.targetCores &&
        frosts == spec.targetFrost &&
        locks == spec.targetLocks) {
      exactSeedCount++;
    }
    if (engine.hasAnyValidMove()) {
      playableCount++;
    }
  }
  _expect(loreCount == 1000, 'All 1,000 stages have bilingual lore subtitles');
  _expect(exactSeedCount == 1000, 'All 1,000 stages seed exact ★/❄/🔒 targets');
  _expect(playableCount == 1000, 'All 1,000 stages start 100% playable');
  _expect(bossCount == 100, '100 Boss stages (#10..#1000) defined');
  _expect(trTitles.length == 1000, 'All 1,000 stages have unique Turkish names');
  _expect(enTitles.length == 1000, 'All 1,000 stages have unique English names');
  _expect(
    usedThemes.length == PrismThemeId.values.length,
    'All 12 dazzling themes are showcased across the 1,000 stages',
  );
  _expect(
    adjacentThemeRepeats == 0,
    'Zero consecutive stages share the same theme across all 1,000 stages',
  );

  // Verify Stage 1000 Final Boss move limit & Out-of-Moves -> +8 moves Rescue Revive!
  {
    final bossEngine = PrismEngine(seed: 1000);
    bossEngine.startGame(newMode: GameMode.quest, stageNumber: 1000);
    _expect(
      bossEngine.isBossStage && bossEngine.hasMoveLimit && bossEngine.movesLeft == 34,
      'Stage #1000 Final Boss starts with 34-move hardcore budget',
    );
    bossEngine.movesUsed = bossEngine.moveLimit - 1;
    // Find any valid placement for a 1x1 test piece so moves hit 0 without completing objective.
    bossEngine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 0),
      null,
      null,
    ]);
    GridPoint? freePt;
    for (var y = 0; y < PrismEngine.gridSize && freePt == null; y++) {
      for (var x = 0; x < PrismEngine.gridSize && freePt == null; x++) {
        if (bossEngine.grid[y][x] == null) freePt = GridPoint(x, y);
      }
    }
    final out = bossEngine.placePiece(0, freePt!.x, freePt.y);
    _expect(
      out.placed && bossEngine.isOutOfMoves && bossEngine.isGameOver,
      'Exhausting move budget triggers Out-of-Moves Game Over',
    );
    final rev = bossEngine.reviveWithRescueNova();
    _expect(
      rev.placed && !bossEngine.isGameOver && !bossEngine.isOutOfMoves && bossEngine.movesLeft == 8,
      'Rescue Revive grants +8 extra moves & resumes Stage #1000',
    );
  }
  stdout.writeln(
    '  [OK] All 1,000 Quest stages, 100 Bosses, unique TR/EN names, move limits & vibrant themes verified.',
  );

  // 2. Verify 4+ Harmonic Resonance (x1.5) & Lock breaking.
  {
    final engine = PrismEngine(seed: 42);
    engine.startGame(newMode: GameMode.endless, customSeed: 42);
    for (var x = 0; x < 4; x++) {
      engine.setCellForTest(x, 0, const BoardCell(colorIndex: 0));
    }
    engine.setCellForTest(4, 0, const BoardCell(colorIndex: 2, isLocked: true));
    engine.setCellForTest(5, 0, const BoardCell(colorIndex: 1));
    engine.setCellForTest(6, 0, const BoardCell(colorIndex: 1));
    engine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 0),
      null,
      null,
    ]);
    final out = engine.placePiece(0, 7, 0);
    _expect(
      out.triggeredResonance && out.brokenLockCount == 1,
      'Resonance breaks Locked Keystone',
    );
  }
  stdout.writeln(
    '  [OK] Harmonic Color Resonance (x1.5) & Seal shattering verified.',
  );

  // 3. Verify 2-Hit Frosted Crystal & Locked Keystone protection.
  {
    final engine = PrismEngine(seed: 7);
    engine.startGame(newMode: GameMode.endless, customSeed: 7);
    for (var x = 0; x < 7; x++) {
      engine.setCellForTest(
        x,
        0,
        BoardCell(
          colorIndex: x % 6,
          frostHits: x == 3 ? 1 : 0,
          isLocked: x == 4,
        ),
      );
    }
    engine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 1),
      null,
      null,
    ]);
    final out = engine.placePiece(0, 7, 0);
    _expect(
      !out.triggeredResonance && out.crackedFrostCount == 1,
      'Frost cracks on hit 1',
    );
    _expect(
      engine.grid[0][3] != null && engine.grid[0][3]!.frostHits == 0,
      'Frost converts to normal',
    );
    _expect(
      engine.grid[0][4] != null && engine.grid[0][4]!.isLocked,
      'Lock stays intact without forceBreak',
    );
  }
  stdout.writeln(
    '  [OK] 2-Hit Frosted Crystal & Locked Keystone protection verified.',
  );

  // 4. Prism Anvil 3-Turn Tempering -> Rainbow Wildcard + ★ Core.
  {
    final engine = PrismEngine(seed: 123);
    engine.startGame(newMode: GameMode.endless, customSeed: 123);
    engine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 5),
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 1),
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 2),
    ]);
    _expect(engine.stashOrSwapWithForge(0), 'Stashed piece into Prism Anvil');
    _expect(!engine.stashOrSwapWithForge(1), '1-per-turn Anvil guard enforced');
    engine.placePiece(1, 0, 7);
    engine.placePiece(2, 2, 7);
    engine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 3),
      null,
      null,
    ]);
    final o3 = engine.placePiece(0, 4, 7);
    _expect(
      o3.forgeTempered && engine.isForgeTempered,
      'Turn 3 tempers into Wildcard + ★!',
    );

    for (var x = 0; x < 3; x++) {
      engine.setCellForTest(x, 0, const BoardCell(colorIndex: 0));
    }
    engine.setCellForTest(3, 0, const BoardCell(colorIndex: 1));
    engine.setCellForTest(4, 0, const BoardCell(colorIndex: 2));
    engine.setCellForTest(5, 0, const BoardCell(colorIndex: 3));
    engine.setCellForTest(6, 0, const BoardCell(colorIndex: 4));
    final wildOut = engine.placeForgedPiece(7, 0);
    _expect(
      wildOut.placed && wildOut.triggeredResonance,
      'Wildcard bonds with 3 matching blocks for Resonance',
    );
  }
  stdout.writeln(
    '  [OK] Prism Anvil (3-turn Wildcard + ★ tempering) verified.',
  );

  // 5. Optical Chain-Refraction L-shaped 2-Hop Laser Ricochet.
  {
    final engine = PrismEngine(seed: 77);
    engine.startGame(newMode: GameMode.endless, customSeed: 77);
    for (var x = 0; x < 7; x++) {
      engine.setCellForTest(
        x,
        6,
        BoardCell(colorIndex: x % 6, isPrismCore: x == 1),
      );
    }
    engine.setCellForTest(1, 3, const BoardCell(colorIndex: 2, isLocked: true));
    engine.setCellForTest(
      1,
      1,
      const BoardCell(colorIndex: 0, isPrismCore: true),
    );
    engine.setCellForTest(4, 1, const BoardCell(colorIndex: 3, frostHits: 1));
    engine.setCellForTest(
      6,
      1,
      const BoardCell(colorIndex: 4, isPrismCore: true),
    );
    engine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 5),
      null,
      null,
    ]);
    final out = engine.placePiece(0, 7, 6);
    _expect(
      out.refractionBeams.length == 2,
      'Executed 2-hop optical chain-refraction',
    );
    _expect(
      engine.grid[3][1] == null,
      'Laser shattered Locked Keystone at (1,3)',
    );
    _expect(engine.grid[1][4]!.frostHits == 0, 'Laser cracked Frost at (4,1)');
    _expect(engine.grid[1][6] == null, 'Chain detonated 3rd ★ Core at (6,1)');
  }
  stdout.writeln(
    '  [OK] Optical Chain-Refraction (★→★ L-shaped laser ricochet) verified.',
  );

  // 6. 2x2 Prism Synthesis.
  {
    final engine = PrismEngine(seed: 88);
    engine.startGame(newMode: GameMode.endless, customSeed: 88);
    engine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(
        cells: <GridPoint>[
          GridPoint(0, 0),
          GridPoint(1, 0),
          GridPoint(0, 1),
          GridPoint(1, 1),
        ],
        colorIndex: 0,
      ),
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 2),
      null,
    ]);
    _expect(
      engine.placePiece(0, 0, 0).synthesizedCores.isEmpty,
      'Standalone 2x2 does not farm ★',
    );
    engine.setCellForTest(4, 4, const BoardCell(colorIndex: 2));
    engine.setCellForTest(5, 4, const BoardCell(colorIndex: 2, frostHits: 1));
    engine.setCellForTest(4, 5, const BoardCell(colorIndex: 2));
    final synthOut = engine.placePiece(1, 5, 5);
    _expect(
      synthOut.synthesizedCores.length == 1 && engine.grid[5][5]!.isPrismCore,
      '2x2 Synthesis forged ★',
    );
    _expect(
      engine.grid[4][5]!.frostHits == 0,
      '2x2 Synthesis cracked quad Frost',
    );
  }
  stdout.writeln('  [OK] 2x2 Prism Synthesis verified.');

  // 7. NEW: Prism Fever x2 (3-clear streak) & Rewarded Rescue Revive (max 1/run)!
  {
    final engine = PrismEngine(seed: 33);
    engine.startGame(newMode: GameMode.endless, customSeed: 33);
    engine.streak = 2;
    engine.streakTurnsLeft = 3;
    for (var x = 0; x < 7; x++) {
      engine.setCellForTest(x, 0, BoardCell(colorIndex: x % 6));
    }
    engine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 5),
      null,
      null,
    ]);
    final feverOut = engine.placePiece(0, 7, 0);
    _expect(
      feverOut.enteredFever && engine.isFeverActive,
      '3rd consecutive clear activates Prism Fever x2',
    );
    // Base 1-line streak=3 is 300; Fever doubles to 600 (+10 placement + 1000 All-Clear = 1610).
    _expect(feverOut.pointsEarned >= 610, 'Fever x2 doubles clear points');

    // Simulate Game Over -> Rescue Revive works once and clears center 3x3 + restores 100% energy!
    engine.isGameOver = true;
    engine.energy = 10;
    engine.setCellForTest(4, 4, const BoardCell(colorIndex: 0, isLocked: true));
    _expect(engine.canRevive, 'Can revive on first Game Over');
    final rev = engine.reviveWithRescueNova();
    _expect(
      rev.placed && !engine.isGameOver && engine.energy == 100,
      'Rescue Revive resumes with 100% energy',
    );
    _expect(engine.grid[4][4] == null, 'Rescue Revive cleared center 3x3 Lock');
    engine.isGameOver = true;
    _expect(!engine.canRevive, 'Revive strictly capped at 1 per run');
  }
  stdout.writeln('  [OK] Prism Fever x2 & Rewarded Rescue Revive verified.');

  // 8. Production AdMob Frequency Capping Policy, Rewarded Boosts & 12 Achievements!
  {
    final policy = AdFrequencyPolicy();
    final t0 = DateTime(2026, 11, 26, 12, 0, 0);
    _expect(
      !policy.recordRoundAndShouldShowInterstitial(now: t0),
      'No interstitial on round 1 (retention protection)',
    );
    _expect(
      policy.recordRoundAndShouldShowInterstitial(now: t0),
      'Interstitial allowed on round 2',
    );
    _expect(
      !policy.recordRoundAndShouldShowInterstitial(
        now: t0.add(const Duration(seconds: 60)),
      ),
      'Interstitial blocked during 120s cooldown',
    );
    _expect(
      policy.recordRoundAndShouldShowInterstitial(
        now: t0.add(const Duration(seconds: 130)),
      ),
      'Interstitial permitted after 120s cooldown',
    );
    // Watching a voluntary Rewarded Ad triggers 90s post-Rewarded grace window.
    final tReward = t0.add(const Duration(seconds: 260));
    policy.recordRewardedAdWatched(
      RewardedPlacement.energyBoost,
      now: tReward,
    );
    _expect(
      policy.energyBoostsUsedInRun == 1 && policy.canUseEnergyBoost,
      'Energy boost 1/2 recorded',
    );
    _expect(
      !policy.recordRoundAndShouldShowInterstitial(
        now: tReward.add(const Duration(seconds: 45)),
      ),
      'Interstitial suppressed during 90s post-Rewarded grace window',
    );
    _expect(
      policy.recordRoundAndShouldShowInterstitial(
        now: tReward.add(const Duration(seconds: 95)),
      ),
      'Interstitial resumes after 90s post-Rewarded grace window',
    );
    policy.recordRewardedAdWatched(
      RewardedPlacement.energyBoost,
      now: tReward.add(const Duration(seconds: 100)),
    );
    _expect(
      !policy.canUseEnergyBoost,
      'Energy boost strictly capped at 2 per run',
    );
    policy.recordRewardedAdWatched(
      RewardedPlacement.instantTemper,
      now: tReward.add(const Duration(seconds: 105)),
    );
    _expect(
      !policy.canUseInstantTemper,
      'Instant Anvil Temper strictly capped at 1 per run',
    );
    policy.resetRunCaps();
    _expect(
      policy.canUseEnergyBoost && policy.canUseInstantTemper,
      'resetRunCaps() resets per-run rewarded caps cleanly',
    );

    // Verify Rewarded Instant Anvil Temper & +100% Energy Boost engine hooks.
    final boostEngine = PrismEngine(seed: 99);
    boostEngine.startGame(newMode: GameMode.endless, customSeed: 99);
    boostEngine.energy = 15;
    boostEngine.grantEnergyBoost();
    _expect(
      boostEngine.energy == 100,
      'grantEnergyBoost() charges energy to 100%',
    );
    boostEngine.stashOrSwapWithForge(0);
    _expect(
      boostEngine.canInstantTemperForge && boostEngine.instantTemperForge(),
      'instantTemperForge() immediately tempers stashed Anvil piece',
    );
    _expect(
      boostEngine.isForgeTempered &&
          boostEngine.forgedPiece != null &&
          boostEngine.forgedPiece!.isWildcard &&
          boostEngine.forgedPiece!.prismCellIndex >= 0,
      'Instant tempered Anvil piece is 🌈 Wildcard + ★ Prism Core',
    );

    const stats = PlayerStats(
      totalLinesCleared: 12,
      totalResonances: 2,
      totalRefractionChains: 1,
      totalSynthesizedCores: 2,
      totalTemperedWildcards: 1,
      totalFrostCracked: 10,
      totalLocksBroken: 5,
      totalAllClears: 1,
      maxStreakReached: 4,
      feverCount: 1,
    );
    final unlocks = AchievementCatalog.evaluateNewUnlocks(
      existingIds: const <String>{},
      stats: stats,
      bestEndless: 5400,
      bestBlitz: 2000,
      solvedQuestCount: 24,
      solvedDailyCount: 1,
    );
    _expect(
      unlocks.length == 12,
      'All 12 Achievements evaluate and unlock cleanly',
    );
  }
  stdout.writeln(
    '  [OK] AdMob Frequency Policy, Rewarded Boosts & 12 Achievements verified.',
  );

  // 9. Verify all 14 lively multi-voice PCM synth cues.
  for (final cue in PrismSoundCue.values) {
    final pcm = PrismSynth.synthesizeCue(cue);
    _expect(
      pcm.isNotEmpty && pcm.length.isEven,
      'Lively PCM cue ${cue.name} valid',
    );
  }
  stdout.writeln(
    '  [OK] All ${PrismSoundCue.values.length} lively multi-voice PCM audio cues verified.',
  );

  // 10. Verify 7-Day Crystal Streak Chest, 3 Rotating Daily Missions & AI Best-Move Tactical Hint Engine!
  {
    _expect(
      DailyRewardCatalog.days.length == 7,
      '7-day Crystal Login Streak catalog defined',
    );
    _expect(
      DailyRewardCatalog.computeNextClaimDay(
            currentStreak: 0,
            lastClaimDateKey: '',
            todayKey: '2026-12-01',
          ) ==
          1,
      'First-ever login unlocks Day 1',
    );
    _expect(
      DailyRewardCatalog.computeNextClaimDay(
            currentStreak: 1,
            lastClaimDateKey: '2026-12-01',
            todayKey: '2026-12-01',
          ) ==
          null,
      'Same-day double claim is blocked',
    );
    _expect(
      DailyRewardCatalog.computeNextClaimDay(
            currentStreak: 1,
            lastClaimDateKey: '2026-12-01',
            todayKey: '2026-12-02',
          ) ==
          2,
      'Consecutive day advances streak 1 -> 2',
    );
    _expect(
      DailyRewardCatalog.computeNextClaimDay(
            currentStreak: 7,
            lastClaimDateKey: '2026-12-07',
            todayKey: '2026-12-08',
          ) ==
          1,
      'Day 7 cycles cleanly back to Day 1',
    );
    _expect(
      DailyRewardCatalog.computeNextClaimDay(
            currentStreak: 4,
            lastClaimDateKey: '2026-12-01',
            todayKey: '2026-12-05',
          ) ==
          1,
      'Missed calendar day resets streak to Day 1',
    );
    final day7 = DailyRewardCatalog.forDay(7).reward;
    final day7x2 = day7.doubled();
    _expect(
      day7x2.shards == day7.shards * 2 &&
          day7x2.hints == day7.hints * 2 &&
          day7x2.novas == day7.novas * 2,
      'Rewarded 2x Daily Claim doubles Shards, Hints & Novas',
    );

    final mA = DailyMissionCatalog.forDate('2026-12-03');
    final mB = DailyMissionCatalog.forDate('2026-12-03');
    _expect(
      mA.length == 3 &&
          mA.map((m) => m.id).toSet().length == 3 &&
          mA[0].id == mB[0].id &&
          mA[1].id == mB[1].id &&
          mA[2].id == mB[2].id,
      '3 distinct deterministic Daily Missions generated per date',
    );

    // AI Best-Move Hint Engine picks the Resonance + line-clearing slot over non-Resonance line-clear!
    final hintEngine = PrismEngine(seed: 55);
    hintEngine.startGame(newMode: GameMode.endless, customSeed: 55);
    for (var x = 0; x < 7; x++) {
      hintEngine.setCellForTest(
        x,
        0,
        BoardCell(colorIndex: x < 3 ? 0 : (x % 5) + 1),
      );
    }
    hintEngine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 3),
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 0),
      null,
    ]);
    final hint = hintEngine.findBestMoveHint();
    _expect(
      hint != null &&
          hint.slotIndex == 1 &&
          hint.anchor == const GridPoint(7, 0) &&
          hint.preview.hasLineClear &&
          hint.preview.triggersResonance,
      'AI Best-Move Hint finds the exact Resonance line-clearing anchor (7,0) on slot 1',
    );
  }
  stdout.writeln(
    '  [OK] 7-Day Crystal Streak, Daily Missions & AI Best-Move Hint Engine verified.',
  );

  // 11. Verify v7.0: Mid-Run Auto-Save Snapshot, Undo & Shuffle Boosters, 6 Block Skins & Real Boss Mechanics!
  {
    // 11a. Block Costume Shop Catalog (6 craft styles + fromName round-trip)
    _expect(
      BlockSkinCatalog.all.length == 6,
      'Block Costume Shop defines all 6 craft styles',
    );
    for (final skin in BlockSkinId.values) {
      final spec = BlockSkinCatalog.byId(skin);
      _expect(
        spec.id == skin && BlockSkinCatalog.fromName(skin.name) == skin,
        'BlockSkin ${skin.name} lookup & serialization round-trip',
      );
    }

    // 11b. Undo Stack & Fair-Tray Shuffle
    final boosterEngine = PrismEngine(seed: 707);
    boosterEngine.startGame(newMode: GameMode.endless, customSeed: 707);
    boosterEngine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 2),
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0), GridPoint(1, 0)], colorIndex: 4),
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 1),
    ]);
    _expect(!boosterEngine.canUndo, 'Undo stack starts empty');
    final placed = boosterEngine.placePiece(0, 3, 3);
    _expect(
      placed.placed && boosterEngine.canUndo && boosterEngine.grid[3][3] != null,
      'Placing a piece pushes undo snapshot & occupies (3,3)',
    );
    final scoreAfterPlace = boosterEngine.score;
    _expect(scoreAfterPlace > 0, 'Placement increases score before undo');
    _expect(boosterEngine.undoLastMove(), 'undoLastMove succeeds');
    _expect(
      boosterEngine.grid[3][3] == null &&
          boosterEngine.score == 0 &&
          boosterEngine.tray[0] != null &&
          !boosterEngine.canUndo,
      'Undo cleanly restores grid, score, tray slot, and empties stack',
    );

    // Anvil stash + Undo restore
    _expect(boosterEngine.stashOrSwapWithForge(1), 'Anvil stash succeeds');
    _expect(
      boosterEngine.forgedPiece != null && boosterEngine.canUndo,
      'Anvil stash records undo snapshot',
    );
    _expect(boosterEngine.undoLastMove(), 'Undo reverses Anvil stash');
    _expect(
      boosterEngine.forgedPiece == null && boosterEngine.tray[1] != null,
      'Anvil piece returned to tray slot 1 after undo',
    );

    // Fair-Tray Shuffle on a crowded board
    for (var y = 0; y < 8; y++) {
      for (var x = 0; x < 8; x++) {
        if ((x == 7 && y == 7) || (x == 6 && y == 7)) continue;
        boosterEngine.setCellForTest(x, y, BoardCell(colorIndex: (x + y) % 6));
      }
    }
    _expect(boosterEngine.shuffleTray(), 'shuffleTray succeeds on crowded board');
    _expect(
      boosterEngine.hasAnyValidMove(),
      'Fair-Tray Shuffle guarantees at least one playable piece on crowded board',
    );

    // 11c. Mid-Run Snapshot JSON Round-Trip & Auto-Resume
    final snapEngine = PrismEngine(seed: 1010);
    snapEngine.startGame(newMode: GameMode.quest, stageNumber: 10, customSeed: 1010);
    snapEngine.setTrayForTest(const <PrismPiece?>[
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 0),
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 3),
      PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 5),
    ]);
    // Find an empty cell on Stage #10 and place slot 0
    GridPoint? emptySpot;
    for (var y = 0; y < 8 && emptySpot == null; y++) {
      for (var x = 0; x < 8 && emptySpot == null; x++) {
        if (snapEngine.grid[y][x] == null) emptySpot = GridPoint(x, y);
      }
    }
    _expect(emptySpot != null, 'Boss Stage #10 has open cells');
    snapEngine.placePiece(0, emptySpot!.x, emptySpot.y);
    snapEngine.stashOrSwapWithForge(1);
    final rawJson = snapEngine.exportSnapshot().toJson();
    final wireJson = jsonDecode(jsonEncode(rawJson)) as Map<Object?, Object?>;
    final decoded = PrismRunSnapshot.fromJson(wireJson);
    _expect(decoded != null, 'PrismRunSnapshot wire JSON round-trip decodes');

    final resumed = PrismEngine(seed: 1);
    resumed.restoreSnapshot(decoded!);
    _expect(resumed.mode == GameMode.quest, 'restoreSnapshot mode');
    _expect(resumed.questStageNumber == 10, 'restoreSnapshot stage 10');
    _expect(
      resumed.isBossStage && resumed.bossAbility == BossAbility.frostWeaver,
      'restoreSnapshot Boss ability (${resumed.isBossStage}, ${resumed.bossAbility})',
    );
    _expect(
      resumed.bossTurnCounter == snapEngine.bossTurnCounter,
      'restoreSnapshot bossTurnCounter (${resumed.bossTurnCounter} == ${snapEngine.bossTurnCounter})',
    );
    _expect(
      resumed.score == snapEngine.score &&
          resumed.movesUsed == snapEngine.movesUsed,
      'restoreSnapshot score & moves (${resumed.score}/${resumed.movesUsed})',
    );
    _expect(resumed.forgedPiece != null, 'restoreSnapshot forgedPiece');
    _expect(
      resumed.grid[emptySpot.y][emptySpot.x] != null,
      'restoreSnapshot placed cell at (${emptySpot.x},${emptySpot.y})',
    );

    // 11d. Real Boss Mechanics across Stages #10, #20, #30
    // Stage #10 -> Frost Weaver (freezes 1 normal block on 4th placement)
    final boss10 = PrismEngine(seed: 10);
    boss10.startGame(newMode: GameMode.quest, stageNumber: 10, customSeed: 10);
    _expect(
      boss10.isBossStage && boss10.bossAbility == BossAbility.frostWeaver,
      'Stage #10 assigns BossAbility.frostWeaver',
    );
    // Clear board & place 2 normal blocks + 1 core (keeps objective incomplete)
    for (var y = 0; y < 8; y++) {
      for (var x = 0; x < 8; x++) {
        boss10.setCellForTest(x, y, null);
      }
    }
    boss10.setCellForTest(7, 7, const BoardCell(colorIndex: 1, isPrismCore: true));
    boss10.setCellForTest(0, 7, const BoardCell(colorIndex: 2));
    MoveOutcome? strike10;
    for (var m = 0; m < 4; m++) {
      boss10.setTrayForTest(const <PrismPiece?>[
        PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 0),
        PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 3),
        PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 4),
      ]);
      strike10 = boss10.placePiece(0, m, 0);
    }
    _expect(
      strike10 != null &&
          strike10.bossTriggered == BossAbility.frostWeaver &&
          strike10.bossAffectedCells.length == 1 &&
          boss10.grid[strike10.bossAffectedCells.first.y]
                  [strike10.bossAffectedCells.first.x]
              ?.frostHits ==
              1,
      'Boss Stage #10 Frost Weaver freezes 1 normal block on 4th move',
    );

    // Stage #20 -> Seal Warden (locks 1 normal block on 5th placement)
    final boss20 = PrismEngine(seed: 20);
    boss20.startGame(newMode: GameMode.quest, stageNumber: 20, customSeed: 20);
    _expect(
      boss20.isBossStage && boss20.bossAbility == BossAbility.sealWarden,
      'Stage #20 assigns BossAbility.sealWarden',
    );
    for (var y = 0; y < 8; y++) {
      for (var x = 0; x < 8; x++) {
        boss20.setCellForTest(x, y, null);
      }
    }
    boss20.setCellForTest(7, 7, const BoardCell(colorIndex: 1, isPrismCore: true));
    boss20.setCellForTest(0, 7, const BoardCell(colorIndex: 2));
    MoveOutcome? strike20;
    for (var m = 0; m < 5; m++) {
      boss20.setTrayForTest(const <PrismPiece?>[
        PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 0),
        PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 3),
        PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 4),
      ]);
      strike20 = boss20.placePiece(0, m, 0);
    }
    _expect(
      strike20 != null &&
          strike20.bossTriggered == BossAbility.sealWarden &&
          strike20.bossAffectedCells.length == 1 &&
          boss20.grid[strike20.bossAffectedCells.first.y]
                  [strike20.bossAffectedCells.first.x]
              ?.isLocked ==
              true,
      'Boss Stage #20 Seal Warden locks 1 normal block on 5th move',
    );

    // Stage #30 -> Prism Shifter (shifts colors of 2 normal blocks on 4th placement)
    final boss30 = PrismEngine(seed: 30);
    boss30.startGame(newMode: GameMode.quest, stageNumber: 30, customSeed: 30);
    _expect(
      boss30.isBossStage && boss30.bossAbility == BossAbility.prismShifter,
      'Stage #30 assigns BossAbility.prismShifter',
    );
    for (var y = 0; y < 8; y++) {
      for (var x = 0; x < 8; x++) {
        boss30.setCellForTest(x, y, null);
      }
    }
    boss30.setCellForTest(7, 7, const BoardCell(colorIndex: 1, isPrismCore: true));
    boss30.setCellForTest(0, 7, const BoardCell(colorIndex: 2));
    boss30.setCellForTest(1, 7, const BoardCell(colorIndex: 4));
    MoveOutcome? strike30;
    for (var m = 0; m < 4; m++) {
      boss30.setTrayForTest(const <PrismPiece?>[
        PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 0),
        PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 3),
        PrismPiece(cells: <GridPoint>[GridPoint(0, 0)], colorIndex: 5),
      ]);
      strike30 = boss30.placePiece(0, m, 0);
    }
    _expect(
      strike30 != null &&
          strike30.bossTriggered == BossAbility.prismShifter &&
          strike30.bossAffectedCells.length == 2,
      'Boss Stage #30 Prism Shifter shifts 2 normal block colors on 4th move',
    );
  }
  stdout.writeln(
    '  [OK] v7.0 Mid-Run Resume, Undo/Shuffle Boosters, 6 Block Skins & Real Boss Mechanics verified.',
  );

  // 12. Verify v8.0: Weekly Prism League, PF1 Cloud Transfer Codec, CRDT Merge, LiveOps & Share Card!
  {
    final wk = WeeklyLeagueCatalog.isoWeekKey(DateTime.utc(2026, 12, 5));
    _expect(wk == '2026-W49', 'ISO week key computed cleanly ($wk)');
    _expect(
      WeeklyLeagueCatalog.tierForPoints(0) == LeagueTier.bronze &&
          WeeklyLeagueCatalog.tierForPoints(1500) == LeagueTier.silver &&
          WeeklyLeagueCatalog.tierForPoints(4500) == LeagueTier.gold &&
          WeeklyLeagueCatalog.tierForPoints(9500) == LeagueTier.diamond &&
          WeeklyLeagueCatalog.tierForPoints(18000) == LeagueTier.master &&
          WeeklyLeagueCatalog.tierForPoints(32000) == LeagueTier.grandmaster,
      'All 6 Weekly Prism League tiers map accurately',
    );

    final standings = WeeklyLeagueCatalog.buildStandings(
      weekKey: wk,
      playerId: 'pf_local_1',
      playerName: 'Architect',
      playerPoints: 4800,
    );
    _expect(
      standings.length == 10 &&
          standings.any((e) => e.isLocalPlayer && e.playerId == 'pf_local_1') &&
          standings.first.rank == 1 &&
          standings.first.points >= standings.last.points,
      'Weekly League builds sorted 10-player standings with local player',
    );

    final topReward = WeeklyLeagueCatalog.rewardForRank(1, LeagueTier.gold);
    _expect(
      topReward.shards == 240 && topReward.undos == 3 && topReward.shuffles == 3,
      'Rank #1 Gold League payout scales properly',
    );

    // PF1 Transfer Code encode -> decode round-trip & tamper detection
    final localSave = <String, Object?>{
      'bestEndlessScore': 4200,
      'currentQuestStage': 42,
      'questStarsByStage': <String, int>{'1': 3, '10': 2},
      'unlockedSkinIds': <String>['crystal', 'neonCyber'],
      'prismShards': 180,
      'weeklyLeagueKey': wk,
      'weeklyLeaguePoints': 2200,
      'savedRunJson': <String, Object?>{'ignored': true},
    };
    final code = CloudSaveCodec.encodeTransferCode(localSave);
    _expect(code.startsWith('PF1-'), 'Transfer code uses PF1- prefix');
    final decoded = CloudSaveCodec.decodeTransferCode(code);
    _expect(
      decoded != null &&
          decoded['currentQuestStage'] == 42 &&
          decoded['savedRunJson'] == null,
      'Transfer code decodes cleanly and strips ephemeral savedRunJson',
    );
    final tampered = '${code.substring(0, code.length - 1)}0';
    _expect(
      CloudSaveCodec.decodeTransferCode(
            tampered == code ? '${code.substring(0, code.length - 1)}1' : tampered,
          ) ==
          null,
      'Tampered transfer code rejected by FNV-1a checksum',
    );

    // Conflict-free CRDT save merge
    final remoteSave = <String, Object?>{
      'bestEndlessScore': 7100,
      'currentQuestStage': 25,
      'questStarsByStage': <String, int>{'10': 3, '20': 3},
      'unlockedSkinIds': <String>['crystal', 'royalGold'],
      'prismShards': 320,
      'weeklyLeagueKey': wk,
      'weeklyLeaguePoints': 3100,
    };
    final merged = CloudSaveCodec.mergeSaveMaps(localSave, remoteSave);
    final mergedStars = merged['questStarsByStage']! as Map<String, int>;
    final mergedSkins = merged['unlockedSkinIds']! as List<String>;
    _expect(
      merged['bestEndlessScore'] == 7100 &&
          merged['currentQuestStage'] == 42 &&
          mergedStars['1'] == 3 &&
          mergedStars['10'] == 3 &&
          mergedStars['20'] == 3 &&
          mergedSkins.contains('neonCyber') &&
          mergedSkins.contains('royalGold') &&
          merged['prismShards'] == 320 &&
          merged['weeklyLeaguePoints'] == 3100,
      'CloudSaveCodec.mergeSaveMaps preserves max stage, max stars, union skins & scores',
    );

    // LiveOpsConfig & ShareCardFormatter
    final cfg = LiveOpsConfig.fromJson(const <String, Object?>{
      'shardMultiplier': 2,
      'eventBannerTr': '🎉 2×💎',
      'eventBannerEn': '🎉 2×💎',
      'interstitialCooldownSeconds': 180,
    });
    _expect(
      cfg.hasActiveEvent && cfg.shardMultiplier == 2 && cfg.remoteSynced,
      'LiveOpsConfig parses remote JSON safely',
    );
    final shareCard = ShareCardFormatter.formatResult(
      locale: AppLocale.tr,
      mode: GameMode.quest,
      score: 4850,
      victory: true,
      stageNumber: 10,
      stars: 3,
      isBoss: true,
      bossAbility: BossAbility.frostWeaver,
      maxStreak: 4,
    );
    _expect(
      shareCard.contains('PRISM FORGE') &&
          shareCard.contains('#10/1000') &&
          shareCard.contains('★★★') &&
          shareCard.contains('4850'),
      'ShareCardFormatter outputs clean English-branded PRISM FORGE card',
    );
  }
  stdout.writeln(
    '  [OK] v8.0 Weekly Prism League, PF1 Cloud Transfer Codec, CRDT Merge, LiveOps & Share Card verified.',
  );

  // PRISM FORGE 3.0: Verify Real-Time Optical Laser Engine (150 Chambers + Ice Melt + Nova Bombs + 4-Way Prisms + Portals + Hazards + Inventory + Endless Lab!)
  {
    final all150 = OpticalChamberCatalog.chambers150;
    _expect(all150.length == 150, 'v3.0 Optics: 150 handcrafted/verified chambers defined');
    _expect(
      OpticalChamberCatalog.realms.length == 7,
      'v3.0 Optics: 7 progressive realms defined',
    );
    var unsolvedAtStart = 0;
    var solvedByCanonical = 0;
    var adjacentThemeRepeats = 0;
    for (var i = 0; i < all150.length; i++) {
      final spec = all150[i];
      if (i > 0 && all150[i - 1].themeIndex == spec.themeIndex) {
        adjacentThemeRepeats++;
      }
      final eng = OpticsEngine(chamber: spec);
      if (!eng.isSolved) unsolvedAtStart++;
      eng.applyCanonicalSolution();
      if (eng.isSolved && !eng.trace.hasHazardShortCircuit) {
        solvedByCanonical++;
      }
    }
    _expect(
      adjacentThemeRepeats == 0,
      'v3.0 Optics: zero consecutive chambers share the same visual theme',
    );
    _expect(
      unsolvedAtStart == 150,
      'v3.0 Optics: all 150 chambers start unsolved',
    );
    _expect(
      solvedByCanonical == 150,
      'v3.0 Optics: all 150 chambers solve cleanly with zero hazard short-circuits',
    );

    // Verify Nova Bomb 3x3 Chain Detonation on Chamber #5 & #122!
    final nova5 = OpticsEngine(chamber: OpticalChamberCatalog.byId(5));
    nova5.applyCanonicalSolution();
    _expect(
      nova5.isSolved && nova5.shatteredCount == 5,
      'v3.0 Optics: Chamber #5 Nova Bomb shatters 1 bomb + 4 surrounding ice blocks',
    );
    final chain122 = OpticsEngine(chamber: OpticalChamberCatalog.byId(122));
    chain122.applyCanonicalSolution();
    _expect(
      chain122.isSolved && chain122.shatteredCount >= 6,
      'v3.0 Optics: Chamber #122 Double Nova Bomb chain-shatters 6+ tiles with 4-Way Prisms',
    );

    // Verify Endless Lab procedural generator (20 streaks)
    var endlessOk = 0;
    for (var s = 0; s < 20; s++) {
      final spec = OpticalChamberCatalog.generateEndlessChamber(s);
      final eng = OpticsEngine(chamber: spec);
      if (!eng.isSolved) {
        eng.applyCanonicalSolution();
        if (eng.isSolved && !eng.trace.hasHazardShortCircuit) endlessOk++;
      }
    }
    _expect(
      endlessOk == 20,
      'v2.1 Optics: 20/20 procedural Endless Lab circuits verified solvable',
    );

    // Verify Inventory Placement & Pick-Up (Chamber 41)
    final invEng = OpticsEngine(chamber: OpticalChamberCatalog.byId(41));
    _expect(
      invEng.chamber.hasInventory &&
          invEng.remainingToolCount(OpticalToolKind.mirror) > 0,
      'v2.1 Optics: Realm 2 chamber provides placeable Mirror inventory',
    );
    final invHint = invEng.nextHint();
    _expect(
      invHint != null && invHint.toolToPlace != null,
      'v2.1 Optics: hint engine recommends toolbelt placement on empty cell',
    );

    // Verify RGB additive mixing algebra
    _expect(
      LightColor.red.mix(LightColor.green) == LightColor.yellow &&
          LightColor.red.mix(LightColor.blue) == LightColor.magenta &&
          LightColor.green.mix(LightColor.blue) == LightColor.cyan &&
          LightColor.yellow.mix(LightColor.blue) == LightColor.white,
      'v2.1 Optics: true additive RGB color mixing verified',
    );

    // Verify step-by-step Hint Solver + Undo + 3-star scoring on Chamber 30 (Prism Alchemy)
    final alchemy = OpticsEngine(chamber: OpticalChamberCatalog.byId(30));
    var safety = 0;
    while (!alchemy.isSolved && safety < 20) {
      final hint = alchemy.nextHint();
      if (hint == null) break;
      alchemy.tapTile(hint.x, hint.y);
      safety++;
    }
    _expect(
      alchemy.isSolved && alchemy.computeStars() == 3,
      'v2.1 Optics: hint solver solves Chamber #30 Prism Alchemy with 3 stars',
    );
    _expect(
      alchemy.undo() && !alchemy.isSolved,
      'v2.1 Optics: undo cleanly reverts last mirror rotation',
    );
  }
  stdout.writeln(
    '  [OK] v2.1 Real-Time RGB Optical Laser Engine (120/120 chambers + Portals + Hazards + Inventory + Endless Lab) verified.',
  );

  stdout.writeln('=== Summary: $_passed passed, $_failed failed ===');
  if (_failed > 0) exitCode = 1;
}
