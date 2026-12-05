/// Zero-dependency offline progress persistence for PRISM FORGE.
///
/// Stores high scores, 24-stage stars, Daily Challenge history, 12 Achievements,
/// lifetime PlayerStats, theme/locale/audio prefs, and Ad-Free entitlement.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

import '../engine/block_skins.dart';
import '../engine/models.dart';
import '../services/achievements_service.dart';

class PrismSaveData {
  const PrismSaveData({
    this.bestEndlessScore = 0,
    this.bestBlitzScore = 0,
    this.currentQuestStage = 1,
    this.questStarsByStage = const <int, int>{},
    this.solvedDailyDates = const <String>{},
    this.unlockedAchievementIds = const <String>{},
    this.stats = const PlayerStats(),
    this.prismShards = 50,
    this.bonusHints = 2,
    this.bonusNovas = 1,
    this.bonusUndos = 2,
    this.bonusShuffles = 2,
    this.selectedSkinId = BlockSkinId.crystal,
    this.unlockedSkinIds = const <BlockSkinId>{BlockSkinId.crystal},
    this.savedRunJson,
    this.loginStreak = 0,
    this.lastClaimDateKey = '',
    this.missionDateKey = '',
    this.missionProgress = const <String, int>{},
    this.claimedMissionIds = const <String>{},
    this.adsRemoved = false,
    this.themeId = PrismThemeId.ceramic,
    this.autoStageTheme = true,
    this.locale = AppLocale.tr,
    this.soundEnabled = true,
    this.hapticsEnabled = true,
    this.reducedMotion = false,
    this.playerId = '',
    this.playerName = 'PrismArchitect',
    this.weeklyLeagueKey = '',
    this.weeklyLeaguePoints = 0,
    this.claimedWeeklyRewardKey = '',
    this.sessionCount = 0,
  });

  final int bestEndlessScore;
  final int bestBlitzScore;
  final int currentQuestStage;
  final Map<int, int> questStarsByStage;
  final Set<String> solvedDailyDates;
  final Set<String> unlockedAchievementIds;
  final PlayerStats stats;
  final int prismShards;
  final int bonusHints;
  final int bonusNovas;
  final int bonusUndos;
  final int bonusShuffles;
  final BlockSkinId selectedSkinId;
  final Set<BlockSkinId> unlockedSkinIds;
  final Map<String, Object?>? savedRunJson;
  final int loginStreak;
  final String lastClaimDateKey;
  final String missionDateKey;
  final Map<String, int> missionProgress;
  final Set<String> claimedMissionIds;
  final bool adsRemoved;
  final PrismThemeId themeId;
  final bool autoStageTheme;
  final AppLocale locale;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final bool reducedMotion;
  final String playerId;
  final String playerName;
  final String weeklyLeagueKey;
  final int weeklyLeaguePoints;
  final String claimedWeeklyRewardKey;
  final int sessionCount;

  PrismSaveData copyWith({
    int? bestEndlessScore,
    int? bestBlitzScore,
    int? currentQuestStage,
    Map<int, int>? questStarsByStage,
    Set<String>? solvedDailyDates,
    Set<String>? unlockedAchievementIds,
    PlayerStats? stats,
    int? prismShards,
    int? bonusHints,
    int? bonusNovas,
    int? bonusUndos,
    int? bonusShuffles,
    BlockSkinId? selectedSkinId,
    Set<BlockSkinId>? unlockedSkinIds,
    Map<String, Object?>? savedRunJson,
    bool clearSavedRun = false,
    int? loginStreak,
    String? lastClaimDateKey,
    String? missionDateKey,
    Map<String, int>? missionProgress,
    Set<String>? claimedMissionIds,
    bool? adsRemoved,
    PrismThemeId? themeId,
    bool? autoStageTheme,
    AppLocale? locale,
    bool? soundEnabled,
    bool? hapticsEnabled,
    bool? reducedMotion,
    String? playerId,
    String? playerName,
    String? weeklyLeagueKey,
    int? weeklyLeaguePoints,
    String? claimedWeeklyRewardKey,
    int? sessionCount,
  }) {
    return PrismSaveData(
      bestEndlessScore: bestEndlessScore ?? this.bestEndlessScore,
      bestBlitzScore: bestBlitzScore ?? this.bestBlitzScore,
      currentQuestStage: currentQuestStage ?? this.currentQuestStage,
      questStarsByStage: questStarsByStage ?? this.questStarsByStage,
      solvedDailyDates: solvedDailyDates ?? this.solvedDailyDates,
      unlockedAchievementIds:
          unlockedAchievementIds ?? this.unlockedAchievementIds,
      stats: stats ?? this.stats,
      prismShards: prismShards ?? this.prismShards,
      bonusHints: bonusHints ?? this.bonusHints,
      bonusNovas: bonusNovas ?? this.bonusNovas,
      bonusUndos: bonusUndos ?? this.bonusUndos,
      bonusShuffles: bonusShuffles ?? this.bonusShuffles,
      selectedSkinId: selectedSkinId ?? this.selectedSkinId,
      unlockedSkinIds: unlockedSkinIds ?? this.unlockedSkinIds,
      savedRunJson: clearSavedRun
          ? null
          : (savedRunJson ?? this.savedRunJson),
      loginStreak: loginStreak ?? this.loginStreak,
      lastClaimDateKey: lastClaimDateKey ?? this.lastClaimDateKey,
      missionDateKey: missionDateKey ?? this.missionDateKey,
      missionProgress: missionProgress ?? this.missionProgress,
      claimedMissionIds: claimedMissionIds ?? this.claimedMissionIds,
      adsRemoved: adsRemoved ?? this.adsRemoved,
      themeId: themeId ?? this.themeId,
      autoStageTheme: autoStageTheme ?? this.autoStageTheme,
      locale: locale ?? this.locale,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      reducedMotion: reducedMotion ?? this.reducedMotion,
      playerId: playerId ?? this.playerId,
      playerName: playerName ?? this.playerName,
      weeklyLeagueKey: weeklyLeagueKey ?? this.weeklyLeagueKey,
      weeklyLeaguePoints: weeklyLeaguePoints ?? this.weeklyLeaguePoints,
      claimedWeeklyRewardKey:
          claimedWeeklyRewardKey ?? this.claimedWeeklyRewardKey,
      sessionCount: sessionCount ?? this.sessionCount,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'bestEndlessScore': bestEndlessScore,
    'bestBlitzScore': bestBlitzScore,
    'currentQuestStage': currentQuestStage,
    'questStarsByStage': <String, int>{
      for (final e in questStarsByStage.entries) '${e.key}': e.value,
    },
    'solvedDailyDates': solvedDailyDates.toList()..sort(),
    'unlockedAchievementIds': unlockedAchievementIds.toList()..sort(),
    'stats': stats.toJson(),
    'prismShards': prismShards,
    'bonusHints': bonusHints,
    'bonusNovas': bonusNovas,
    'bonusUndos': bonusUndos,
    'bonusShuffles': bonusShuffles,
    'selectedSkinId': selectedSkinId.name,
    'unlockedSkinIds': unlockedSkinIds.map((s) => s.name).toList()..sort(),
    if (savedRunJson != null) 'savedRunJson': savedRunJson,
    'loginStreak': loginStreak,
    'lastClaimDateKey': lastClaimDateKey,
    'missionDateKey': missionDateKey,
    'missionProgress': missionProgress,
    'claimedMissionIds': claimedMissionIds.toList()..sort(),
    'adsRemoved': adsRemoved,
    'themeId': themeId.name,
    'autoStageTheme': autoStageTheme,
    'locale': locale.name,
    'soundEnabled': soundEnabled,
    'hapticsEnabled': hapticsEnabled,
    'reducedMotion': reducedMotion,
    'playerId': playerId,
    'playerName': playerName,
    'weeklyLeagueKey': weeklyLeagueKey,
    'weeklyLeaguePoints': weeklyLeaguePoints,
    'claimedWeeklyRewardKey': claimedWeeklyRewardKey,
    'sessionCount': sessionCount,
  };

  static PrismSaveData fromJson(Map<String, Object?> json) {
    final stars = <int, int>{};
    final rawStars = json['questStarsByStage'];
    if (rawStars is Map<Object?, Object?>) {
      for (final entry in rawStars.entries) {
        final k = int.tryParse('${entry.key}');
        final v = entry.value;
        if (k != null && v is int) {
          stars[k] = v.clamp(1, 3);
        }
      }
    }

    final daily = <String>{};
    final rawDaily = json['solvedDailyDates'];
    if (rawDaily is List<Object?>) {
      for (final item in rawDaily) {
        if (item is String) daily.add(item);
      }
    }

    final trophies = <String>{};
    final rawTrophies = json['unlockedAchievementIds'];
    if (rawTrophies is List<Object?>) {
      for (final item in rawTrophies) {
        if (item is String) trophies.add(item);
      }
    }

    final mProgress = <String, int>{};
    final rawMProg = json['missionProgress'];
    if (rawMProg is Map<Object?, Object?>) {
      for (final entry in rawMProg.entries) {
        if (entry.key is String && entry.value is int) {
          mProgress[entry.key! as String] = entry.value! as int;
        }
      }
    }

    final claimedMissions = <String>{};
    final rawClaimed = json['claimedMissionIds'];
    if (rawClaimed is List<Object?>) {
      for (final item in rawClaimed) {
        if (item is String) claimedMissions.add(item);
      }
    }

    final unlockedSkins = <BlockSkinId>{BlockSkinId.crystal};
    final rawSkins = json['unlockedSkinIds'];
    if (rawSkins is List<Object?>) {
      for (final item in rawSkins) {
        if (item is String) {
          unlockedSkins.add(BlockSkinCatalog.fromName(item));
        }
      }
    }
    final selectedSkin = BlockSkinCatalog.fromName(
      json['selectedSkinId'] is String ? json['selectedSkinId']! as String : null,
    );
    final effectiveSkin = unlockedSkins.contains(selectedSkin)
        ? selectedSkin
        : BlockSkinId.crystal;

    Map<String, Object?>? parsedRun;
    final rawRun = json['savedRunJson'];
    if (rawRun is Map<Object?, Object?>) {
      parsedRun = <String, Object?>{
        for (final e in rawRun.entries)
          if (e.key is String) e.key! as String: e.value,
      };
    }

    final rawStats = json['stats'];
    final stats = rawStats is Map<Object?, Object?>
        ? PlayerStats.fromJson(rawStats)
        : const PlayerStats();

    final themeName = json['themeId'] is String
        ? json['themeId']! as String
        : '';
    final theme = PrismThemeId.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => PrismThemeId.ceramic,
    );

    return PrismSaveData(
      bestEndlessScore: json['bestEndlessScore'] is int
          ? json['bestEndlessScore']! as int
          : 0,
      bestBlitzScore: json['bestBlitzScore'] is int
          ? json['bestBlitzScore']! as int
          : 0,
      currentQuestStage: json['currentQuestStage'] is int
          ? (json['currentQuestStage']! as int).clamp(1, 1000)
          : 1,
      questStarsByStage: stars,
      solvedDailyDates: daily,
      unlockedAchievementIds: trophies,
      stats: stats,
      prismShards: json['prismShards'] is int ? json['prismShards']! as int : 50,
      bonusHints: json['bonusHints'] is int ? json['bonusHints']! as int : 2,
      bonusNovas: json['bonusNovas'] is int ? json['bonusNovas']! as int : 1,
      bonusUndos: json['bonusUndos'] is int ? json['bonusUndos']! as int : 2,
      bonusShuffles: json['bonusShuffles'] is int
          ? json['bonusShuffles']! as int
          : 2,
      selectedSkinId: effectiveSkin,
      unlockedSkinIds: unlockedSkins,
      savedRunJson: parsedRun,
      loginStreak: json['loginStreak'] is int ? json['loginStreak']! as int : 0,
      lastClaimDateKey: json['lastClaimDateKey'] is String
          ? json['lastClaimDateKey']! as String
          : '',
      missionDateKey: json['missionDateKey'] is String
          ? json['missionDateKey']! as String
          : '',
      missionProgress: mProgress,
      claimedMissionIds: claimedMissions,
      adsRemoved: json['adsRemoved'] == true,
      themeId: theme,
      autoStageTheme: json['autoStageTheme'] != false,
      locale: json['locale'] == 'en' ? AppLocale.en : AppLocale.tr,
      soundEnabled: json['soundEnabled'] != false,
      hapticsEnabled: json['hapticsEnabled'] != false,
      reducedMotion: json['reducedMotion'] == true,
      playerId: json['playerId'] is String ? json['playerId']! as String : '',
      playerName: json['playerName'] is String &&
              (json['playerName']! as String).trim().isNotEmpty
          ? (json['playerName']! as String).trim()
          : 'PrismArchitect',
      weeklyLeagueKey: json['weeklyLeagueKey'] is String
          ? json['weeklyLeagueKey']! as String
          : '',
      weeklyLeaguePoints: json['weeklyLeaguePoints'] is int
          ? json['weeklyLeaguePoints']! as int
          : 0,
      claimedWeeklyRewardKey: json['claimedWeeklyRewardKey'] is String
          ? json['claimedWeeklyRewardKey']! as String
          : '',
      sessionCount: json['sessionCount'] is int ? json['sessionCount']! as int : 0,
    );
  }
}

abstract class PrismStorage {
  Future<PrismSaveData> load();
  Future<void> save(PrismSaveData data);
}

class PlatformPrismStorage implements PrismStorage {
  PlatformPrismStorage({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.prismforge/storage');

  static const String _storageKey = 'prism_forge_save_v2';
  final MethodChannel _channel;
  PrismSaveData _fallback = const PrismSaveData();

  @override
  Future<PrismSaveData> load() async {
    try {
      final raw = await _channel.invokeMethod<String>('read', <String, String>{
        'key': _storageKey,
      });
      if (raw == null || raw.isEmpty) return _fallback;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        _fallback = PrismSaveData.fromJson(decoded);
        return _fallback;
      }
    } on MissingPluginException {
      return _fallback;
    } on PlatformException {
      return _fallback;
    } on FormatException {
      return _fallback;
    }
    return _fallback;
  }

  @override
  Future<void> save(PrismSaveData data) async {
    _fallback = data;
    try {
      await _channel.invokeMethod<void>('write', <String, String>{
        'key': _storageKey,
        'value': jsonEncode(data.toJson()),
      });
    } on MissingPluginException {
      // Safe no-op in headless/test environments.
    } on PlatformException {
      // Preserve in-memory fallback if native store unavailable.
    }
  }
}

class MemoryPrismStorage implements PrismStorage {
  MemoryPrismStorage([this._data = const PrismSaveData()]);

  PrismSaveData _data;

  @override
  Future<PrismSaveData> load() async => _data;

  @override
  Future<void> save(PrismSaveData data) async {
    _data = data;
  }
}
