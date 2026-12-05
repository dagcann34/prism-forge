/// Pure-Dart Weekly Prism League, Cross-Device Transfer Codec, LiveOps Remote
/// Config, and Viral Share Card Formatter for PRISM FORGE.
///
/// Zero Flutter dependencies so every rule, checksum, CRDT merge, and ISO week
/// tournament calculation can be verified offline via `dart tool/verify_engine.dart`.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'models.dart';
import 'shapes.dart';

/// 6 competitive tiers in PRISM FORGE's Weekly Prism League.
enum LeagueTier { bronze, silver, gold, diamond, master, grandmaster }

extension LeagueTierMeta on LeagueTier {
  String get emoji => switch (this) {
    LeagueTier.bronze => '🥉',
    LeagueTier.silver => '🥈',
    LeagueTier.gold => '🥇',
    LeagueTier.diamond => '💎',
    LeagueTier.master => '👑',
    LeagueTier.grandmaster => '🌌',
  };

  LocalizedText get title => switch (this) {
    LeagueTier.bronze => const LocalizedText(tr: 'Bronz Lig', en: 'Bronze League'),
    LeagueTier.silver => const LocalizedText(tr: 'Gümüş Lig', en: 'Silver League'),
    LeagueTier.gold => const LocalizedText(tr: 'Altın Lig', en: 'Gold League'),
    LeagueTier.diamond => const LocalizedText(
      tr: 'Elmas Lig',
      en: 'Diamond League',
    ),
    LeagueTier.master => const LocalizedText(tr: 'Usta Ligi', en: 'Master League'),
    LeagueTier.grandmaster => const LocalizedText(
      tr: 'Büyük Usta',
      en: 'Grandmaster',
    ),
  };

  int get minPoints => switch (this) {
    LeagueTier.bronze => 0,
    LeagueTier.silver => 1500,
    LeagueTier.gold => 4500,
    LeagueTier.diamond => 9500,
    LeagueTier.master => 18000,
    LeagueTier.grandmaster => 32000,
  };

  int? get nextTierPoints => switch (this) {
    LeagueTier.bronze => 1500,
    LeagueTier.silver => 4500,
    LeagueTier.gold => 9500,
    LeagueTier.diamond => 18000,
    LeagueTier.master => 32000,
    LeagueTier.grandmaster => null,
  };

  int get baseShardPayout => switch (this) {
    LeagueTier.bronze => 40,
    LeagueTier.silver => 75,
    LeagueTier.gold => 120,
    LeagueTier.diamond => 180,
    LeagueTier.master => 260,
    LeagueTier.grandmaster => 400,
  };
}

/// Single ranked player row in the Weekly Prism League standings.
class LeagueEntry {
  const LeagueEntry({
    required this.rank,
    required this.playerId,
    required this.name,
    required this.points,
    required this.tier,
    this.isLocalPlayer = false,
  });

  final int rank;
  final String playerId;
  final String name;
  final int points;
  final LeagueTier tier;
  final bool isLocalPlayer;

  Map<String, Object?> toJson() => <String, Object?>{
    'rank': rank,
    'playerId': playerId,
    'name': name,
    'points': points,
    'tier': tier.name,
  };

  static LeagueEntry? fromJson(Map<Object?, Object?> raw) {
    final name = raw['name'];
    final points = raw['points'];
    if (name is! String || points is! int) return null;
    final id = raw['playerId'] is String ? raw['playerId']! as String : name;
    final rank = raw['rank'] is int ? raw['rank']! as int : 0;
    return LeagueEntry(
      rank: rank,
      playerId: id,
      name: name,
      points: math.max(0, points),
      tier: WeeklyLeagueCatalog.tierForPoints(points),
    );
  }
}

/// Weekly Prism League payout earned at the end of a completed week.
class WeeklyLeagueReward {
  const WeeklyLeagueReward({
    required this.shards,
    required this.undos,
    required this.shuffles,
    required this.hints,
  });

  final int shards;
  final int undos;
  final int shuffles;
  final int hints;

  String shortLabel() =>
      '+$shards💎${undos > 0 ? ' +$undos↩' : ''}${shuffles > 0 ? ' +$shuffles🔀' : ''}${hints > 0 ? ' +$hints💡' : ''}';
}

/// Deterministic ISO-week tournament engine blending live backend standings
/// with offline tier-matched global rivals so the league is always alive.
class WeeklyLeagueCatalog {
  const WeeklyLeagueCatalog._();

  static const List<String> _rivalNames = <String>[
    'NovaKira',
    'AetherFox',
    'Solstice99',
    'PrismVex',
    'LumenArc',
    'ZephyrTR',
    'CobaltKai',
    'KrystalM',
    'OpalDrift',
    'ValkyrieX',
    'QuartzNeo',
    'AuroraSen',
    'OrionLux',
    'SaffronIQ',
    'NebulaRay',
    'MiragePro',
  ];

  /// Returns ISO-8601 week key such as `'2026-W49'`.
  static String isoWeekKey(DateTime dt) {
    final utc = DateTime.utc(dt.year, dt.month, dt.day);
    final thursday = utc.add(Duration(days: DateTime.thursday - utc.weekday));
    final firstJan = DateTime.utc(thursday.year, 1, 1);
    final dayOfYear = thursday.difference(firstJan).inDays + 1;
    final week = ((dayOfYear - 1) ~/ 7) + 1;
    return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
  }

  /// Remaining whole days until next Monday UTC weekly league reset (`1..7`).
  static int daysUntilReset(DateTime dt) {
    final utc = DateTime.utc(dt.year, dt.month, dt.day);
    final left = 8 - utc.weekday;
    return left <= 0 ? 7 : left;
  }

  /// Resolves the player's current League Tier from accumulated weekly points.
  static LeagueTier tierForPoints(int points) {
    if (points >= LeagueTier.grandmaster.minPoints) {
      return LeagueTier.grandmaster;
    }
    if (points >= LeagueTier.master.minPoints) return LeagueTier.master;
    if (points >= LeagueTier.diamond.minPoints) return LeagueTier.diamond;
    if (points >= LeagueTier.gold.minPoints) return LeagueTier.gold;
    if (points >= LeagueTier.silver.minPoints) return LeagueTier.silver;
    return LeagueTier.bronze;
  }

  /// Computes weekly payout for [rank] (1-indexed) and [tier].
  static WeeklyLeagueReward rewardForRank(int rank, LeagueTier tier) {
    final base = tier.baseShardPayout;
    if (rank == 1) {
      return WeeklyLeagueReward(
        shards: (base * 2.0).round(),
        undos: 3,
        shuffles: 3,
        hints: 3,
      );
    }
    if (rank <= 3) {
      return WeeklyLeagueReward(
        shards: (base * 1.5).round(),
        undos: 2,
        shuffles: 2,
        hints: 2,
      );
    }
    if (rank <= 10) {
      return WeeklyLeagueReward(
        shards: base,
        undos: 1,
        shuffles: 1,
        hints: 1,
      );
    }
    return WeeklyLeagueReward(
      shards: math.max(25, (base * 0.6).round()),
      undos: 1,
      shuffles: 0,
      hints: 1,
    );
  }

  /// Builds ranked standings for [weekKey]. When [remoteEntries] from the
  /// live backend are supplied, they are merged with the local player; otherwise
  /// deterministic week-seeded tier rivals populate the top 10.
  static List<LeagueEntry> buildStandings({
    required String weekKey,
    required String playerId,
    required String playerName,
    required int playerPoints,
    List<LeagueEntry> remoteEntries = const <LeagueEntry>[],
  }) {
    final pool = <String, LeagueEntry>{};

    if (remoteEntries.isNotEmpty) {
      for (final e in remoteEntries) {
        pool[e.playerId] = e;
      }
    } else {
      final tier = tierForPoints(playerPoints);
      final floor = tier.minPoints;
      final ceiling = tier.nextTierPoints ?? (floor + 18000);
      final span = math.max(1200, ceiling - floor);
      final rng = SeededRandom(
        SeededRandom.hashString('prism_league_${weekKey}_${tier.name}'),
      );

      final names = List<String>.from(_rivalNames);
      for (var i = names.length - 1; i > 0; i--) {
        final j = rng.nextInt(i + 1);
        final tmp = names[i];
        names[i] = names[j];
        names[j] = tmp;
      }

      for (var i = 0; i < 9; i++) {
        final frac = 0.14 + (i / 9.0) * 0.84 + rng.nextDouble() * 0.08;
        final pts = ((floor + (span * frac).round()) ~/ 10) * 10;
        final rid = 'rival_${weekKey}_$i';
        pool[rid] = LeagueEntry(
          rank: 0,
          playerId: rid,
          name: names[i % names.length],
          points: pts,
          tier: tierForPoints(pts),
        );
      }
    }

    final cleanName = playerName.trim().isEmpty ? 'PrismPlayer' : playerName.trim();
    pool[playerId] = LeagueEntry(
      rank: 0,
      playerId: playerId,
      name: cleanName,
      points: math.max(0, playerPoints),
      tier: tierForPoints(playerPoints),
      isLocalPlayer: true,
    );

    final sorted = pool.values.toList()
      ..sort((a, b) {
        final cmp = b.points.compareTo(a.points);
        if (cmp != 0) return cmp;
        if (a.isLocalPlayer && !b.isLocalPlayer) return -1;
        if (b.isLocalPlayer && !a.isLocalPlayer) return 1;
        return a.name.compareTo(b.name);
      });

    return <LeagueEntry>[
      for (var i = 0; i < sorted.length; i++)
        LeagueEntry(
          rank: i + 1,
          playerId: sorted[i].playerId,
          name: sorted[i].name,
          points: sorted[i].points,
          tier: sorted[i].tier,
          isLocalPlayer: sorted[i].isLocalPlayer,
        ),
    ];
  }
}

/// LiveOps Remote Config fetched from GitHub Pages (`site/remote-config.json`)
/// or custom backend `/v1/config`, with safe offline defaults.
class LiveOpsConfig {
  const LiveOpsConfig({
    this.schemaVersion = 1,
    this.minRecommendedVersion = '1.1.0',
    this.shardMultiplier = 1,
    this.interstitialCooldownSeconds = 180,
    this.featuredSkinId = 'cosmicPrism',
    this.eventBannerTr = '',
    this.eventBannerEn = '',
    this.weeklyLeagueEnabled = true,
    this.remoteSynced = false,
  });

  final int schemaVersion;
  final String minRecommendedVersion;
  final int shardMultiplier;
  final int interstitialCooldownSeconds;
  final String featuredSkinId;
  final String eventBannerTr;
  final String eventBannerEn;
  final bool weeklyLeagueEnabled;
  final bool remoteSynced;

  bool get hasActiveEvent =>
      shardMultiplier > 1 ||
      eventBannerTr.isNotEmpty ||
      eventBannerEn.isNotEmpty;

  String resolveBanner(AppLocale locale) =>
      locale == AppLocale.tr ? eventBannerTr : eventBannerEn;

  static LiveOpsConfig fromJson(
    Map<Object?, Object?> raw, {
    bool remoteSynced = true,
  }) {
    int readInt(String k, int fallback, int minV, int maxV) {
      final v = raw[k];
      return v is int ? v.clamp(minV, maxV) : fallback;
    }

    String readStr(String k, String fallback) {
      final v = raw[k];
      return v is String ? v : fallback;
    }

    return LiveOpsConfig(
      schemaVersion: readInt('schemaVersion', 1, 1, 99),
      minRecommendedVersion: readStr('minRecommendedVersion', '1.1.0'),
      shardMultiplier: readInt('shardMultiplier', 1, 1, 5),
      interstitialCooldownSeconds: readInt(
        'interstitialCooldownSeconds',
        180,
        90,
        600,
      ),
      featuredSkinId: readStr('featuredSkinId', 'cosmicPrism'),
      eventBannerTr: readStr('eventBannerTr', ''),
      eventBannerEn: readStr('eventBannerEn', ''),
      weeklyLeagueEnabled: raw['weeklyLeagueEnabled'] != false,
      remoteSynced: remoteSynced,
    );
  }
}

/// Cross-Device Portable Cloud Save Transfer Code (`PF1-...`) & Conflict-Free
/// Save Merger. Lets players back up and move 1,000-stage progress between
/// Android & iOS devices with zero forced login or email!
class CloudSaveCodec {
  const CloudSaveCodec._();

  static const String _prefix = 'PF1-';

  /// FNV-1a 32-bit hex checksum to detect typos or corrupted transfer codes.
  static String checksum32(String input) {
    var hash = 0x811c9dc5;
    for (final unit in utf8.encode(input)) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  /// Encodes a save JSON map (omitting bulky ephemeral `savedRunJson`) into a
  /// compact, checksum-protected Base64URL string (`PF1-<payload>.<hash>`).
  static String encodeTransferCode(Map<String, Object?> saveJson) {
    final compact = Map<String, Object?>.from(saveJson)..remove('savedRunJson');
    final bytes = utf8.encode(jsonEncode(compact));
    final payload = base64UrlEncode(bytes).replaceAll('=', '');
    final check = checksum32(payload);
    return '$_prefix$payload.$check';
  }

  /// Decodes and integrity-verifies a `PF1-...` transfer code.
  /// Returns `null` if malformed, truncated, or tampered with.
  static Map<String, Object?>? decodeTransferCode(String rawCode) {
    final trimmed = rawCode.trim().replaceAll(RegExp(r'\s+'), '');
    if (!trimmed.startsWith(_prefix)) return null;
    final body = trimmed.substring(_prefix.length);
    final dot = body.lastIndexOf('.');
    if (dot <= 0 || dot >= body.length - 1) return null;

    final payload = body.substring(0, dot);
    final check = body.substring(dot + 1).toLowerCase();
    if (checksum32(payload) != check) return null;

    try {
      final padded = base64Url.normalize(payload);
      final decoded = jsonDecode(utf8.decode(base64Url.decode(padded)));
      if (decoded is! Map<Object?, Object?>) return null;
      return <String, Object?>{
        for (final e in decoded.entries)
          if (e.key is String) e.key! as String: e.value,
      };
    } catch (_) {
      return null;
    }
  }

  /// Conflict-free merge between [local] and [remote] save JSON maps:
  /// preserves the highest stage progress, max stars per stage, union of
  /// unlocked skins/achievements/daily dates, and max high scores!
  static Map<String, Object?> mergeSaveMaps(
    Map<String, Object?> local,
    Map<String, Object?> remote,
  ) {
    int maxInt(String k, [int fallback = 0]) {
      final a = local[k] is int ? local[k]! as int : fallback;
      final b = remote[k] is int ? remote[k]! as int : fallback;
      return math.max(a, b);
    }

    List<String> unionStrings(String k) {
      final s = <String>{};
      for (final src in <Map<String, Object?>>[local, remote]) {
        final raw = src[k];
        if (raw is List<Object?>) {
          for (final item in raw) {
            if (item is String) s.add(item);
          }
        }
      }
      return s.toList()..sort();
    }

    final mergedStars = <String, int>{};
    for (final src in <Map<String, Object?>>[local, remote]) {
      final raw = src['questStarsByStage'];
      if (raw is Map<Object?, Object?>) {
        for (final e in raw.entries) {
          final k = '${e.key}';
          final v = e.value;
          if (v is int) {
            final cur = mergedStars[k] ?? 0;
            mergedStars[k] = math.max(cur, v.clamp(1, 3));
          }
        }
      }
    }

    final merged = Map<String, Object?>.from(local);
    merged['bestEndlessScore'] = maxInt('bestEndlessScore');
    merged['bestBlitzScore'] = maxInt('bestBlitzScore');
    merged['currentQuestStage'] = maxInt('currentQuestStage', 1).clamp(1, 1000);
    merged['questStarsByStage'] = mergedStars;
    merged['solvedDailyDates'] = unionStrings('solvedDailyDates');
    merged['unlockedAchievementIds'] = unionStrings('unlockedAchievementIds');
    final skins = unionStrings('unlockedSkinIds');
    if (!skins.contains('crystal')) skins.add('crystal');
    merged['unlockedSkinIds'] = skins..sort();
    merged['prismShards'] = maxInt('prismShards', 50);
    merged['bonusHints'] = maxInt('bonusHints', 2);
    merged['bonusNovas'] = maxInt('bonusNovas', 1);
    merged['bonusUndos'] = maxInt('bonusUndos', 2);
    merged['bonusShuffles'] = maxInt('bonusShuffles', 2);
    merged['loginStreak'] = maxInt('loginStreak');
    merged['adsRemoved'] =
        local['adsRemoved'] == true || remote['adsRemoved'] == true;

    final localWeek = local['weeklyLeagueKey'] is String
        ? local['weeklyLeagueKey']! as String
        : '';
    final remoteWeek = remote['weeklyLeagueKey'] is String
        ? remote['weeklyLeagueKey']! as String
        : '';
    if (localWeek == remoteWeek) {
      merged['weeklyLeagueKey'] = localWeek;
      merged['weeklyLeaguePoints'] = maxInt('weeklyLeaguePoints');
    } else if (remoteWeek.compareTo(localWeek) > 0) {
      merged['weeklyLeagueKey'] = remoteWeek;
      merged['weeklyLeaguePoints'] = remote['weeklyLeaguePoints'] is int
          ? remote['weeklyLeaguePoints']! as int
          : 0;
    }

    return merged;
  }
}

/// Formats spoiler-free viral share cards for Clipboard / Social sharing.
class ShareCardFormatter {
  const ShareCardFormatter._();

  static String formatResult({
    required AppLocale locale,
    required GameMode mode,
    required int score,
    required bool victory,
    int stageNumber = 1,
    int stars = 0,
    bool isBoss = false,
    BossAbility bossAbility = BossAbility.none,
    int maxStreak = 0,
    String dailyDateKey = '',
  }) {
    final isTr = locale == AppLocale.tr;
    final starBar = stars > 0
        ? '${'★' * stars.clamp(1, 3)}${'☆' * (3 - stars.clamp(1, 3))}'
        : '';

    switch (mode) {
      case GameMode.quest:
        final bossTag = isBoss && bossAbility != BossAbility.none
            ? ' 👑 ${bossAbility.emoji}'
            : '';
        final status = victory
            ? (isTr ? 'Mühürlendi!' : 'Forged!')
            : (isTr ? 'Denemesi' : 'Attempt');
        return '✨ PRISM FORGE • #$stageNumber/1000$bossTag ${starBar.isNotEmpty ? '$starBar ' : ''}$status\n'
            '💎 ${isTr ? 'Skor' : 'Score'}: $score${maxStreak >= 2 ? ' • 🔥 ×$maxStreak' : ''}\n'
            '#PrismForge';
      case GameMode.daily:
        return '📅 PRISM FORGE • ${isTr ? 'Günlük' : 'Daily'} ($dailyDateKey) ${victory ? '✅' : '✨'}\n'
            '💎 ${isTr ? 'Skor' : 'Score'}: $score${maxStreak >= 2 ? ' • 🔥 ×$maxStreak' : ''}\n'
            '#PrismForge';
      case GameMode.blitz:
        return '⚡ PRISM FORGE • 90s Blitz\n'
            '💎 ${isTr ? 'Skor' : 'Score'}: $score${maxStreak >= 2 ? ' • 🔥 ×$maxStreak' : ''}\n'
            '#PrismForge';
      case GameMode.endless:
        return '♾️ PRISM FORGE • ${isTr ? 'Sonsuz Mod' : 'Endless Mode'}\n'
            '💎 ${isTr ? 'Skor' : 'Score'}: $score${maxStreak >= 2 ? ' • 🔥 ×$maxStreak' : ''}\n'
            '#PrismForge';
    }
  }
}
