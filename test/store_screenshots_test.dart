/// Automated store screenshot generator for PRISM FORGE 2.0 (Optical Laser & Mirror Routing):
/// - Google Play (1260x2400)
/// - Apple App Store 6.7"/6.9" iPhone Display (1290x2796)
/// - Native 13-inch iPad Display (2048x2732 using the Two-Column Optical Atelier)
/// Loads real Roboto + MaterialIcons fonts from the Flutter SDK cache.
/// Run via:
///   flutter test --update-goldens --dart-define=RUN_GOLDENS=true test/store_screenshots_test.dart
library;

import 'dart:io';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_forge/audio/prism_audio.dart';
import 'package:prism_forge/services/achievements_service.dart';
import 'package:prism_forge/services/ad_service.dart';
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
  const iosIpad13Size = Size(2048, 2732);

  setUpAll(() async {
    if (runGoldens) {
      await _loadRealStoreFonts();
    }
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    required Size physicalSize,
    required double dpr,
    required PrismSaveData saveData,
    int initialChamberId = 1,
    bool skipSplash = false,
  }) async {
    tester.view.physicalSize = physicalSize;
    tester.view.devicePixelRatio = dpr;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      PrismForgeApp(
        key: UniqueKey(),
        storage: MemoryPrismStorage(saveData),
        audio: PrismAudio(),
        adService: MockAdService(),
        gamesService: PlatformGamesService(),
        initialChamberId: initialChamberId,
        skipSplashForTest: skipSplash,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> captureSuite(
    WidgetTester tester, {
    required Size physicalSize,
    required double dpr,
    required String prefix,
    required bool includeSplash,
  }) async {
    const richSave = PrismSaveData(
      reducedMotion: true,
      questStarsByStage: <int, int>{
        1: 3,
        2: 3,
        3: 3,
        4: 2,
        5: 3,
        11: 3,
        12: 3,
        13: 2,
        21: 3,
        22: 3,
        23: 3,
      },
    );

    // 1. Launch Splash (Google Play only)
    if (includeSplash) {
      await pumpApp(
        tester,
        physicalSize: physicalSize,
        dpr: dpr,
        saveData: richSave,
        initialChamberId: 24,
        skipSplash: false,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${prefix}_01_splash.png'),
      );
    }

    // 2. Live Explosive Nova Bomb & Ice Shatter Gameplay — Chamber #122 (4-Way Prisms + Double Nova Bomb + 5 Ice Blocks!)
    await pumpApp(
      tester,
      physicalSize: physicalSize,
      dpr: dpr,
      saveData: richSave,
      initialChamberId: 122,
      skipSplash: true,
    );
    await tester.tap(find.byKey(const ValueKey<String>('hint_button')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/${prefix}_02_gameplay.png'),
    );

    // 3. Prism Observatory Meta-Goal & Laser Styles Sheet
    await tester.tap(find.byKey(const ValueKey<String>('observatory_button')));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/${prefix}_03_journey_map.png'),
    );

    // 4. Grand RGB Nova Cathedral — Chamber #126 (3D Beveled Optics + Nova Bomb + Ice + Hazards + RGB White!)
    await pumpApp(
      tester,
      physicalSize: physicalSize,
      dpr: dpr,
      saveData: richSave,
      initialChamberId: 126,
      skipSplash: true,
    );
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
      dpr: 3.0,
      prefix: 'google_play',
      includeSplash: true,
    );
  }, skip: !runGoldens);

  testWidgets('captures Apple App Store 6.7/6.9-inch screenshots (1290x2796)', (
    tester,
  ) async {
    await captureSuite(
      tester,
      physicalSize: iosPhoneSize,
      dpr: 3.0,
      prefix: 'app_store_ios',
      includeSplash: false,
    );
  }, skip: !runGoldens);

  testWidgets('captures Native 13-inch iPad Studio screenshots (2048x2732)', (
    tester,
  ) async {
    await captureSuite(
      tester,
      physicalSize: iosIpad13Size,
      dpr: 2.0,
      prefix: 'ipad_13_native',
      includeSplash: false,
    );
  }, skip: !runGoldens);
}
