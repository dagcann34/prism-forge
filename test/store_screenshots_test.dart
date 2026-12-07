/// Automated store screenshot generator for Google Play (1260x2400) and
/// Apple App Store 6.7"/6.9" iPhone Display (1290x2796).
/// Loads real Roboto + MaterialIcons fonts from the Flutter SDK cache so
/// screenshots render crisp production typography instead of the test Ahem font.
/// Run via:
///   flutter test --update-goldens --dart-define=RUN_GOLDENS=true test/store_screenshots_test.dart
library;

import 'dart:io';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

Future<void> _loadRealStoreFonts() async {
  const rootFromDefine = String.fromEnvironment('FLUTTER_ROOT');
  final rootFromEnv = Platform.environment['FLUTTER_ROOT'] ?? '';
  final candidates = <String>[
    if (rootFromDefine.isNotEmpty) rootFromDefine,
    if (rootFromEnv.isNotEmpty) rootFromEnv,
  ];
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    candidates.add(dir.path);
    dir = dir.parent;
  }

  Directory? fontDir;
  for (final root in candidates) {
    final d = Directory('$root/bin/cache/artifacts/material_fonts');
    if (d.existsSync()) {
      fontDir = d;
      break;
    }
  }
  if (fontDir == null) return;

  final roboto = FontLoader('Roboto');
  for (final name in const <String>[
    'Roboto-Regular.ttf',
    'Roboto-Medium.ttf',
    'Roboto-Bold.ttf',
    'Roboto-Black.ttf',
  ]) {
    final f = File('${fontDir.path}/$name');
    if (f.existsSync()) {
      final bytes = await f.readAsBytes();
      roboto.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    }
  }
  await roboto.load();

  final iconsFile = File('${fontDir.path}/MaterialIcons-Regular.otf');
  if (iconsFile.existsSync()) {
    final icons = FontLoader('MaterialIcons');
    final bytes = await iconsFile.readAsBytes();
    icons.addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    await icons.load();
  }
}

void main() {
  const runGoldens = bool.fromEnvironment('RUN_GOLDENS');
  const playPhoneSize = Size(1260, 2400);
  const iosPhoneSize = Size(1290, 2796);

  setUpAll(() async {
    if (runGoldens) {
      await _loadRealStoreFonts();
    }
  });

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
    await tester.pump(const Duration(milliseconds: 600));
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
    await tester.pump(const Duration(milliseconds: 600));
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
