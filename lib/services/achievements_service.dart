/// Flutter platform bridge for native Apple Game Center (iOS GameKit) &
/// Google Play Games Services v2 (Android) identity sign-in, leaderboards,
/// and achievements (re-exports pure-Dart PlayerStats & AchievementCatalog).
library;

import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';

export '../engine/achievements.dart';

class GamesAccountProfile {
  const GamesAccountProfile({
    required this.connected,
    this.playerId = '',
    this.displayName = '',
    this.provider = 'guest',
  });

  final bool connected;
  final String playerId;
  final String displayName;
  final String provider;

  bool get isAppleGameCenter => provider == 'apple_game_center';
  bool get isGooglePlayGames => provider == 'google_play_games';

  factory GamesAccountProfile.fromNative(Object? raw) {
    if (raw is bool) {
      return GamesAccountProfile(connected: raw);
    }
    if (raw is Map<Object?, Object?>) {
      final connected = raw['connected'] == true;
      final playerId = (raw['playerId'] as String? ?? '').trim();
      final displayName = (raw['displayName'] as String? ?? '').trim();
      final provider = (raw['provider'] as String? ?? 'guest').trim();
      return GamesAccountProfile(
        connected: connected,
        playerId: playerId,
        displayName: displayName,
        provider: provider.isEmpty ? 'guest' : provider,
      );
    }
    return const GamesAccountProfile(connected: false);
  }
}

class PlatformGamesService {
  PlatformGamesService({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.prismforge/games');

  final MethodChannel _channel;
  GamesAccountProfile _profile = const GamesAccountProfile(connected: false);

  bool get isConnected => _profile.connected;
  GamesAccountProfile get profile => _profile;
  String get displayName => _profile.displayName;
  String get playerId => _profile.playerId;

  String get platformServiceName {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return 'Apple Game Center';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'Google Play Games';
    }
    return 'Game Center / Google Play';
  }

  /// Checks if the player is already signed into Apple Game Center or
  /// Google Play Games on this device without showing any login modal.
  Future<GamesAccountProfile> trySilentSignIn() async {
    try {
      final raw = await _channel
          .invokeMethod<Object?>('getProfile')
          .timeout(const Duration(seconds: 4));
      final next = GamesAccountProfile.fromNative(raw);
      if (next.connected) {
        _profile = next;
      }
      return _profile;
    } catch (_) {
      return _profile;
    }
  }

  /// Interactive optional sign-in with the user's own Apple ID (Game Center)
  /// or Google Play Games identity. Never blocks guest play if declined/offline.
  Future<bool> signInOptional() async {
    try {
      final raw = await _channel
          .invokeMethod<Object?>('signIn')
          .timeout(const Duration(seconds: 30));
      final next = GamesAccountProfile.fromNative(raw);
      _profile = next;
      return _profile.connected;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> submitScore({
    required String leaderboardId,
    required int score,
  }) async {
    if (!_profile.connected || score <= 0) return;
    try {
      await _channel.invokeMethod<void>('submitScore', <String, Object>{
        'leaderboardId': leaderboardId,
        'score': score,
      });
    } on MissingPluginException {
      // Safe no-op offline.
    } on PlatformException {
      // Safe no-op offline.
    } catch (_) {
      // Never interrupt gameplay.
    }
  }

  Future<void> unlockAchievement(String achievementId) async {
    if (!_profile.connected) return;
    try {
      await _channel.invokeMethod<void>('unlockAchievement', <String, String>{
        'achievementId': achievementId,
      });
    } on MissingPluginException {
      // Safe no-op offline.
    } on PlatformException {
      // Safe no-op offline.
    } catch (_) {
      // Never interrupt gameplay.
    }
  }
}
