/// Pure-Dart real-time RGB optical laser ray-tracing engine for PRISM FORGE 2.1.
///
/// Supports:
/// - True additive RGB light color mixing (Red, Green, Blue, Yellow, Magenta, Cyan, White)
/// - Mirrors ('/' and '\'), Half-Silvered Beam Splitters, Chromatic Filters (R/G/B)
/// - Quantum Portals (paired wormholes: entering Portal A exits Portal B in same direction)
/// - Overload / Hazard Dark Crystals (short-circuit if hit by ANY beam!)
/// - Inventory / Toolbelt Placement (place & pick up limited mirrors/splitters/filters on empty cells)
/// - Move-Limited Boss Cathedrals (maxMoves budget + failure state)
/// - Unlimited Undo, 1-3 Star Par Scoring, and Canonical Hint Engine (rotate OR place)
library;

import 'dart:collection';

/// Cardinal light propagation direction.
enum LightDir {
  north(0, -1),
  east(1, 0),
  south(0, 1),
  west(-1, 0);

  const LightDir(this.dx, this.dy);
  final int dx;
  final int dy;

  LightDir get opposite {
    switch (this) {
      case LightDir.north:
        return LightDir.south;
      case LightDir.east:
        return LightDir.west;
      case LightDir.south:
        return LightDir.north;
      case LightDir.west:
        return LightDir.east;
    }
  }

  LightDir get rotateCW {
    switch (this) {
      case LightDir.north:
        return LightDir.east;
      case LightDir.east:
        return LightDir.south;
      case LightDir.south:
        return LightDir.west;
      case LightDir.west:
        return LightDir.north;
    }
  }
}

/// Bitmask RGB optical wavelength supporting true additive color mixing.
/// R = 1, G = 2, B = 4.
class LightColor {
  const LightColor._(this.mask);

  static const LightColor none = LightColor._(0);
  static const LightColor red = LightColor._(1);
  static const LightColor green = LightColor._(2);
  static const LightColor yellow = LightColor._(3); // R + G
  static const LightColor blue = LightColor._(4);
  static const LightColor magenta = LightColor._(5); // R + B
  static const LightColor cyan = LightColor._(6); // G + B
  static const LightColor white = LightColor._(7); // R + G + B

  final int mask;

  bool get isNone => mask == 0;
  bool get hasRed => (mask & 1) != 0;
  bool get hasGreen => (mask & 2) != 0;
  bool get hasBlue => (mask & 4) != 0;

  LightColor mix(LightColor other) => LightColor._(mask | other.mask);

  static LightColor fromMask(int m) => LightColor._(m & 7);

  String labelTr() {
    switch (mask) {
      case 1:
        return 'Kırmızı';
      case 2:
        return 'Yeşil';
      case 3:
        return 'Sarı (K+Y)';
      case 4:
        return 'Mavi';
      case 5:
        return 'Eflatun (K+M)';
      case 6:
        return 'Camgöbeği (Y+M)';
      case 7:
        return 'Beyaz (K+Y+M)';
      default:
        return 'Yok';
    }
  }

  String labelEn() {
    switch (mask) {
      case 1:
        return 'Red';
      case 2:
        return 'Green';
      case 3:
        return 'Yellow (R+G)';
      case 4:
        return 'Blue';
      case 5:
        return 'Magenta (R+B)';
      case 6:
        return 'Cyan (G+B)';
      case 7:
        return 'White (R+G+B)';
      default:
        return 'None';
    }
  }

  @override
  bool operator ==(Object other) => other is LightColor && other.mask == mask;

  @override
  int get hashCode => mask.hashCode;
}

/// Optical tile types on the precision workbench.
enum OpticalTileKind {
  empty,
  wall,
  emitter,
  receiver,
  mirror, // orientation 0 = '/', 1 = '\'
  splitter, // orientation 0 = '/' half-mirror (straight + 90°), 1 = '\'
  filter, // shifts passing beam wavelength to `color`
  portal, // paired wormhole by `portalGroup` (0 = Cyan/Orange, 1 = Magenta/Gold)
  hazard, // dark overload crystal: if hit by ANY beam, chamber short-circuits!
}

/// Placeable optical tool types in the player's inventory toolbelt.
enum OpticalToolKind { mirror, splitter }

class OpticalTile {
  const OpticalTile({
    required this.kind,
    this.orientation = 0,
    this.color = LightColor.none,
    this.direction = LightDir.east,
    this.locked = false,
    this.portalGroup = 0,
    this.playerPlaced = false,
  });

  final OpticalTileKind kind;

  /// For mirror/splitter: 0 = '/' diagonal, 1 = '\' diagonal.
  final int orientation;

  /// Emitter beam color, Receiver required color, or Filter output color.
  final LightColor color;

  /// Emitter firing direction.
  final LightDir direction;

  /// If true, the player cannot rotate or remove this tile.
  final bool locked;

  /// Portal pair index (0 or 1).
  final int portalGroup;

  /// True when placed by the player from the inventory toolbelt (can be picked back up).
  final bool playerPlaced;

  bool get isRotatable =>
      !locked &&
      (kind == OpticalTileKind.mirror || kind == OpticalTileKind.splitter);

  OpticalTile rotated() {
    if (!isRotatable) return this;
    return OpticalTile(
      kind: kind,
      orientation: (orientation + 1) % 2,
      color: color,
      direction: direction,
      locked: locked,
      portalGroup: portalGroup,
      playerPlaced: playerPlaced,
    );
  }
}

/// A single traced laser beam segment from one cell center (or edge) to another.
class BeamSegment {
  const BeamSegment({
    required this.fromX,
    required this.fromY,
    required this.toX,
    required this.toY,
    required this.color,
    required this.direction,
  });

  final int fromX;
  final int fromY;
  final int toX;
  final int toY;
  final LightColor color;
  final LightDir direction;
}

/// Complete real-time optical trace snapshot for rendering & win/hazard detection.
class OpticalTraceResult {
  const OpticalTraceResult({
    required this.segments,
    required this.receiverPower,
    required this.triggeredHazards,
    required this.allReceiversSolved,
    required this.litReceiverCount,
    required this.totalReceiverCount,
  });

  final List<BeamSegment> segments;

  /// Key = y * 100 + x -> mixed incoming LightColor hitting that receiver.
  final Map<int, LightColor> receiverPower;

  /// Set of `y * 100 + x` hazard cells currently overloaded by a beam.
  final Set<int> triggeredHazards;

  final bool allReceiversSolved;
  final int litReceiverCount;
  final int totalReceiverCount;

  bool get hasHazardShortCircuit => triggeredHazards.isNotEmpty;
}

/// Canonical solution entry for a rotatable or placeable tile.
class SolutionPlacement {
  const SolutionPlacement({
    required this.kind,
    required this.orientation,
    this.requiresPlacement = false,
  });

  final OpticalTileKind kind;
  final int orientation;
  final bool requiresPlacement;
}

/// A single optical puzzle chamber specification.
class OpticalChamberSpec {
  const OpticalChamberSpec({
    required this.id,
    required this.realmIndex,
    required this.titleTr,
    required this.titleEn,
    required this.subtitleTr,
    required this.subtitleEn,
    required this.width,
    required this.height,
    required this.parMoves,
    required this.tiles,
    required this.solutionOrientations,
    this.solutionPlacements = const <int, SolutionPlacement>{},
    this.inventory = const <OpticalToolKind, int>{},
    this.maxMoves,
    this.isBoss = false,
    this.themeIndex = 0,
  });

  final int id;
  final int realmIndex; // 0..5
  final String titleTr;
  final String titleEn;
  final String subtitleTr;
  final String subtitleEn;
  final int width;
  final int height;
  final int parMoves;

  /// Initial tile map: key = y * 100 + x.
  final Map<int, OpticalTile> tiles;

  /// Canonical target orientation (0 or 1) for every rotatable tile already on board.
  final Map<int, int> solutionOrientations;

  /// Canonical placements for inventory-based chambers (key = y * 100 + x).
  final Map<int, SolutionPlacement> solutionPlacements;

  /// Initial inventory counts for placeable optical tools.
  final Map<OpticalToolKind, int> inventory;

  /// Optional move limit (Boss Cathedrals). Null means unlimited moves.
  final int? maxMoves;

  /// Whether this chamber is a Realm Finale Boss Cathedral.
  final bool isBoss;

  /// Distinct visual theme index (0..11) for this chamber.
  final int themeIndex;

  bool get hasInventory =>
      inventory.values.any((count) => count > 0) ||
      solutionPlacements.isNotEmpty;
}

/// Hint suggestion pointing to the next cell to tap or place a tool on.
class OpticalHint {
  const OpticalHint({
    required this.x,
    required this.y,
    required this.targetOrientation,
    this.toolToPlace,
  });

  final int x;
  final int y;
  final int targetOrientation;
  final OpticalToolKind? toolToPlace;
}

class _OpticsSnapshot {
  const _OpticsSnapshot({
    required this.grid,
    required this.inventory,
  });

  final List<List<OpticalTile>> grid;
  final Map<OpticalToolKind, int> inventory;
}

/// Live mutable session for a single Optical Chamber with unlimited Undo & Inventory.
class OpticsEngine {
  OpticsEngine({required OpticalChamberSpec chamber}) : _chamber = chamber {
    reset();
  }

  OpticalChamberSpec _chamber;
  late List<List<OpticalTile>> _grid;
  late Map<OpticalToolKind, int> _inventory;
  final List<_OpticsSnapshot> _history = <_OpticsSnapshot>[];
  int _moves = 0;
  late OpticalTraceResult _trace;

  OpticalChamberSpec get chamber => _chamber;
  int get width => _chamber.width;
  int get height => _chamber.height;
  int get moves => _moves;
  int? get maxMoves => _chamber.maxMoves;
  int? get movesRemaining =>
      _chamber.maxMoves == null ? null : (_chamber.maxMoves! - _moves);
  bool get canUndo => _history.isNotEmpty;
  OpticalTraceResult get trace => _trace;
  bool get isSolved => _trace.allReceiversSolved;
  bool get isOutOfMoves =>
      !isSolved && _chamber.maxMoves != null && _moves >= _chamber.maxMoves!;
  Map<OpticalToolKind, int> get inventory =>
      Map<OpticalToolKind, int>.unmodifiable(_inventory);

  int remainingToolCount(OpticalToolKind tool) => _inventory[tool] ?? 0;

  OpticalTile tileAt(int x, int y) => _grid[y][x];

  void loadChamber(OpticalChamberSpec chamber) {
    _chamber = chamber;
    reset();
  }

  void reset() {
    _grid = List<List<OpticalTile>>.generate(
      _chamber.height,
      (y) => List<OpticalTile>.generate(
        _chamber.width,
        (x) =>
            _chamber.tiles[y * 100 + x] ??
            const OpticalTile(kind: OpticalTileKind.empty),
      ),
    );
    _inventory = Map<OpticalToolKind, int>.from(_chamber.inventory);
    _history.clear();
    _moves = 0;
    _trace = traceGrid(_grid);
  }

  void _pushHistory() {
    _history.add(
      _OpticsSnapshot(
        grid: <List<OpticalTile>>[
          for (final row in _grid) List<OpticalTile>.from(row),
        ],
        inventory: Map<OpticalToolKind, int>.from(_inventory),
      ),
    );
  }

  /// Taps a cell on the optical bench:
  /// - If `selectedTool` is non-null and cell is empty (and inventory has stock), places it!
  /// - Otherwise if cell is rotatable, rotates it 90°!
  /// Returns true if the board changed.
  bool tapTile(int x, int y, {OpticalToolKind? selectedTool}) {
    if (isSolved || isOutOfMoves) return false;
    if (x < 0 || x >= width || y < 0 || y >= height) return false;
    final tile = _grid[y][x];

    if (tile.kind == OpticalTileKind.empty && selectedTool != null) {
      final stock = _inventory[selectedTool] ?? 0;
      if (stock <= 0) return false;
      _pushHistory();
      _inventory[selectedTool] = stock - 1;
      _grid[y][x] = OpticalTile(
        kind: selectedTool == OpticalToolKind.mirror
            ? OpticalTileKind.mirror
            : OpticalTileKind.splitter,
        orientation: 0,
        playerPlaced: true,
      );
      _moves++;
      _trace = traceGrid(_grid);
      return true;
    }

    if (!tile.isRotatable) return false;
    _pushHistory();
    _grid[y][x] = tile.rotated();
    _moves++;
    _trace = traceGrid(_grid);
    return true;
  }

  /// Picks up a player-placed optical piece and returns it to the toolbelt inventory.
  bool removePlacedTile(int x, int y) {
    if (isSolved) return false;
    if (x < 0 || x >= width || y < 0 || y >= height) return false;
    final tile = _grid[y][x];
    if (!tile.playerPlaced) return false;
    final tool = tile.kind == OpticalTileKind.splitter
        ? OpticalToolKind.splitter
        : OpticalToolKind.mirror;
    _pushHistory();
    _grid[y][x] = const OpticalTile(kind: OpticalTileKind.empty);
    _inventory[tool] = (_inventory[tool] ?? 0) + 1;
    _trace = traceGrid(_grid);
    return true;
  }

  bool undo() {
    if (_history.isEmpty) return false;
    final prev = _history.removeLast();
    _grid = prev.grid;
    _inventory = prev.inventory;
    if (_moves > 0) _moves--;
    _trace = traceGrid(_grid);
    return true;
  }

  int computeStars() {
    if (!isSolved) return 0;
    if (_moves <= _chamber.parMoves) return 3;
    if (_moves <= _chamber.parMoves + 3) return 2;
    return 1;
  }

  /// Returns the next cell to place or rotate to match the canonical solution.
  OpticalHint? nextHint() {
    // 1. Check inventory placements first
    for (final entry in _chamber.solutionPlacements.entries) {
      final y = entry.key ~/ 100;
      final x = entry.key % 100;
      if (y < 0 || y >= height || x < 0 || x >= width) continue;
      final current = _grid[y][x];
      final target = entry.value;
      if (current.kind != target.kind) {
        final tool = target.kind == OpticalTileKind.splitter
            ? OpticalToolKind.splitter
            : OpticalToolKind.mirror;
        return OpticalHint(
          x: x,
          y: y,
          targetOrientation: target.orientation,
          toolToPlace: tool,
        );
      }
      if (current.orientation != target.orientation) {
        return OpticalHint(
          x: x,
          y: y,
          targetOrientation: target.orientation,
        );
      }
    }

    // 2. Check board rotatable orientations
    for (final entry in _chamber.solutionOrientations.entries) {
      final y = entry.key ~/ 100;
      final x = entry.key % 100;
      if (y >= 0 && y < height && x >= 0 && x < width) {
        final current = _grid[y][x];
        if (current.isRotatable && current.orientation != entry.value) {
          return OpticalHint(x: x, y: y, targetOrientation: entry.value);
        }
      }
    }
    return null;
  }

  /// Applies the canonical solution directly (used for engine verification tests).
  void applyCanonicalSolution() {
    // Remove any misplaced player tiles first
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        if (_grid[y][x].playerPlaced) {
          final t = _grid[y][x];
          final tool = t.kind == OpticalTileKind.splitter
              ? OpticalToolKind.splitter
              : OpticalToolKind.mirror;
          _inventory[tool] = (_inventory[tool] ?? 0) + 1;
          _grid[y][x] = const OpticalTile(kind: OpticalTileKind.empty);
        }
      }
    }

    for (final entry in _chamber.solutionPlacements.entries) {
      final y = entry.key ~/ 100;
      final x = entry.key % 100;
      final p = entry.value;
      final tool = p.kind == OpticalTileKind.splitter
          ? OpticalToolKind.splitter
          : OpticalToolKind.mirror;
      if ((_inventory[tool] ?? 0) > 0) {
        _inventory[tool] = _inventory[tool]! - 1;
      }
      _grid[y][x] = OpticalTile(
        kind: p.kind,
        orientation: p.orientation,
        playerPlaced: true,
      );
    }

    for (final entry in _chamber.solutionOrientations.entries) {
      final y = entry.key ~/ 100;
      final x = entry.key % 100;
      final tile = _grid[y][x];
      if (tile.isRotatable) {
        _grid[y][x] = OpticalTile(
          kind: tile.kind,
          orientation: entry.value,
          color: tile.color,
          direction: tile.direction,
          locked: tile.locked,
          portalGroup: tile.portalGroup,
          playerPlaced: tile.playerPlaced,
        );
      }
    }
    _trace = traceGrid(_grid);
  }

  /// Pure deterministic real-time ray tracer with cycle protection, RGB mixing,
  /// Quantum Portals, and Overload Hazard detection.
  static OpticalTraceResult traceGrid(List<List<OpticalTile>> grid) {
    final h = grid.length;
    final w = h == 0 ? 0 : grid[0].length;
    final segments = <BeamSegment>[];
    final receiverPower = <int, LightColor>{};
    final triggeredHazards = <int>{};
    final portalsByGroup = <int, List<(int, int)>>{};
    var totalReceivers = 0;

    final queue = Queue<(int, int, LightDir, int)>();
    final visited = <int>{};

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final t = grid[y][x];
        if (t.kind == OpticalTileKind.receiver) {
          totalReceivers++;
          receiverPower[y * 100 + x] = LightColor.none;
        } else if (t.kind == OpticalTileKind.emitter && !t.color.isNone) {
          queue.add((x, y, t.direction, t.color.mask));
        } else if (t.kind == OpticalTileKind.portal) {
          portalsByGroup
              .putIfAbsent(t.portalGroup, () => <(int, int)>[])
              .add((x, y));
        }
      }
    }

    void enqueue(int x, int y, LightDir dir, int colorMask) {
      final stateKey = (((y * 32 + x) * 4 + dir.index) * 8) + colorMask;
      if (visited.add(stateKey)) {
        queue.add((x, y, dir, colorMask));
      }
    }

    while (queue.isNotEmpty) {
      final (sx, sy, dir, mask) = queue.removeFirst();
      final beamColor = LightColor.fromMask(mask);
      var cx = sx + dir.dx;
      var cy = sy + dir.dy;

      while (cx >= 0 && cx < w && cy >= 0 && cy < h) {
        final tile = grid[cy][cx];
        if (tile.kind == OpticalTileKind.empty) {
          cx += dir.dx;
          cy += dir.dy;
          continue;
        }

        segments.add(
          BeamSegment(
            fromX: sx,
            fromY: sy,
            toX: cx,
            toY: cy,
            color: beamColor,
            direction: dir,
          ),
        );

        switch (tile.kind) {
          case OpticalTileKind.wall:
          case OpticalTileKind.emitter:
            break;

          case OpticalTileKind.hazard:
            triggeredHazards.add(cy * 100 + cx);

          case OpticalTileKind.receiver:
            final key = cy * 100 + cx;
            receiverPower[key] = (receiverPower[key] ?? LightColor.none).mix(
              beamColor,
            );
            enqueue(cx, cy, dir, mask);

          case OpticalTileKind.mirror:
            final reflected = _reflect(dir, tile.orientation);
            enqueue(cx, cy, reflected, mask);

          case OpticalTileKind.splitter:
            enqueue(cx, cy, dir, mask);
            final reflected = _reflect(dir, tile.orientation);
            enqueue(cx, cy, reflected, mask);

          case OpticalTileKind.filter:
            if (!tile.color.isNone) {
              enqueue(cx, cy, dir, tile.color.mask);
            }

          case OpticalTileKind.portal:
            final pair = portalsByGroup[tile.portalGroup];
            if (pair != null && pair.length >= 2) {
              for (final (px, py) in pair) {
                if (px != cx || py != cy) {
                  enqueue(px, py, dir, mask);
                }
              }
            }

          case OpticalTileKind.empty:
            break;
        }
        break;
      }

      if (cx < 0 || cx >= w || cy < 0 || cy >= h) {
        segments.add(
          BeamSegment(
            fromX: sx,
            fromY: sy,
            toX: cx,
            toY: cy,
            color: beamColor,
            direction: dir,
          ),
        );
      }
    }

    var litCount = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final t = grid[y][x];
        if (t.kind == OpticalTileKind.receiver) {
          final incoming = receiverPower[y * 100 + x] ?? LightColor.none;
          if (incoming == t.color) {
            litCount++;
          }
        }
      }
    }

    return OpticalTraceResult(
      segments: segments,
      receiverPower: receiverPower,
      triggeredHazards: triggeredHazards,
      allReceiversSolved:
          totalReceivers > 0 &&
          litCount == totalReceivers &&
          triggeredHazards.isEmpty,
      litReceiverCount: litCount,
      totalReceiverCount: totalReceivers,
    );
  }

  static LightDir _reflect(LightDir incoming, int orientation) {
    if (orientation == 0) {
      switch (incoming) {
        case LightDir.east:
          return LightDir.north;
        case LightDir.north:
          return LightDir.east;
        case LightDir.west:
          return LightDir.south;
        case LightDir.south:
          return LightDir.west;
      }
    } else {
      switch (incoming) {
        case LightDir.east:
          return LightDir.south;
        case LightDir.south:
          return LightDir.east;
        case LightDir.west:
          return LightDir.north;
        case LightDir.north:
          return LightDir.west;
      }
    }
  }
}
