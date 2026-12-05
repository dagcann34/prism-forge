/// Pure-Dart Block Skin / Gem Craft Studio catalog for PRISM FORGE.
///
/// Players spend earned 💎 Prism Shards from stages, Daily Chests, and Daily
/// Missions to unlock & equip 6 distinct visual block craft styles.
library;

import 'models.dart';

/// Visual craft style applied to every crystal block on the board, tray & Anvil.
enum BlockSkinId {
  /// Default glossy beveled crystal gem.
  crystal,

  /// High-contrast glowing electric neon circuit frame.
  neonCyber,

  /// Glossy extra-rounded candy jelly bubble with twin pearls.
  candyPop,

  /// Luxury gilded gold double frame with regal diagonal sheen.
  royalGold,

  /// Cathedral stained-glass diamond lead-lines & prism refraction.
  stainedGlass,

  /// Deep starfield cosmic diamond with twinkling constellation core.
  cosmicPrism,
}

/// Metadata & Shard price for a single unlockable block skin.
class BlockSkinSpec {
  const BlockSkinSpec({
    required this.id,
    required this.emoji,
    required this.priceShards,
    required this.name,
    required this.description,
  });

  final BlockSkinId id;
  final String emoji;
  final int priceShards;
  final LocalizedText name;
  final LocalizedText description;
}

class BlockSkinCatalog {
  const BlockSkinCatalog._();

  static const List<BlockSkinSpec> all = <BlockSkinSpec>[
    BlockSkinSpec(
      id: BlockSkinId.crystal,
      emoji: '💎',
      priceShards: 0,
      name: LocalizedText(tr: 'Kristal Cam', en: 'Faceted Crystal'),
      description: LocalizedText(
        tr: 'Klasik parlak prizma kesimi',
        en: 'Classic glossy prism bevel',
      ),
    ),
    BlockSkinSpec(
      id: BlockSkinId.neonCyber,
      emoji: '⚡',
      priceShards: 120,
      name: LocalizedText(tr: 'Siber Neon', en: 'Cyber Neon'),
      description: LocalizedText(
        tr: 'Karanlık çekirdek & parlayan lazer kenar',
        en: 'Dark core with glowing neon rim',
      ),
    ),
    BlockSkinSpec(
      id: BlockSkinId.candyPop,
      emoji: '🍬',
      priceShards: 160,
      name: LocalizedText(tr: 'Şeker Jöle', en: 'Candy Jelly'),
      description: LocalizedText(
        tr: 'Yumuşak yuvarlak jöle & çift inci parlama',
        en: 'Plump rounded jelly with twin pearls',
      ),
    ),
    BlockSkinSpec(
      id: BlockSkinId.royalGold,
      emoji: '👑',
      priceShards: 200,
      name: LocalizedText(tr: 'Altın Mermer', en: 'Royal Gold'),
      description: LocalizedText(
        tr: 'Altın varak çerçeve & kraliyet ışıltısı',
        en: 'Gilded gold trim & luxury sheen',
      ),
    ),
    BlockSkinSpec(
      id: BlockSkinId.stainedGlass,
      emoji: '🏛️',
      priceShards: 260,
      name: LocalizedText(tr: 'Vitray Katedral', en: 'Cathedral Glass'),
      description: LocalizedText(
        tr: 'Elmas vitray bölmeleri & ışık kırılımı',
        en: 'Diamond stained-glass facets',
      ),
    ),
    BlockSkinSpec(
      id: BlockSkinId.cosmicPrism,
      emoji: '🌌',
      priceShards: 400,
      name: LocalizedText(tr: 'Kozmik Elmas', en: 'Cosmic Diamond'),
      description: LocalizedText(
        tr: 'Yıldız tozu çekirdeği & göksel hale',
        en: 'Starlight core & celestial aura',
      ),
    ),
  ];

  static BlockSkinSpec byId(BlockSkinId id) =>
      all.firstWhere((s) => s.id == id, orElse: () => all.first);

  static BlockSkinId fromName(String? name) => BlockSkinId.values.firstWhere(
    (s) => s.name == name,
    orElse: () => BlockSkinId.crystal,
  );
}
