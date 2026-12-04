/// Pure-Dart 7-Day Crystal Login Streak Chest & Rotating Daily Missions engine
/// for PRISM FORGE (Prizma Döküm).
///
/// Zero Flutter dependencies so it is exhaustively verified offline in
/// `tool/verify_engine.dart`.
library;

import 'models.dart';
import 'shapes.dart';

/// Reward bundle granted from Daily Login Chests or Daily Missions.
class RewardBundle {
  const RewardBundle({
    this.shards = 0,
    this.hints = 0,
    this.novas = 0,
  });

  final int shards;
  final int hints;
  final int novas;

  RewardBundle doubled() => RewardBundle(
    shards: shards * 2,
    hints: hints * 2,
    novas: novas * 2,
  );
}

/// Single day entry in the 7-day Crystal Login Streak calendar.
class DailyRewardDay {
  const DailyRewardDay({
    required this.dayIndex,
    required this.title,
    required this.emoji,
    required this.reward,
  });

  /// 1..7
  final int dayIndex;
  final LocalizedText title;
  final String emoji;
  final RewardBundle reward;
}

class DailyRewardCatalog {
  const DailyRewardCatalog._();

  static const List<DailyRewardDay> days = <DailyRewardDay>[
    DailyRewardDay(
      dayIndex: 1,
      title: LocalizedText(tr: '1. Gün', en: 'Day 1'),
      emoji: '💎',
      reward: RewardBundle(shards: 30, hints: 1),
    ),
    DailyRewardDay(
      dayIndex: 2,
      title: LocalizedText(tr: '2. Gün', en: 'Day 2'),
      emoji: '💡',
      reward: RewardBundle(shards: 45, hints: 2),
    ),
    DailyRewardDay(
      dayIndex: 3,
      title: LocalizedText(tr: '3. Gün', en: 'Day 3'),
      emoji: '⚡',
      reward: RewardBundle(shards: 60, novas: 1),
    ),
    DailyRewardDay(
      dayIndex: 4,
      title: LocalizedText(tr: '4. Gün', en: 'Day 4'),
      emoji: '✨',
      reward: RewardBundle(shards: 80, hints: 2),
    ),
    DailyRewardDay(
      dayIndex: 5,
      title: LocalizedText(tr: '5. Gün', en: 'Day 5'),
      emoji: '🔥',
      reward: RewardBundle(shards: 100, hints: 1, novas: 1),
    ),
    DailyRewardDay(
      dayIndex: 6,
      title: LocalizedText(tr: '6. Gün', en: 'Day 6'),
      emoji: '🌈',
      reward: RewardBundle(shards: 140, hints: 2, novas: 1),
    ),
    DailyRewardDay(
      dayIndex: 7,
      title: LocalizedText(tr: '7. Gün 👑', en: 'Day 7 👑'),
      emoji: '👑',
      reward: RewardBundle(shards: 250, hints: 3, novas: 2),
    ),
  ];

  /// Computes the next streak day (1..7) given [lastClaimDateKey] and [todayKey].
  /// Returns `null` if already claimed today.
  static int? computeNextClaimDay({
    required int currentStreak,
    required String lastClaimDateKey,
    required String todayKey,
  }) {
    if (lastClaimDateKey == todayKey) return null;
    if (lastClaimDateKey.isEmpty) return 1;

    final lastDt = _parseDateKey(lastClaimDateKey);
    final todayDt = _parseDateKey(todayKey);
    if (lastDt == null || todayDt == null) return 1;

    final diffDays = todayDt.difference(lastDt).inDays;
    if (diffDays == 1) {
      return (currentStreak % 7) + 1;
    }
    return 1;
  }

  static DailyRewardDay forDay(int dayIndex) =>
      days[(dayIndex - 1).clamp(0, days.length - 1)];

  static DateTime? _parseDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime.utc(y, m, d);
  }
}

/// Stat categories tracked by rotating Daily Missions.
enum DailyMissionMetric {
  linesCleared,
  resonances,
  frostCracked,
  locksBroken,
  synthesizedCores,
  refractionChains,
  temperedWildcards,
  stagesCleared,
}

/// Deterministic daily quest objective refreshed every calendar day.
class DailyMissionSpec {
  const DailyMissionSpec({
    required this.id,
    required this.metric,
    required this.target,
    required this.emoji,
    required this.title,
    required this.reward,
  });

  final String id;
  final DailyMissionMetric metric;
  final int target;
  final String emoji;
  final LocalizedText title;
  final RewardBundle reward;
}

class DailyMissionCatalog {
  const DailyMissionCatalog._();

  static const List<DailyMissionSpec> pool = <DailyMissionSpec>[
    DailyMissionSpec(
      id: 'm_lines_12',
      metric: DailyMissionMetric.linesCleared,
      target: 12,
      emoji: '⚡',
      title: LocalizedText(
        tr: '12 satır veya sütun temizle',
        en: 'Clear 12 rows or columns',
      ),
      reward: RewardBundle(shards: 35, hints: 1),
    ),
    DailyMissionSpec(
      id: 'm_res_3',
      metric: DailyMissionMetric.resonances,
      target: 3,
      emoji: '🌈',
      title: LocalizedText(
        tr: '3 kez Prizma Rezonansı (×1.5) tetikle',
        en: 'Trigger Prism Resonance (×1.5) 3 times',
      ),
      reward: RewardBundle(shards: 50, hints: 1),
    ),
    DailyMissionSpec(
      id: 'm_frost_6',
      metric: DailyMissionMetric.frostCracked,
      target: 6,
      emoji: '❄️',
      title: LocalizedText(
        tr: '6 adet Buz kristalini çatlat',
        en: 'Crack 6 Frosted Crystals',
      ),
      reward: RewardBundle(shards: 45, hints: 1),
    ),
    DailyMissionSpec(
      id: 'm_locks_3',
      metric: DailyMissionMetric.locksBroken,
      target: 3,
      emoji: '🔒',
      title: LocalizedText(
        tr: '3 Kilitli Mühür parçala',
        en: 'Shatter 3 Locked Keystones',
      ),
      reward: RewardBundle(shards: 60, novas: 1),
    ),
    DailyMissionSpec(
      id: 'm_synth_2',
      metric: DailyMissionMetric.synthesizedCores,
      target: 2,
      emoji: '★',
      title: LocalizedText(
        tr: '2×2 karelerle 2 yeni ★ Çekirdek dök',
        en: 'Synthesize 2 ★ Prism Cores via 2×2 quads',
      ),
      reward: RewardBundle(shards: 50, hints: 1),
    ),
    DailyMissionSpec(
      id: 'm_laser_2',
      metric: DailyMissionMetric.refractionChains,
      target: 2,
      emoji: '🔦',
      title: LocalizedText(
        tr: '2 kez ★→★ Optik Lazer Zinciri kur',
        en: 'Fire 2 ★→★ Optical Laser Chains',
      ),
      reward: RewardBundle(shards: 55, novas: 1),
    ),
    DailyMissionSpec(
      id: 'm_anvil_1',
      metric: DailyMissionMetric.temperedWildcards,
      target: 1,
      emoji: '⚒️',
      title: LocalizedText(
        tr: 'Örs’te 1 adet 🌈 Joker ★ dök',
        en: 'Temper 1 🌈 Wildcard ★ in the Anvil',
      ),
      reward: RewardBundle(shards: 45, hints: 1),
    ),
    DailyMissionSpec(
      id: 'm_stage_2',
      metric: DailyMissionMetric.stagesCleared,
      target: 2,
      emoji: '🏆',
      title: LocalizedText(
        tr: '2 Görev Bölümü tamamla',
        en: 'Complete 2 Quest Stages',
      ),
      reward: RewardBundle(shards: 75, hints: 1, novas: 1),
    ),
  ];

  /// Deterministically picks 3 distinct daily missions for [dateKey] ('YYYY-MM-DD').
  static List<DailyMissionSpec> forDate(String dateKey) {
    final rng = SeededRandom(
      SeededRandom.hashString('prism_forge_missions_$dateKey'),
    );
    final indices = List<int>.generate(pool.length, (i) => i);
    for (var i = indices.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final tmp = indices[i];
      indices[i] = indices[j];
      indices[j] = tmp;
    }
    return <DailyMissionSpec>[
      pool[indices[0]],
      pool[indices[1]],
      pool[indices[2]],
    ];
  }
}
