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
  test('all 120 optical chambers & 20 Endless Lab streaks start unsolved and solve cleanly', () {
    expect(OpticalChamberCatalog.chambers120.length, 120);
    for (final spec in OpticalChamberCatalog.chambers120) {
      final engine = OpticsEngine(chamber: spec);
      expect(engine.isSolved, isFalse, reason: 'Chamber #${spec.id} started solved');
      engine.applyCanonicalSolution();
      expect(engine.isSolved, isTrue, reason: 'Chamber #${spec.id} failed canonical solution');
      expect(
        engine.trace.hasHazardShortCircuit,
        isFalse,
        reason: 'Chamber #${spec.id} tripped hazard in canonical solution',
      );
    }
    for (var s = 0; s < 20; s++) {
      final spec = OpticalChamberCatalog.generateEndlessChamber(s);
      final engine = OpticsEngine(chamber: spec);
      expect(engine.isSolved, isFalse);
      engine.applyCanonicalSolution();
      expect(engine.isSolved, isTrue);
    }
  });

  testWidgets(
    'PRISM FORGE 2.1 launches into 120-Chamber Optical Splash, Guide, Observatory, Inventory Toolbelt & Endless Lab',
    (tester) async {
      await tester.pumpWidget(
        PrismForgeApp(
          storage: MemoryPrismStorage(
            const PrismSaveData(
              reducedMotion: true,
              questStarsByStage: <int, int>{1: 3, 2: 3, 3: 2, 21: 3, 41: 3, 61: 3},
            ),
          ),
          audio: PrismAudio(),
          adService: MockAdService(),
          gamesService: PlatformGamesService(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Launch Splash Curtain (120 Optical Labs branding)
      expect(find.text('PRISM FORGE'), findsOneWidget);
      expect(find.textContaining('120 Optik Oda'), findsOneWidget);

      // Open Interactive 5-Step Optical Laser Guide from Launch Splash
      await tester.tap(
        find.byKey(const ValueKey<String>('splash_how_to_play_button')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Adım 1 / 5'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('guide_next_button')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Adım 2 / 5'), findsOneWidget);
      // Step through remaining pages and close
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(const ValueKey<String>('guide_next_button')));
        await tester.pumpAndSettle();
      }

      // Enter the live Optical Laser Bench
      await tester.tap(
        find.byKey(const ValueKey<String>('splash_play_button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('İlk Yansıma'), findsOneWidget);

      // Open Prism Observatory Meta-Goal Modal
      await tester.tap(find.byKey(const ValueKey<String>('observatory_button')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Prizma Gözlemevi'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Switch to Endless Lab
      await tester.tap(find.byKey(const ValueKey<String>('endless_lab_button')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sonsuz Laboratuvar'), findsOneWidget);

      // Jump to Inventory Placement Chamber #41 via 120-Chamber Picker
      await tester.tap(find.byKey(const ValueKey<String>('chambers_button')));
      await tester.pumpAndSettle();
      final tile41 = find.byKey(const ValueKey<String>('chamber_tile_41'));
      await tester.scrollUntilVisible(
        tile41,
        260,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(tile41);
      await tester.pumpAndSettle();
      await tester.tap(tile41);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('inventory_toolbelt_dock')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Native iPad Air 11-inch Two-Column Optical Atelier renders with zero overflow on Inventory & Hazard chambers',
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
            initialChamberId: 84,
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
