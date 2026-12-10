// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_forge/audio/prism_audio.dart';
import 'package:prism_forge/engine/block_skins.dart';
import 'package:prism_forge/engine/league_cloud.dart';
import 'package:prism_forge/engine/models.dart';
import 'package:prism_forge/engine/prism_engine.dart';
import 'package:prism_forge/services/achievements_service.dart';
import 'package:prism_forge/services/ad_service.dart';
import 'package:prism_forge/services/prism_backend_service.dart';
import 'package:prism_forge/storage/prism_storage.dart';
import 'package:prism_forge/ui/app.dart';

void main() {
  testWidgets(
    'launches into sleek animated PRISM FORGE v10.0 Splash, 4-Step Visual Guide, Decluttered HUD & Automatic AdMob',
    (tester) async {
      final mockAds = MockAdService(privacyOptionsRequired: true);
      final mockBackend = MockPrismBackendService(
        initialConfig: const LiveOpsConfig(
          shardMultiplier: 2,
          eventBannerTr: '🎉 2×💎 KRİSTAL ETKİNLİĞİ!',
          eventBannerEn: '🎉 2×💎 SHARDS EVENT!',
          remoteSynced: true,
        ),
      );
      await tester.pumpWidget(
        PrismForgeApp(
          storage: MemoryPrismStorage(
            const PrismSaveData(
              reducedMotion: true,
              prismShards: 150,
              weeklyLeaguePoints: 1850,
            ),
          ),
          audio: PrismAudio(),
          adService: mockAds,
          gamesService: PlatformGamesService(),
          backendService: mockBackend,
        ),
      );
      await tester.pumpAndSettle();

      // 1. Sleek Animated Launch Splash Curtain
      expect(find.text('PRISM FORGE'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('splash_play_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('splash_how_to_play_button')),
        findsOneWidget,
      );

      // Open Interactive 4-Step Visual Tutorial directly from Launch Splash!
      await tester.tap(
        find.byKey(const ValueKey<String>('splash_how_to_play_button')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Ustalık Rehberi'), findsOneWidget);
      expect(find.textContaining('Adım 1 / 4'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('tutorial_primary_button')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Adım 2 / 4'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Enter the live board via PLAY CTA!
      await tester.tap(
        find.byKey(const ValueKey<String>('splash_play_button')),
      );
      await tester.pumpAndSettle();

      // 2. Clean, Uncluttered Live Gameplay HUD (no inline ad clutter buttons!)
      expect(find.text('PRISM FORGE'), findsOneWidget);
      expect(find.text('#1/1000'), findsOneWidget);
      expect(find.byKey(const ValueKey<String>('anvil_slot')), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('admob_banner_slot')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('rewarded_energy_button')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('rewarded_temper_button')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey<String>('trophy_button')),
        findsOneWidget,
      );
      expect(find.text('Tropik'), findsOneWidget);

      // Open Trophy Vault (Weekly League + LiveOps Banner + Cloud Transfer Code + Daily Missions + UMP Ad Privacy!)
      await tester.tap(find.byKey(const ValueKey<String>('trophy_button')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Kupa Vitrini'), findsOneWidget);
      expect(find.textContaining('Günlük Görevler'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('liveops_event_banner')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('weekly_league_card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('cloud_backup_card')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('copy_transfer_code_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('toggle_haptics_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('privacy_options_button')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('privacy_policy_button')),
        findsOneWidget,
      );
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Open 7-Day Chest + Workshop + Block Costume Boutique and claim Day 1 standard reward!
      await tester.tap(find.byKey(const ValueKey<String>('daily_chest_button')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sandık'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('skin_card_neonCyber')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('claim_daily_1x_button')),
      );
      await tester.pumpAndSettle();
      // Initial 2 hints + Day 1 (+1 hint) = 3 hints shown on hint_button!
      expect(find.text('💡3'), findsOneWidget);

      // Tap Tactical Hint button -> highlights optimal move and consumes 1 hint (3 -> 2)!
      await tester.tap(find.byKey(const ValueKey<String>('hint_button')));
      await tester.pumpAndSettle();
      expect(find.text('💡2'), findsOneWidget);

      // Tap Shuffle button -> shuffles tray (2 -> 1 -> 0 -> automatic rewarded interstitial!)
      expect(find.text('🔀2'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('shuffle_button')));
      await tester.pumpAndSettle();
      expect(find.text('🔀1'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('shuffle_button')));
      await tester.pumpAndSettle();
      expect(find.text('🔀'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('shuffle_button')));
      await tester.pumpAndSettle();
      expect(mockAds.rewardedCount, 1);
      expect(mockAds.lastPlacement, RewardedPlacement.trayShuffle);

      // Stash a piece into Anvil (enables Undo!) -> Tap Undo -> consumes 1 undo (2 -> 1)!
      await tester.tap(find.byKey(const ValueKey<String>('anvil_slot')));
      await tester.pumpAndSettle();
      expect(find.text('↩2'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey<String>('undo_button')));
      await tester.pumpAndSettle();
      expect(find.text('↩1'), findsOneWidget);

      // Open interactive 4-step Mastery Guide (How To Play) from Footer and dismiss
      await tester.tap(find.byKey(const ValueKey<String>('how_to_play_button')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Ustalık Rehberi'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Cycle vibrant themes (Tropik -> Şeker)
      await tester.tap(find.byKey(const ValueKey<String>('theme_button')));
      await tester.pumpAndSettle();
      expect(find.text('Şeker'), findsOneWidget);

      // Switch to English
      await tester.tap(find.byKey(const ValueKey<String>('lang_button')));
      await tester.pumpAndSettle();
      expect(find.text('PRISM FORGE'), findsOneWidget);
      expect(find.text('Anvil'), findsOneWidget);

      // Open Visual 1,000-Stage Journey Map and jump to Stage #3 -> theme auto-evolves to Blossom!
      await tester.tap(
        find.byKey(const ValueKey<String>('context_pill_button')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey<String>('auto_theme_toggle')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey<String>('stage_tile_3')));
      await tester.pumpAndSettle();
      expect(find.text('#3/1000'), findsOneWidget);
      expect(find.text('Blossom'), findsOneWidget);

      // Open Stage Map again, switch to Realm II (101–200) and select #101 -> verifies Moves Left badge!
      await tester.tap(
        find.byKey(const ValueKey<String>('context_pill_button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('realm_tab_2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey<String>('stage_tile_101')));
      await tester.pumpAndSettle();
      expect(find.text('#101/1000'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('moves_left_badge')),
        findsOneWidget,
      );

      // Rotate consumes 35% energy (50% -> 15%)
      await tester.tap(find.byKey(const ValueKey<String>('rotate_button')));
      await tester.pumpAndSettle();
      expect(find.text('15%'), findsOneWidget);
    },
  );

  testWidgets(
    'resumes saved mid-run Boss Stage #10 from Launch Splash with Boss Ability countdown badge & equipped Neon skin',
    (tester) async {
      final seedEngine = PrismEngine(seed: 10);
      seedEngine.startGame(newMode: GameMode.quest, stageNumber: 10);
      seedEngine.score = 420;
      final savedRun = seedEngine.exportSnapshot().toJson();

      await tester.pumpWidget(
        PrismForgeApp(
          storage: MemoryPrismStorage(
            PrismSaveData(
              reducedMotion: true,
              selectedSkinId: BlockSkinId.neonCyber,
              unlockedSkinIds: const <BlockSkinId>{
                BlockSkinId.crystal,
                BlockSkinId.neonCyber,
              },
              savedRunJson: savedRun,
            ),
          ),
          audio: PrismAudio(),
          adService: MockAdService(),
          gamesService: PlatformGamesService(),
          backendService: MockPrismBackendService(),
        ),
      );
      await tester.pumpAndSettle();

      // Launch splash displays RESUME CTA with saved stage number!
      expect(find.text('DEVAM ET (#10)'), findsOneWidget);
      await tester.tap(
        find.byKey(const ValueKey<String>('splash_play_button')),
      );
      await tester.pumpAndSettle();

      expect(find.text('#10/1000'), findsOneWidget);
      expect(find.text('420'), findsOneWidget);
      expect(
        find.byKey(const ValueKey<String>('boss_ability_badge')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'authenticates with user own Apple Game Center / Google Play Games identity from Launch Splash',
    (tester) async {
      const channel = MethodChannel('com.prismforge/games_test');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'getProfile') {
              return <String, Object>{
                'connected': false,
                'provider': 'google_play_games',
              };
            }
            if (call.method == 'signIn') {
              return <String, Object>{
                'connected': true,
                'playerId': 'player_42',
                'displayName': 'DagcanPro',
                'provider': 'google_play_games',
              };
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null);
      });

      final gamesService = PlatformGamesService(channel: channel);
      await tester.pumpWidget(
        PrismForgeApp(
          storage: MemoryPrismStorage(
            const PrismSaveData(reducedMotion: true),
          ),
          audio: PrismAudio(),
          adService: MockAdService(),
          gamesService: gamesService,
          backendService: MockPrismBackendService(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap optional native identity sign-in pill on Launch Splash
      expect(
        find.byKey(const ValueKey<String>('splash_games_signin_button')),
        findsOneWidget,
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('splash_games_signin_button')),
      );
      await tester.pumpAndSettle();

      // Verifies player's own real display name is linked & displayed!
      expect(gamesService.isConnected, isTrue);
      expect(gamesService.displayName, 'DagcanPro');
      expect(find.text('DagcanPro'), findsOneWidget);
    },
  );

  testWidgets(
    'renders Native iPad Two-Column Optical Atelier cleanly on iPad Air 11-inch portrait and landscape',
    (tester) async {
      for (final logicalSize in const <Size>[
        Size(820, 1180),
        Size(1180, 820),
      ]) {
        tester.view.physicalSize = logicalSize;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          PrismForgeApp(
            key: UniqueKey(),
            storage: MemoryPrismStorage(
              const PrismSaveData(reducedMotion: true, prismShards: 240),
            ),
            audio: PrismAudio(),
            adService: MockAdService(),
            gamesService: PlatformGamesService(),
            backendService: MockPrismBackendService(),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey<String>('splash_play_button')),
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
        expect(
          find.byKey(const ValueKey<String>('anvil_slot')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey<String>('tray_slot_0')),
          findsOneWidget,
        );
      }
    },
  );
}
