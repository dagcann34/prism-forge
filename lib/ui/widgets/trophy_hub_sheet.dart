/// Modal bottom sheet displaying PRISM FORGE's 3 Rotating Daily Missions,
/// 12 unlockable Achievements, lifetime stats, accessibility toggles
/// (Haptics & Reduced Motion), optional Game Center / Google Play Games sync,
/// Google UMP Ad Privacy button, and Privacy Policy disclosure.
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../engine/daily_rewards.dart';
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
              ? 'PRISM FORGE (Prizma Döküm) zorunlu hesap veya e-posta istemez; oyun ilerlemeniz cihazınızda saklanır.\n\n'
                    'Ücretsiz oyun deneyimini desteklemek için Google AdMob reklamları (Banner, Geçiş ve isteğe bağlı Ödüllü Video) kullanılır. AB/BK kullanıcıları için Google UMP rıza yönetimi ve iOS için ATT izni desteklenir.\n\n'
                    'Tam Gizlilik Politikası:\nhttps://dagcann34.github.io/prism-forge/privacy.html'
              : 'PRISM FORGE requires no forced login or email; your game progress is stored locally on your device.\n\n'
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
