// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_forge/audio/prism_audio.dart';
import 'package:prism_forge/optics/optics_chambers.dart';
import 'package:prism_forge/optics/optics_engine.dart';
import 'package:prism_forge/services/achievements_service.dart';
import 'package:prism_forge/services/ad_service.dart';
import 'package:prism_forge/storage/prism_storage.dart';
import 'package:prism_forge/ui/app.dart';

void main() {
  test('all 40 optical chambers start unsolved and solve cleanly via canonical solution', () {
    expect(OpticalChamberCatalog.chambers40.length, 40);
    for (final spec in OpticalChamberCatalog.chambers40) {
      final engine = OpticsEngine(chamber: spec);
      expect(engine.isSolved, isFalse, reason: 'Chamber #${spec.id} started solved');
      engine.applyCanonicalSolution();
      expect(engine.isSolved, isTrue, reason: 'Chamber #${spec.id} failed canonical solution');
    }
  });

  testWidgets(
    'PRISM FORGE 2.0 launches into Optical Splash, Guide, Live Laser Bench, 40-Chamber Picker & RGB Synthesis',
    (tester) async {
      await tester.pumpWidget(
        PrismForgeApp(
          storage: MemoryPrismStorage(
            const PrismSaveData(
              reducedMotion: true,
              questStarsByStage: <int, int>{1: 3, 2: 3, 3: 2},
            ),
          ),
          audio: PrismAudio(),
          adService: MockAdService(),
          gamesService: PlatformGamesService(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Launch Splash Curtain (Optical Laser branding)
      expect(find.text('PRISM FORGE'), findsOneWidget);
      expect(find.textContaining('40 Optik Oda'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('splash_play_button')),
        findsOneWidget,
      );

      // Open Optical Laser Guide from Launch Splash
      await tester.tap(
        find.byKey(const ValueKey<String>('splash_how_to_play_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Optik Lazer Rehberi'), findsOneWidget);
      await tester.tap(find.text('Anladım'));
      await tester.pumpAndSettle();

      // Enter the live Optical Laser Bench
      await tester.tap(
        find.byKey(const ValueKey<String>('splash_play_button')),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('optics_game_scaffold')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('optics_board_canvas')),
        findsOneWidget,
      );
      expect(find.text('İlk Yansıma'), findsOneWidget);

      // Tap Hint, Sound, Language buttons cleanly
      await tester.tap(find.byKey(const ValueKey<String>('hint_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('sound_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('lang_button')));
      await tester.pumpAndSettle();
      expect(find.text('First Reflection'), findsOneWidget);

      // Open 40-Chamber Picker and jump to Chamber #24 (Pure White Light RGB!)
      await tester.tap(find.byKey(const ValueKey<String>('chambers_button')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Optical Chambers'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey<String>('chamber_tile_24')),
        240,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(const ValueKey<String>('chamber_tile_24')));
      await tester.pumpAndSettle();
      expect(find.text('Pure White Light (RGB)'), findsOneWidget);
    },
  );

  testWidgets(
    'Native iPad Air 11-inch Two-Column Optical Atelier renders with zero overflow in portrait and landscape',
    (tester) async {
      for (final size in const <Size>[Size(820, 1180), Size(1180, 820)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          PrismForgeApp(
            key: UniqueKey(),
            storage: MemoryPrismStorage(
              const PrismSaveData(reducedMotion: true),
            ),
            audio: PrismAudio(),
            adService: MockAdService(),
            gamesService: PlatformGamesService(),
            initialChamberId: 39,
            skipSplashForTest: true,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey<String>('ipad_optical_workbench')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('ipad_command_console')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}
