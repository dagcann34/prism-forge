/// Modal bottom sheet displaying PRISM FORGE's 3 Rotating Daily Missions,
/// 12 unlockable Achievements, lifetime stats, accessibility toggles
/// (Haptics & Reduced Motion), optional Game Center / Google Play Games sync,
/// Google UMP Ad Privacy button, and Privacy Policy disclosure.
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../engine/daily_rewards.dart';
import '../../engine/league_cloud.dart';
import '../../engine/models.dart';
import '../../services/achievements_service.dart';
import '../../storage/prism_storage.dart';
import '../../theme/prism_themes.dart';

class TrophyHubSheet extends StatelessWidget {
  const TrophyHubSheet({
    super.key,
    required this.palette,
    required this.locale,
    required this.save,
    required this.gamesConnected,
    required this.onTapConnectGames,
    this.todayMissions = const <DailyMissionSpec>[],
    this.onClaimMission,
    this.onToggleHaptics,
    this.onToggleReducedMotion,
    this.privacyOptionsRequired = false,
    this.onTapPrivacyOptions,
    this.liveOps = const LiveOpsConfig(),
    this.leagueWeekKey = '',
    this.leagueStandings = const <LeagueEntry>[],
    this.canClaimWeeklyReward = false,
    this.onClaimWeeklyReward,
    this.onCopyTransferCode,
    this.onRestoreTransferCode,
    this.onSyncCloud,
    this.hasRemoteBackend = false,
  });

  final PrismPalette palette;
  final AppLocale locale;
  final PrismSaveData save;
  final bool gamesConnected;
  final VoidCallback onTapConnectGames;
  final List<DailyMissionSpec> todayMissions;
  final ValueChanged<DailyMissionSpec>? onClaimMission;
  final VoidCallback? onToggleHaptics;
  final VoidCallback? onToggleReducedMotion;
  final bool privacyOptionsRequired;
  final VoidCallback? onTapPrivacyOptions;
  final LiveOpsConfig liveOps;
  final String leagueWeekKey;
  final List<LeagueEntry> leagueStandings;
  final bool canClaimWeeklyReward;
  final VoidCallback? onClaimWeeklyReward;
  final VoidCallback? onCopyTransferCode;
  final ValueChanged<String>? onRestoreTransferCode;
  final VoidCallback? onSyncCloud;
  final bool hasRemoteBackend;

  @override
  Widget build(BuildContext context) {
    final unlockedCount = save.unlockedAchievementIds.length;
    final totalCount = AchievementCatalog.all.length;
    final isTr = locale == AppLocale.tr;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: palette.ink.withValues(alpha: 0.16)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: palette.mutedInk.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      isTr
                          ? 'Kupa Vitrini ($unlockedCount/$totalCount)'
                          : 'Trophy Vault ($unlockedCount/$totalCount)',
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  if (privacyOptionsRequired && onTapPrivacyOptions != null)
                    TextButton.icon(
                      key: const ValueKey<String>('privacy_options_button'),
                      onPressed: onTapPrivacyOptions,
                      icon: Icon(
                        Icons.privacy_tip_outlined,
                        size: 16,
                        color: palette.accent,
                      ),
                      label: Text(
                        isTr ? 'Reklam Gizliliği' : 'Ad Privacy',
                        style: TextStyle(
                          color: palette.accent,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: palette.mutedInk),
                  ),
                ],
              ),

              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // Inventory & Streak Summary Bar
                      Row(
                        children: <Widget>[
                          _miniStat('💎', '${save.prismShards}'),
                          const SizedBox(width: 6),
                          _miniStat('💡', '${save.bonusHints}'),
                          const SizedBox(width: 6),
                          _miniStat('⚡', '${save.bonusNovas}'),
                          const SizedBox(width: 6),
                          _miniStat(
                            isTr ? '🔥 Seri' : '🔥 Streak',
                            '${save.loginStreak}d',
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // Optional Game Center / Google Play Games Cloud Sync card (NO login wall!)
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: palette.surfaceElevated,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: palette.accent.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              gamesConnected
                                  ? Icons.cloud_done_rounded
                                  : Icons.sports_esports_rounded,
                              color: palette.accent,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Game Center / Play Games',
                                    style: TextStyle(
                                      color: palette.ink,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    gamesConnected
                                        ? (isTr
                                              ? 'Liderlik tablosu ve kupalar bağlı'
                                              : 'Leaderboards & trophies synced')
                                        : (isTr
                                              ? 'Giriş zorunlu değil — tek dokunuşla bağla'
                                              : 'Guest play active — optional 1-tap sync'),
                                    style: TextStyle(
                                      color: palette.mutedInk,
                                      fontSize: 10.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              key: const ValueKey<String>('connect_games_button'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.accent,
                                foregroundColor: palette.accentInk,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: gamesConnected
                                  ? null
                                  : onTapConnectGames,
                              child: Text(
                                gamesConnected
                                    ? (isTr ? 'Bağlı' : 'Synced')
                                    : (isTr ? 'Bağla' : 'Sync'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // 3 Rotating Daily Missions
                      if (todayMissions.isNotEmpty) ...<Widget>[
                        Text(
                          isTr ? '🎯 Günlük Görevler' : '🎯 Daily Missions',
                          style: TextStyle(
                            color: palette.accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        for (final m in todayMissions)
                          _missionCard(context, m, isTr),
                        const SizedBox(height: 10),
                      ],

                      // LiveOps Remote Event Banner (served via GitHub Pages / Backend)
                      if (liveOps.hasActiveEvent) ...<Widget>[
                        Container(
                          key: const ValueKey<String>('liveops_event_banner'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: palette.prismGold.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: palette.prismGold,
                              width: 1.4,
                            ),
                          ),
                          child: Text(
                            liveOps.resolveBanner(locale).isNotEmpty
                                ? liveOps.resolveBanner(locale)
                                : (isTr
                                      ? '🎉 Canlı Etkinlik: ${liveOps.shardMultiplier}×💎 Kristal!'
                                      : '🎉 Live Event: ${liveOps.shardMultiplier}×💎 Shards!'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: palette.ink,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Weekly Prism League Leaderboard & Tier Card
                      if (liveOps.weeklyLeagueEnabled &&
                          leagueStandings.isNotEmpty) ...<Widget>[
                        _buildWeeklyLeagueCard(context, isTr),
                        const SizedBox(height: 10),
                      ],

                      // Cross-Device Cloud Backup & PF1 Transfer Code Card
                      if (onCopyTransferCode != null ||
                          onRestoreTransferCode != null) ...<Widget>[
                        _buildCloudBackupCard(context, isTr),
                        const SizedBox(height: 10),
                      ],

                      // Accessibility & Haptics Quick Toggles
                      if (onToggleHaptics != null ||
                          onToggleReducedMotion != null) ...<Widget>[
                        Row(
                          children: <Widget>[
                            if (onToggleHaptics != null)
                              Expanded(
                                child: _toggleChip(
                                  key: const ValueKey<String>(
                                    'toggle_haptics_button',
                                  ),
                                  label: isTr ? 'Titreşim' : 'Haptics',
                                  active: save.hapticsEnabled,
                                  icon: Icons.vibration_rounded,
                                  onTap: () {
                                    onToggleHaptics!();
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ),
                            if (onToggleHaptics != null &&
                                onToggleReducedMotion != null)
                              const SizedBox(width: 8),
                            if (onToggleReducedMotion != null)
                              Expanded(
                                child: _toggleChip(
                                  key: const ValueKey<String>(
                                    'toggle_motion_button',
                                  ),
                                  label: isTr ? 'Sakin Efekt' : 'Reduced FX',
                                  active: save.reducedMotion,
                                  icon: Icons.motion_photos_off_rounded,
                                  onTap: () {
                                    onToggleReducedMotion!();
                                    Navigator.of(context).pop();
                                  },
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Compact lifetime stats row
                      Row(
                        children: <Widget>[
                          _miniStat(
                            isTr ? 'Satır' : 'Lines',
                            '${save.stats.totalLinesCleared}',
                          ),
                          const SizedBox(width: 6),
                          _miniStat(
                            isTr ? 'Rezonans' : 'Resonance',
                            '${save.stats.totalResonances}',
                          ),
                          const SizedBox(width: 6),
                          _miniStat(
                            isTr ? 'Lazer' : 'Lasers',
                            '${save.stats.totalRefractionChains}',
                          ),
                          const SizedBox(width: 6),
                          _miniStat(
                            isTr ? 'Döküm ★' : 'Forged ★',
                            '${save.stats.totalSynthesizedCores}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // 12 Achievement cards
                      for (final spec in AchievementCatalog.all) ...<Widget>[
                        _achievementCard(spec),
                        const SizedBox(height: 6),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  TextButton.icon(
                    key: const ValueKey<String>('privacy_policy_button'),
                    onPressed: () => _showPrivacyPolicyDialog(context, isTr),
                    icon: Icon(
                      Icons.shield_outlined,
                      size: 15,
                      color: palette.mutedInk,
                    ),
                    label: Text(
                      isTr ? 'Gizlilik Politikası' : 'Privacy Policy',
                      style: TextStyle(
                        color: palette.mutedInk,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    'v1.0 • PRISM FORGE',
                    style: TextStyle(
                      color: palette.mutedInk.withValues(alpha: 0.7),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _missionCard(
    BuildContext context,
    DailyMissionSpec m,
    bool isTr,
  ) {
    final cur = (save.missionProgress[m.id] ?? 0).clamp(0, m.target);
    final claimed = save.claimedMissionIds.contains(m.id);
    final ready = cur >= m.target && !claimed;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: ready
            ? palette.prismGold.withValues(alpha: 0.18)
            : palette.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ready
              ? palette.prismGold
              : palette.ink.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: <Widget>[
          Text(m.emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  m.title.resolve(locale),
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: (cur / m.target).clamp(0.0, 1.0),
                          minHeight: 5,
                          backgroundColor: palette.ink.withValues(alpha: 0.12),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            ready ? palette.prismGold : palette.accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$cur/${m.target}',
                      style: TextStyle(
                        color: palette.mutedInk,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (claimed)
            Icon(Icons.check_circle_rounded, color: palette.accent, size: 20)
          else if (ready && onClaimMission != null)
            ElevatedButton(
              key: ValueKey<String>('claim_mission_${m.id}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: palette.prismGold,
                foregroundColor: const Color(0xFF1C0E45),
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: () {
                onClaimMission!(m);
                Navigator.of(context).pop();
              },
              child: Text(
                isTr ? '+${m.reward.shards}💎 Al' : 'Claim +${m.reward.shards}💎',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            )
          else
            Text(
              '+${m.reward.shards}💎',
              style: TextStyle(
                color: palette.mutedInk,
                fontSize: 10.5,
                fontWeight: FontWeight.w900,
              ),
            ),
        ],
      ),
    );
  }

  Widget _toggleChip({
    required Key key,
    required String label,
    required bool active,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(11),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? palette.accent.withValues(alpha: 0.18)
              : palette.surfaceElevated,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(
            color: active
                ? palette.accent
                : palette.ink.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 15, color: active ? palette.accent : palette.mutedInk),
            const SizedBox(width: 6),
            Text(
              '$label: ${active ? 'ON' : 'OFF'}',
              style: TextStyle(
                color: palette.ink,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _achievementCard(AchievementSpec spec) {
    final unlocked = save.unlockedAchievementIds.contains(spec.id);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: unlocked
            ? palette.surfaceElevated
            : palette.background.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: unlocked
              ? palette.prismGold.withValues(alpha: 0.75)
              : palette.ink.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: unlocked
                  ? palette.prismGold.withValues(alpha: 0.25)
                  : palette.ink.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(spec.iconGlyph, style: const TextStyle(fontSize: 17)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  spec.title.resolve(locale),
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  spec.description.resolve(locale),
                  style: TextStyle(color: palette.mutedInk, fontSize: 11),
                ),
              ],
            ),
          ),
          Icon(
            unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
            size: 18,
            color: unlocked
                ? palette.accent
                : palette.mutedInk.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicyDialog(BuildContext context, bool isTr) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          isTr ? 'Gizlilik ve Reklam Politikası' : 'Privacy & Ads Policy',
          style: TextStyle(
            color: palette.ink,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Text(
          isTr
              ? 'PRISM FORGE zorunlu hesap veya e-posta istemez; oyun ilerlemeniz cihazınızda saklanır ve isterseniz anonim Transfer Kodu ile yedeklenebilir.\n\n'
                    'Ücretsiz oyun deneyimini desteklemek için Google AdMob reklamları (Banner, Geçiş ve isteğe bağlı Ödüllü Video) kullanılır. AB/BK kullanıcıları için Google UMP rıza yönetimi ve iOS için ATT izni desteklenir.\n\n'
                    'Tam Gizlilik Politikası:\nhttps://dagcann34.github.io/prism-forge/privacy.html'
              : 'PRISM FORGE requires no forced login or email; your game progress is stored locally on your device and can be backed up via an anonymous Transfer Code.\n\n'
                    'To keep the game free, Google AdMob ads (Banner, Interstitial, and opt-in Rewarded Videos) are served with Google UMP GDPR consent and iOS ATT support.\n\n'
                    'Full Privacy Policy:\nhttps://dagcann34.github.io/prism-forge/privacy.html',
          style: TextStyle(color: palette.mutedInk, fontSize: 12.5, height: 1.4),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              isTr ? 'Tamam' : 'OK',
              style: TextStyle(
                color: palette.accent,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyLeagueCard(BuildContext context, bool isTr) {
    final tier = WeeklyLeagueCatalog.tierForPoints(save.weeklyLeaguePoints);
    final daysLeft = WeeklyLeagueCatalog.daysUntilReset(DateTime.now());
    final localRow = leagueStandings.firstWhere(
      (e) => e.isLocalPlayer,
      orElse: () => leagueStandings.first,
    );
    final topRows = leagueStandings.take(5).toList();
    final hasLocalInTop = topRows.any((e) => e.isLocalPlayer);
    final displayRows = hasLocalInTop
        ? topRows
        : <LeagueEntry>[...topRows.take(4), localRow];
    final payout = WeeklyLeagueCatalog.rewardForRank(localRow.rank, tier);

    return Container(
      key: const ValueKey<String>('weekly_league_card'),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.prismGold.withValues(alpha: 0.65)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(tier.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      isTr
                          ? 'Haftalık Lig • ${tier.title.tr}'
                          : 'Weekly League • ${tier.title.en}',
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      isTr
                          ? '$leagueWeekKey • #${localRow.rank} Sıra • $daysLeft gün kaldı'
                          : '$leagueWeekKey • Rank #${localRow.rank} • ${daysLeft}d left',
                      style: TextStyle(color: palette.mutedInk, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              if (canClaimWeeklyReward && onClaimWeeklyReward != null)
                ElevatedButton(
                  key: const ValueKey<String>('claim_weekly_reward_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.prismGold,
                    foregroundColor: const Color(0xFF1C0E45),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  onPressed: () {
                    onClaimWeeklyReward!();
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    payout.shortLabel(),
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${save.weeklyLeaguePoints} pts',
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (final entry in displayRows)
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              decoration: BoxDecoration(
                color: entry.isLocalPlayer
                    ? palette.prismGold.withValues(alpha: 0.22)
                    : palette.surface.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: entry.isLocalPlayer
                      ? palette.prismGold
                      : palette.ink.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 24,
                    child: Text(
                      '#${entry.rank}',
                      style: TextStyle(
                        color: entry.rank <= 3
                            ? palette.prismGold
                            : palette.mutedInk,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      entry.isLocalPlayer
                          ? '${entry.name} (${isTr ? 'Sen' : 'You'})'
                          : entry.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 11.5,
                        fontWeight: entry.isLocalPlayer
                            ? FontWeight.w900
                            : FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${entry.points}',
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCloudBackupCard(BuildContext context, bool isTr) {
    return Container(
      key: const ValueKey<String>('cloud_backup_card'),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.accent.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.cloud_sync_rounded, color: palette.accent, size: 19),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  isTr
                      ? 'Bulut Yedek & Transfer Kodu'
                      : 'Cloud Backup & Transfer Code',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                hasRemoteBackend
                    ? (isTr ? 'API Aktif' : 'API Live')
                    : (liveOps.remoteSynced ? 'LiveOps ✓' : 'Offline ✓'),
                style: TextStyle(
                  color: palette.accent,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            isTr
                ? '1.000 bölüm ilerlemeni tek tıkla kopyala veya başka cihaza aktar.'
                : 'Copy your 1,000-stage save code or restore progress on any phone.',
            style: TextStyle(color: palette.mutedInk, fontSize: 10.5),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              if (onCopyTransferCode != null)
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey<String>('copy_transfer_code_button'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.ink,
                      side: BorderSide(
                        color: palette.accent.withValues(alpha: 0.65),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 7,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      onCopyTransferCode!();
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      isTr ? '📋 Kodu Kopyala' : '📋 Copy Code',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              if (onCopyTransferCode != null && onRestoreTransferCode != null)
                const SizedBox(width: 6),
              if (onRestoreTransferCode != null)
                Expanded(
                  child: OutlinedButton(
                    key: const ValueKey<String>('restore_transfer_code_button'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.ink,
                      side: BorderSide(
                        color: palette.ink.withValues(alpha: 0.28),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 7,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => _showRestoreCodeDialog(context, isTr),
                    child: Text(
                      isTr ? '📥 Koddan Yükle' : '📥 Restore',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              if (onSyncCloud != null) ...<Widget>[
                const SizedBox(width: 6),
                ElevatedButton(
                  key: const ValueKey<String>('cloud_sync_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: palette.accentInk,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    onSyncCloud!();
                    Navigator.of(context).pop();
                  },
                  child: const Icon(Icons.sync_rounded, size: 16),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showRestoreCodeDialog(BuildContext context, bool isTr) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: palette.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          isTr ? '📥 Yedek Kodundan Geri Yükle' : '📥 Restore From Transfer Code',
          style: TextStyle(
            color: palette.ink,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: TextField(
          key: const ValueKey<String>('restore_code_field'),
          controller: controller,
          maxLines: 3,
          style: TextStyle(color: palette.ink, fontSize: 12),
          decoration: InputDecoration(
            hintText: 'PF1-...',
            hintStyle: TextStyle(color: palette.mutedInk),
            filled: true,
            fillColor: palette.surfaceElevated,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: palette.accent),
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              isTr ? 'İptal' : 'Cancel',
              style: TextStyle(color: palette.mutedInk),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: palette.accentInk,
            ),
            onPressed: () {
              final code = controller.text.trim();
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pop();
              if (code.isNotEmpty) {
                onRestoreTransferCode?.call(code);
              }
            },
            child: Text(
              isTr ? 'Geri Yükle' : 'Restore',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        decoration: BoxDecoration(
          color: palette.surfaceElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: palette.ink.withValues(alpha: 0.1)),
        ),
        child: Column(
          children: <Widget>[
            Text(
              value,
              style: TextStyle(
                color: palette.ink,
                fontSize: 13.5,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: palette.mutedInk, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
