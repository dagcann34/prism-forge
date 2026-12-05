/// Lightweight, zero-dependency HTTPS Backend & LiveOps Service for PRISM FORGE.
///
/// Works out of the box with ZERO paid infrastructure:
/// 1. LiveOps Remote Config defaults to GitHub Pages
///    (`https://dagcann34.github.io/prism-forge/remote-config.json`), letting
///    you flip 2× Shard Events & promo banners live with zero app update.
/// 2. Optional full Cloud Backend (`--dart-define=PRISM_API_BASE_URL=https://...`,
///    compatible with `backend/worker.js` on Cloudflare Workers Free Tier)
///    powers global Weekly League sync, Cloud Save backup/restore, and
///    privacy-safe anonymous analytics.
/// 3. Strict 4s timeouts + graceful offline fallback guarantee 100% crash-free
///    offline play when disconnected or in airplane mode.
library;

import 'dart:convert';
import 'dart:io';

import '../engine/league_cloud.dart';

class CloudSyncResult {
  const CloudSyncResult({
    required this.success,
    required this.usedRemoteBackend,
    this.mergedRemoteSave,
    this.standings = const <LeagueEntry>[],
    this.statusMessage = '',
  });

  final bool success;
  final bool usedRemoteBackend;
  final Map<String, Object?>? mergedRemoteSave;
  final List<LeagueEntry> standings;
  final String statusMessage;
}

abstract class PrismBackendService {
  bool get hasCustomApiBackend;
  LiveOpsConfig get currentConfig;

  Future<LiveOpsConfig> fetchLiveOpsConfig();

  Future<List<LeagueEntry>> syncWeeklyLeaderboard({
    required String weekKey,
    required String playerId,
    required String playerName,
    required int playerPoints,
  });

  Future<CloudSyncResult> syncCloudSave({
    required String playerId,
    required Map<String, Object?> localSaveJson,
    required String weekKey,
    required String playerName,
    required int weeklyPoints,
  });

  Future<void> recordEvent(String eventName, Map<String, Object?> props);
}

class HttpPrismBackendService implements PrismBackendService {
  HttpPrismBackendService({String? apiBaseUrl, String? remoteConfigUrl})
    : _apiBaseUrl = _trimSlash(
        apiBaseUrl ??
            const String.fromEnvironment('PRISM_API_BASE_URL', defaultValue: ''),
      ),
      _remoteConfigUrl =
          remoteConfigUrl ??
          const String.fromEnvironment(
            'PRISM_CONFIG_URL',
            defaultValue:
                'https://dagcann34.github.io/prism-forge/remote-config.json',
          );

  static String _trimSlash(String raw) {
    final s = raw.trim();
    return s.endsWith('/') ? s.substring(0, s.length - 1) : s;
  }

  final String _apiBaseUrl;
  final String _remoteConfigUrl;
  LiveOpsConfig _config = const LiveOpsConfig();

  @override
  bool get hasCustomApiBackend => _apiBaseUrl.isNotEmpty;

  @override
  LiveOpsConfig get currentConfig => _config;

  @override
  Future<LiveOpsConfig> fetchLiveOpsConfig() async {
    final target = hasCustomApiBackend
        ? '$_apiBaseUrl/v1/config'
        : _remoteConfigUrl;
    final json = await _getJson(target);
    if (json != null) {
      _config = LiveOpsConfig.fromJson(json, remoteSynced: true);
    }
    return _config;
  }

  @override
  Future<List<LeagueEntry>> syncWeeklyLeaderboard({
    required String weekKey,
    required String playerId,
    required String playerName,
    required int playerPoints,
  }) async {
    var remoteEntries = const <LeagueEntry>[];
    if (hasCustomApiBackend) {
      final resp = await _postJson('$_apiBaseUrl/v1/leaderboard/weekly', <
        String,
        Object?
      >{
        'weekKey': weekKey,
        'playerId': playerId,
        'name': playerName,
        'points': playerPoints,
      });
      final rawList = resp?['entries'];
      if (rawList is List<Object?>) {
        final parsed = <LeagueEntry>[];
        for (final item in rawList) {
          if (item is Map<Object?, Object?>) {
            final entry = LeagueEntry.fromJson(item);
            if (entry != null) parsed.add(entry);
          }
        }
        remoteEntries = parsed;
      }
    }
    return WeeklyLeagueCatalog.buildStandings(
      weekKey: weekKey,
      playerId: playerId,
      playerName: playerName,
      playerPoints: playerPoints,
      remoteEntries: remoteEntries,
    );
  }

  @override
  Future<CloudSyncResult> syncCloudSave({
    required String playerId,
    required Map<String, Object?> localSaveJson,
    required String weekKey,
    required String playerName,
    required int weeklyPoints,
  }) async {
    await fetchLiveOpsConfig();
    final standings = await syncWeeklyLeaderboard(
      weekKey: weekKey,
      playerId: playerId,
      playerName: playerName,
      playerPoints: weeklyPoints,
    );

    if (!hasCustomApiBackend) {
      return CloudSyncResult(
        success: true,
        usedRemoteBackend: false,
        standings: standings,
        statusMessage: _config.remoteSynced ? 'liveops_synced' : 'offline_ready',
      );
    }

    final existing = await _getJson('$_apiBaseUrl/v1/saves/$playerId');
    final remoteSave = existing?['save'];
    var merged = Map<String, Object?>.from(localSaveJson)..remove('savedRunJson');
    if (remoteSave is Map<Object?, Object?>) {
      final cleanRemote = <String, Object?>{
        for (final e in remoteSave.entries)
          if (e.key is String) e.key! as String: e.value,
      };
      merged = CloudSaveCodec.mergeSaveMaps(merged, cleanRemote);
    }

    final posted = await _postJson('$_apiBaseUrl/v1/saves/$playerId', <
      String,
      Object?
    >{'save': merged});

    return CloudSyncResult(
      success: posted != null,
      usedRemoteBackend: true,
      mergedRemoteSave: merged,
      standings: standings,
      statusMessage: posted != null ? 'cloud_synced' : 'offline_cached',
    );
  }

  @override
  Future<void> recordEvent(
    String eventName,
    Map<String, Object?> props,
  ) async {
    if (!hasCustomApiBackend) return;
    await _postJson('$_apiBaseUrl/v1/events', <String, Object?>{
      'event': eventName,
      'ts': DateTime.now().toUtc().toIso8601String(),
      'props': props,
    });
  }

  Future<Map<Object?, Object?>?> _getJson(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return null;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
    try {
      final req = await client.getUrl(uri).timeout(const Duration(seconds: 4));
      req.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final resp = await req.close().timeout(const Duration(seconds: 4));
      if (resp.statusCode < 200 || resp.statusCode >= 300) return null;
      final body = await resp
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 4));
      final decoded = jsonDecode(body);
      return decoded is Map<Object?, Object?> ? decoded : null;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<Object?, Object?>?> _postJson(
    String url,
    Map<String, Object?> payload,
  ) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasScheme) return null;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
    try {
      final req = await client.postUrl(uri).timeout(const Duration(seconds: 4));
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(payload));
      final resp = await req.close().timeout(const Duration(seconds: 4));
      if (resp.statusCode < 200 || resp.statusCode >= 300) return null;
      final body = await resp
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 4));
      final decoded = jsonDecode(body);
      return decoded is Map<Object?, Object?> ? decoded : null;
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }
}

/// Deterministic zero-network backend mock for Flutter widget & unit tests.
class MockPrismBackendService implements PrismBackendService {
  MockPrismBackendService({
    LiveOpsConfig initialConfig = const LiveOpsConfig(),
  }) : _config = initialConfig;

  final LiveOpsConfig _config;
  int syncCalls = 0;
  final List<String> recordedEvents = <String>[];

  @override
  bool get hasCustomApiBackend => false;

  @override
  LiveOpsConfig get currentConfig => _config;

  @override
  Future<LiveOpsConfig> fetchLiveOpsConfig() async => _config;

  @override
  Future<List<LeagueEntry>> syncWeeklyLeaderboard({
    required String weekKey,
    required String playerId,
    required String playerName,
    required int playerPoints,
  }) async {
    return WeeklyLeagueCatalog.buildStandings(
      weekKey: weekKey,
      playerId: playerId,
      playerName: playerName,
      playerPoints: playerPoints,
    );
  }

  @override
  Future<CloudSyncResult> syncCloudSave({
    required String playerId,
    required Map<String, Object?> localSaveJson,
    required String weekKey,
    required String playerName,
    required int weeklyPoints,
  }) async {
    syncCalls++;
    final standings = await syncWeeklyLeaderboard(
      weekKey: weekKey,
      playerId: playerId,
      playerName: playerName,
      playerPoints: weeklyPoints,
    );
    return CloudSyncResult(
      success: true,
      usedRemoteBackend: false,
      standings: standings,
      statusMessage: 'mock_synced',
    );
  }

  @override
  Future<void> recordEvent(
    String eventName,
    Map<String, Object?> props,
  ) async {
    recordedEvents.add(eventName);
  }
}
