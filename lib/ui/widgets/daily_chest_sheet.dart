/// 7-Day Crystal Login Streak Chest & Shard Workshop bottom sheet for PRISM FORGE.
///
/// Features:
/// - 7-day escalating streak calendar (Shards 💎, Hints 💡, Nova Chargers ⚡)
/// - Free 1× Claim + high-value opt-in Rewarded Ad 2× Double Claim
/// - Shard Workshop letting players spend earned 💎 Shards on Hints or Novas
library;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../engine/block_skins.dart';
import '../../engine/daily_rewards.dart';
import '../../engine/models.dart';
import '../../storage/prism_storage.dart';
import '../../theme/prism_themes.dart';
import '../board/prism_board_painter.dart';

class DailyChestSheet extends StatelessWidget {
  const DailyChestSheet({
    super.key,
    required this.palette,
    required this.locale,
    required this.save,
    required this.claimableDay,
    required this.onClaimStandard,
    required this.onClaimDoubled,
    required this.onBuyHint,
    required this.onBuyNova,
    required this.onBuyUndo,
    required this.onBuyShuffle,
    required this.onSelectOrUnlockSkin,
  });

  final PrismPalette palette;
  final AppLocale locale;
  final PrismSaveData save;

  /// `1..7` if today's chest can still be claimed, or `null` if already claimed today.
  final int? claimableDay;
  final VoidCallback onClaimStandard;
  final VoidCallback onClaimDoubled;
  final VoidCallback onBuyHint;
  final VoidCallback onBuyNova;
  final VoidCallback onBuyUndo;
  final VoidCallback onBuyShuffle;
  final ValueChanged<BlockSkinSpec> onSelectOrUnlockSkin;

  static const int hintShardCost = 40;
  static const int novaShardCost = 80;
  static const int undoShardCost = 35;
  static const int shuffleShardCost = 35;

  @override
  Widget build(BuildContext context) {
    final isTr = locale == AppLocale.tr;
    final activeDay = claimableDay ?? (save.loginStreak == 0 ? 1 : save.loginStreak);
    final todaySpec = DailyRewardCatalog.forDay(activeDay);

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
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          isTr
                              ? '🎁 Sandık, Atölye & Kostüm Mağazası'
                              : '🎁 Chest, Workshop & Skin Shop',
                          style: TextStyle(
                            color: palette.ink,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          isTr
                              ? 'Seri: ${save.loginStreak}g • 💎 ${save.prismShards} • 💡 ${save.bonusHints} • ↩ ${save.bonusUndos} • 🔀 ${save.bonusShuffles}'
                              : 'Streak: ${save.loginStreak}d • 💎 ${save.prismShards} • 💡 ${save.bonusHints} • ↩ ${save.bonusUndos} • 🔀 ${save.bonusShuffles}',
                          style: TextStyle(
                            color: palette.mutedInk,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: palette.mutedInk),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // 7-day calendar grid (days 1..6 in 3x2 + day 7 grand crown banner)
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.25,
                children: <Widget>[
                  for (var i = 0; i < 6; i++)
                    _dayCard(DailyRewardCatalog.days[i], activeDay, isTr),
                ],
              ),
              const SizedBox(height: 8),
              _day7Banner(DailyRewardCatalog.days[6], activeDay, isTr),
              const SizedBox(height: 12),

              if (claimableDay != null) ...<Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey<String>('claim_daily_1x_button'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: palette.ink,
                          side: BorderSide(
                            color: palette.ink.withValues(alpha: 0.25),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          onClaimStandard();
                        },
                        child: Text(
                          isTr ? '1× Ödülü Al' : 'Claim 1×',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        key: const ValueKey<String>('claim_daily_2x_button'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.prismGold,
                          foregroundColor: const Color(0xFF1C0E45),
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          onClaimDoubled();
                        },
                        icon: const Icon(
                          Icons.play_circle_filled_rounded,
                          size: 18,
                        ),
                        label: Text(
                          isTr
                              ? '2× Al (+${todaySpec.reward.shards * 2}💎)'
                              : 'Claim 2× (+${todaySpec.reward.shards * 2}💎)',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: palette.accent.withValues(alpha: 0.4),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    isTr
                        ? '✓ Bugünün sandığını aldın! Yarın serini büyütmek için dön.'
                        : '✓ Today’s chest claimed! Come back tomorrow to grow your streak.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),

              const SizedBox(height: 14),
              Text(
                isTr
                    ? '💎 Kristal Atölyesi (Güçlendiriciler)'
                    : '💎 Shard Workshop (Power-Ups)',
                style: TextStyle(
                  color: palette.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _shopTile(
                      key: const ValueKey<String>('shop_buy_undo_button'),
                      emoji: '↩',
                      title: isTr ? '+1 Geri Al' : '+1 Undo',
                      cost: undoShardCost,
                      canAfford: save.prismShards >= undoShardCost,
                      onTap: () {
                        onBuyUndo();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _shopTile(
                      key: const ValueKey<String>('shop_buy_shuffle_button'),
                      emoji: '🔀',
                      title: isTr ? '+1 Karıştır' : '+1 Shuffle',
                      cost: shuffleShardCost,
                      canAfford: save.prismShards >= shuffleShardCost,
                      onTap: () {
                        onBuyShuffle();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _shopTile(
                      key: const ValueKey<String>('shop_buy_hint_button'),
                      emoji: '💡',
                      title: isTr ? '+1 Taktik İpucu' : '+1 Tactical Hint',
                      cost: hintShardCost,
                      canAfford: save.prismShards >= hintShardCost,
                      onTap: () {
                        onBuyHint();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _shopTile(
                      key: const ValueKey<String>('shop_buy_nova_button'),
                      emoji: '⚡',
                      title: isTr ? '+1 Nova Şarjı' : '+1 Nova Charge',
                      cost: novaShardCost,
                      canAfford: save.prismShards >= novaShardCost,
                      onTap: () {
                        onBuyNova();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              Text(
                isTr
                    ? '🎨 Blok Kostüm Mağazası (6 Özel Kesim)'
                    : '🎨 Block Costume Boutique (6 Craft Styles)',
                style: TextStyle(
                  color: palette.accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.85,
                children: <Widget>[
                  for (var i = 0; i < BlockSkinCatalog.all.length; i++)
                    _skinCard(context, BlockSkinCatalog.all[i], i, isTr),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _skinCard(
    BuildContext context,
    BlockSkinSpec spec,
    int colorIndex,
    bool isTr,
  ) {
    final unlocked = save.unlockedSkinIds.contains(spec.id);
    final equipped = save.selectedSkinId == spec.id;
    final canAfford = save.prismShards >= spec.priceShards;
    final actionable = unlocked || canAfford;

    return InkWell(
      key: ValueKey<String>('skin_card_${spec.id.name}'),
      borderRadius: BorderRadius.circular(13),
      onTap: actionable
          ? () {
              onSelectOrUnlockSkin(spec);
              Navigator.of(context).pop();
            }
          : null,
      child: Opacity(
        opacity: actionable ? 1.0 : 0.48,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
          decoration: BoxDecoration(
            color: equipped
                ? palette.prismGold.withValues(alpha: 0.22)
                : palette.surfaceElevated,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: equipped
                  ? palette.prismGold
                  : unlocked
                  ? palette.accent.withValues(alpha: 0.55)
                  : palette.ink.withValues(alpha: 0.14),
              width: equipped ? 2.0 : 1.1,
            ),
          ),
          child: Row(
            children: <Widget>[
              SizedBox(
                width: 34,
                height: 34,
                child: CustomPaint(
                  painter: SingleGemPreviewPainter(
                    palette: palette,
                    skinId: spec.id,
                    colorIndex: colorIndex % 6,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      spec.name.resolve(locale),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      equipped
                          ? (isTr ? '✓ Aktif' : '✓ Equipped')
                          : unlocked
                          ? (isTr ? 'Kullan' : 'Equip')
                          : '💎 ${spec.priceShards}',
                      style: TextStyle(
                        color: equipped ? palette.accent : palette.mutedInk,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dayCard(DailyRewardDay day, int activeDay, bool isTr) {
    final claimed =
        claimableDay == null
            ? day.dayIndex <= activeDay
            : day.dayIndex < activeDay;
    final isToday = claimableDay == day.dayIndex;
    final desc = _rewardText(day.reward);

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isToday
            ? palette.prismGold.withValues(alpha: 0.24)
            : palette.surfaceElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isToday
              ? palette.prismGold
              : claimed
              ? palette.accent.withValues(alpha: 0.6)
              : palette.ink.withValues(alpha: 0.14),
          width: isToday ? 2.0 : 1.0,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            claimed ? '✓ ${day.title.resolve(locale)}' : day.title.resolve(locale),
            style: TextStyle(
              color: claimed ? palette.accent : palette.mutedInk,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(day.emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 2),
          Text(
            desc,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: palette.ink,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _day7Banner(DailyRewardDay day, int activeDay, bool isTr) {
    final isToday = claimableDay == 7;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            palette.prismGold.withValues(alpha: isToday ? 0.36 : 0.18),
            palette.accent.withValues(alpha: 0.16),
          ],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: palette.prismGold,
          width: isToday ? 2.0 : 1.2,
        ),
      ),
      child: Row(
        children: <Widget>[
          const Text('👑', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isTr
                      ? '7. Gün Büyük Hazine Sandığı'
                      : 'Day 7 Grand Crystal Jackpot',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  _rewardText(day.reward),
                  style: TextStyle(
                    color: palette.mutedInk,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _shopTile({
    required Key key,
    required String emoji,
    required String title,
    required int cost,
    required bool canAfford,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      borderRadius: BorderRadius.circular(12),
      onTap: canAfford ? onTap : null,
      child: Opacity(
        opacity: canAfford ? 1.0 : 0.45,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: palette.surfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: canAfford
                  ? palette.accent.withValues(alpha: 0.65)
                  : palette.ink.withValues(alpha: 0.14),
            ),
          ),
          child: Column(
            children: <Widget>[
              Text('$emoji $title',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                  )),
              const SizedBox(height: 3),
              Text(
                '💎 $cost',
                style: TextStyle(
                  color: palette.accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _rewardText(RewardBundle r) {
    final parts = <String>[];
    if (r.shards > 0) parts.add('+${r.shards}💎');
    if (r.hints > 0) parts.add('+${r.hints}💡');
    if (r.novas > 0) parts.add('+${r.novas}⚡');
    return parts.join(' ');
  }
}
