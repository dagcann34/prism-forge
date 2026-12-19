/// Root MaterialApp shell for PRISM FORGE 2.0 (Real-Time Optical Laser & Mirror Puzzle).
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../audio/prism_audio.dart';
import '../services/achievements_service.dart';
import '../services/ad_service.dart';
import '../storage/prism_storage.dart';
import 'optics/optics_game_screen.dart';

class PrismForgeApp extends StatelessWidget {
  PrismForgeApp({
    super.key,
    PrismStorage? storage,
    PrismAudio? audio,
    AdService? adService,
    PlatformGamesService? gamesService,
    this.initialChamberId = 1,
    this.skipSplashForTest = false,
  }) : _storage = storage ?? PlatformPrismStorage(),
       _audio = audio ?? PrismAudio(),
       _adService = adService ?? PlatformAdService(),
       _gamesService = gamesService ?? PlatformGamesService();

  final PrismStorage _storage;
  final PrismAudio _audio;
  final AdService _adService;
  final PlatformGamesService _gamesService;
  final int initialChamberId;
  final bool skipSplashForTest;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PRISM FORGE',
      debugShowCheckedModeBanner: false,
      home: OpticsGameScreen(
        storage: _storage,
        audio: _audio,
        adService: _adService,
        gamesService: _gamesService,
        initialChamberId: initialChamberId,
        skipSplashForTest: skipSplashForTest,
      ),
    );
  }
}
