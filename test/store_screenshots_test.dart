/// Automated store screenshot generator for Google Play (1260x2400) and
/// Apple App Store 6.7"/6.9" iPhone Display (1290x2796).
/// Run via:
///   flutter test --update-goldens --dart-define=RUN_GOLDENS=true test/store_screenshots_test.dart
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_forge/audio/prism_audio.dart';
import 'package:prism_forge/engine/block_skins.dart';
import 'package:prism_forge/engine/models.dart';
import 'package:prism_forge/engine/prism_engine.dart';
import 'package:prism_forge/services/achievements_service.dart';
import 'package:prism_forge/services/ad_service.dart';
import 'package:prism_forge/services/prism_backend_service.dart';
import 'package:prism_forge/storage/prism_storage.dart';
import 'package:prism_forge/ui/app.dart';

void main() {
  const runGoldens = bool.fromEnvironment('RUN_GOLDENS');
  const playPhoneSize = Size(1260, 2400);
  const iosPhoneSize = Size(1290, 2796);

  Future<void> pumpApp(
    WidgetTester tester, {
    required Size physicalSize,
    required PrismSaveData saveData,
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      PrismForgeApp(
        key: UniqueKey(),
        storage: MemoryPrismStorage(saveData),
        audio: PrismAudio(),
        adService: MockAdService(),
        gamesService: PlatformGamesService(),
        backendService: MockPrismBackendService(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> captureSuite(
    WidgetTester tester, {
    required Size physicalSize,
    required String prefix,
  }) async {
    final bossEngine = PrismEngine(seed: 10);
    bossEngine.startGame(newMode: GameMode.quest, stageNumber: 10);
    bossEngine.score = 2480;
    final bossRunJson = bossEngine.exportSnapshot().toJson();

    // 1. Launch Splash
    await pumpApp(
      tester,
      physicalSize: physicalSize,
      saveData: const PrismSaveData(
        reducedMotion: true,
        prismShards: 320,
        weeklyLeaguePoints: 2450,
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/${prefix}_01_splash.png'),
    );

    // 2. Live Gameplay — Stage #1 Tropical Coral
    await tester.tap(find.byKey(const ValueKey<String>('splash_play_button')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/${prefix}_02_gameplay.png'),
    );

    // 3. 1,000-Stage Journey Map
    await tester.tap(
      find.byKey(const ValueKey<String>('context_pill_button')),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/${prefix}_03_journey_map.png'),
    );
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // 4. Boss Stage #10 with Neon Cyber Costume
    await pumpApp(
      tester,
      physicalSize: physicalSize,
      saveData: PrismSaveData(
        reducedMotion: true,
        prismShards: 480,
        weeklyLeaguePoints: 3120,
        selectedSkinId: BlockSkinId.neonCyber,
        unlockedSkinIds: const <BlockSkinId>{
          BlockSkinId.crystal,
          BlockSkinId.neonCyber,
        },
        savedRunJson: bossRunJson,
      ),
    );
    await tester.tap(find.byKey(const ValueKey<String>('splash_play_button')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/${prefix}_04_boss_stage.png'),
    );
  }

  testWidgets('captures Google Play phone screenshots (1260x2400)', (
    tester,
  ) async {
    await captureSuite(
      tester,
      physicalSize: playPhoneSize,
      prefix: 'google_play',
    );
  }, skip: !runGoldens);

  testWidgets('captures Apple App Store 6.7/6.9-inch screenshots (1290x2796)', (
    tester,
  ) async {
    await captureSuite(
      tester,
      physicalSize: iosPhoneSize,
      prefix: 'app_store_ios',
    );
  }, skip: !runGoldens);
}
