/// Pure-Dart real-time RGB optical laser ray-tracing engine for PRISM FORGE 3.0.
///
/// Features:
/// - True additive RGB light color mixing (Red, Green, Blue, Yellow, Magenta, Cyan, White)
/// - Mirrors ('/' and '\'), 4-Way Corner Prisms (4 orientations: 0..3!),
///   Half-Silvered Beam Splitters, Chromatic Filters (R/G/B)
/// - Quantum Portals (paired wormholes) & Overload Dark Hazard Crystals
/// - EXPLOSIVE SHATTER MECHANICS (v3.0):
///   - `iceBlock`: Frosted crystal ice that melts & shatters when struck by a laser,
///     opening brand-new corridors for multi-stage sequential puzzles!
///   - `bombCrystal`: Volatile Prism Nova core that detonates a 3x3 shockwave when
///     hit by a laser, shattering all surrounding iceBlocks & chaining other bombs!
/// - Inventory / Toolbelt Placement + Move-Limited Boss Cathedrals + Master Difficulty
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
  mirror, // 2 orientations: 0 = '/', 1 = '\'
  splitter, // 2 orientations: 0 = '/', 1 = '\' (straight + 90°)
  filter, // shifts passing beam wavelength to `color`
  portal, // paired wormhole by `portalGroup`
  hazard, // dark overload crystal: short-circuits if hit by ANY beam
  iceBlock, // v3.0: melts & shatters when struck by a laser, opening a new corridor!
  bombCrystal, // v3.0: detonates a 3x3 blast shattering adjacent iceBlocks & chaining bombs!
  prism4, // v3.0: 4-orientation one-sided corner mirror (0..3); blocks from the back!
}

/// Placeable optical tool types in the player's inventory toolbelt.
enum OpticalToolKind { mirror, splitter }

/// Visual explosion / shatter event emitted when a beam melts ice or detonates a Nova Bomb.
class OpticalExplosionEvent {
  const OpticalExplosionEvent({
    required this.x,
    required this.y,
    required this.isNovaBomb,
    required this.color,
    required this.comboIndex,
  });

  final int x;
  final int y;
  final bool isNovaBomb;
  final LightColor color;
  final int comboIndex;
}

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

  /// For mirror/splitter: 0 = '/', 1 = '\'.
  /// For prism4 (4-way one-sided reflector):
  ///   0: reflects S->E and W->N (open NE corner)
  ///   1: reflects W->S and N->E (open SE corner)
  ///   2: reflects N->W and E->S (open SW corner)
  ///   3: reflects E->N and S->W (open NW corner)
  final int orientation;

  final LightColor color;
  final LightDir direction;
  final bool locked;
  final int portalGroup;
  final bool playerPlaced;

  bool get isRotatable =>
      !locked &&
      (kind == OpticalTileKind.mirror ||
          kind == OpticalTileKind.splitter ||
          kind == OpticalTileKind.prism4);

  int get orientationCount => kind == OpticalTileKind.prism4 ? 4 : 2;

  OpticalTile rotated() {
    if (!isRotatable) return this;
    return OpticalTile(
      kind: kind,
      orientation: (orientation + 1) % orientationCount,
      color: color,
      direction: direction,
      locked: locked,
      portalGroup: portalGroup,
      playerPlaced: playerPlaced,
    );
  }
}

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

class OpticalTraceResult {
  const OpticalTraceResult({
    required this.segments,
    required this.receiverPower,
    required this.triggeredHazards,
    required this.struckMeltables,
    required this.allReceiversSolved,
    required this.litReceiverCount,
    required this.totalReceiverCount,
  });

  final List<BeamSegment> segments;
  final Map<int, LightColor> receiverPower;
  final Set<int> triggeredHazards;

  /// Key = y * 100 + x -> beam color that struck an `iceBlock` or `bombCrystal`.
  final Map<int, LightColor> struckMeltables;

  final bool allReceiversSolved;
  final int litReceiverCount;
  final int totalReceiverCount;

  bool get hasHazardShortCircuit => triggeredHazards.isNotEmpty;
}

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
  final int realmIndex; // 0..6
  final String titleTr;
  final String titleEn;
  final String subtitleTr;
  final String subtitleEn;
  final int width;
  final int height;
  final int parMoves;
  final Map<int, OpticalTile> tiles;
  final Map<int, int> solutionOrientations;
  final Map<int, SolutionPlacement> solutionPlacements;
  final Map<OpticalToolKind, int> inventory;
  final int? maxMoves;
  final bool isBoss;
  final int themeIndex;

  bool get hasInventory =>
      inventory.values.any((count) => count > 0) ||
      solutionPlacements.isNotEmpty;

  bool get hasExplosives => tiles.values.any(
        (t) =>
            t.kind == OpticalTileKind.iceBlock ||
            t.kind == OpticalTileKind.bombCrystal,
      );
}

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
    required this.shatteredCount,
  });

  final List<List<OpticalTile>> grid;
  final Map<OpticalToolKind, int> inventory;
  final int shatteredCount;
}

/// Live mutable session for a single Optical Chamber with Ice Melt, Nova Bombs,
/// 4-Way Prisms, Master Difficulty, and Unlimited Undo.
class OpticsEngine {
  OpticsEngine({required OpticalChamberSpec chamber, this.masterMode = false})
      : _chamber = chamber {
    reset();
  }

  OpticalChamberSpec _chamber;
  bool masterMode;
  late List<List<OpticalTile>> _grid;
  late Map<OpticalToolKind, int> _inventory;
  final List<_OpticsSnapshot> _history = <_OpticsSnapshot>[];
  int _moves = 0;
  int _shatteredCount = 0;
  List<OpticalExplosionEvent> _lastExplosions = const <OpticalExplosionEvent>[];
  late OpticalTraceResult _trace;

  OpticalChamberSpec get chamber => _chamber;
  int get width => _chamber.width;
  int get height => _chamber.height;
  int get moves => _moves;
  int get shatteredCount => _shatteredCount;
  List<OpticalExplosionEvent> get lastExplosions => _lastExplosions;

  int? get maxMoves {
    if (_chamber.maxMoves != null) {
      return masterMode
          ? (_chamber.maxMoves! - 2).clamp(_chamber.parMoves, _chamber.maxMoves!)
          : _chamber.maxMoves;
    }
    if (masterMode) {
      return _chamber.parMoves + 3;
    }
    return null;
  }

  int? get movesRemaining => maxMoves == null ? null : (maxMoves! - _moves);
  bool get canUndo => _history.isNotEmpty;
  OpticalTraceResult get trace => _trace;
  bool get isSolved => _trace.allReceiversSolved;
  bool get isOutOfMoves => !isSolved && maxMoves != null && _moves >= maxMoves!;
  Map<OpticalToolKind, int> get inventory =>
      Map<OpticalToolKind, int>.unmodifiable(_inventory);

  int remainingToolCount(OpticalToolKind tool) => _inventory[tool] ?? 0;

  OpticalTile tileAt(int x, int y) => _grid[y][x];

  void loadChamber(OpticalChamberSpec chamber) {
    _chamber = chamber;
    reset();
  }

  void setMasterMode(bool enabled) {
    if (masterMode == enabled) return;
    masterMode = enabled;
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
    _shatteredCount = 0;
    _lastExplosions = const <OpticalExplosionEvent>[];
    _trace = traceGrid(_grid);
  }

  void _pushHistory() {
    _history.add(
      _OpticsSnapshot(
        grid: <List<OpticalTile>>[
          for (final row in _grid) List<OpticalTile>.from(row),
        ],
        inventory: Map<OpticalToolKind, int>.from(_inventory),
        shatteredCount: _shatteredCount,
      ),
    );
  }

  /// Resolves chain-reaction Ice Melts & 3x3 Nova Bomb detonations triggered by active beams!
  List<OpticalExplosionEvent> _resolveExplosiveCascade() {
    final events = <OpticalExplosionEvent>[];
    var combo = 0;
    for (var wave = 0; wave < 8; wave++) {
      final struck = _trace.struckMeltables;
      if (struck.isEmpty) break;
      final bombQueue = Queue<(int, int, LightColor)>();

      for (final entry in struck.entries) {
        final y = entry.key ~/ 100;
        final x = entry.key % 100;
        final tile = _grid[y][x];
        if (tile.kind == OpticalTileKind.iceBlock) {
          _grid[y][x] = const OpticalTile(kind: OpticalTileKind.empty);
          combo++;
          _shatteredCount++;
          events.add(
            OpticalExplosionEvent(
              x: x,
              y: y,
              isNovaBomb: false,
              color: entry.value,
              comboIndex: combo,
            ),
          );
        } else if (tile.kind == OpticalTileKind.bombCrystal) {
          bombQueue.add((x, y, entry.value));
        }
      }

      while (bombQueue.isNotEmpty) {
        final (bx, by, bCol) = bombQueue.removeFirst();
        if (_grid[by][bx].kind != OpticalTileKind.bombCrystal) continue;
        _grid[by][bx] = const OpticalTile(kind: OpticalTileKind.empty);
        combo++;
        _shatteredCount++;
        events.add(
          OpticalExplosionEvent(
            x: bx,
            y: by,
            isNovaBomb: true,
            color: bCol,
            comboIndex: combo,
          ),
        );
        // 3x3 blast shatters adjacent iceBlocks and chain-detonates nearby bombCrystals!
        for (var dy = -1; dy <= 1; dy++) {
          for (var dx = -1; dx <= 1; dx++) {
            final nx = bx + dx;
            final ny = by + dy;
            if (nx < 0 || nx >= width || ny < 0 || ny >= height) continue;
            final nt = _grid[ny][nx];
            if (nt.kind == OpticalTileKind.iceBlock) {
              _grid[ny][nx] = const OpticalTile(kind: OpticalTileKind.empty);
              combo++;
              _shatteredCount++;
              events.add(
                OpticalExplosionEvent(
                  x: nx,
                  y: ny,
                  isNovaBomb: false,
                  color: bCol,
                  comboIndex: combo,
                ),
              );
            } else if (nt.kind == OpticalTileKind.bombCrystal) {
              bombQueue.add((nx, ny, bCol));
            }
          }
        }
      }
      // Re-trace so newly opened corridors immediately propagate lasers!
      _trace = traceGrid(_grid);
    }
    return events;
  }

  /// Taps a cell on the optical bench (place from inventory or rotate) and
  /// immediately triggers any Ice Melt / Nova Bomb chain reactions!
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
      _lastExplosions = _resolveExplosiveCascade();
      return true;
    }

    if (!tile.isRotatable) return false;
    _pushHistory();
    _grid[y][x] = tile.rotated();
    _moves++;
    _trace = traceGrid(_grid);
    _lastExplosions = _resolveExplosiveCascade();
    return true;
  }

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
    _lastExplosions = const <OpticalExplosionEvent>[];
    return true;
  }

  bool undo() {
    if (_history.isEmpty) return false;
    final prev = _history.removeLast();
    _grid = prev.grid;
    _inventory = prev.inventory;
    _shatteredCount = prev.shatteredCount;
    if (_moves > 0) _moves--;
    _trace = traceGrid(_grid);
    _lastExplosions = const <OpticalExplosionEvent>[];
    return true;
  }

  int computeStars() {
    if (!isSolved) return 0;
    if (_moves <= _chamber.parMoves) return 3;
    if (_moves <= _chamber.parMoves + 3) return 2;
    return 1;
  }

  OpticalHint? nextHint() {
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

  /// Applies canonical solution and resolves any Ice Melt / Nova Bomb chain reactions!
  void applyCanonicalSolution() {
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
    _lastExplosions = _resolveExplosiveCascade();
  }

  /// Pure deterministic real-time ray tracer with RGB mixing, Portals, Hazards,
  /// 4-Way Prisms, and Meltable Ice / Nova Bomb strike detection.
  static OpticalTraceResult traceGrid(List<List<OpticalTile>> grid) {
    final h = grid.length;
    final w = h == 0 ? 0 : grid[0].length;
    final segments = <BeamSegment>[];
    final receiverPower = <int, LightColor>{};
    final triggeredHazards = <int>{};
    final struckMeltables = <int, LightColor>{};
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

          case OpticalTileKind.iceBlock:
          case OpticalTileKind.bombCrystal:
            struckMeltables[cy * 100 + cx] = beamColor;

          case OpticalTileKind.receiver:
            final key = cy * 100 + cx;
            receiverPower[key] = (receiverPower[key] ?? LightColor.none).mix(
              beamColor,
            );
            enqueue(cx, cy, dir, mask);

          case OpticalTileKind.mirror:
            final reflected = _reflect(dir, tile.orientation);
            enqueue(cx, cy, reflected, mask);

          case OpticalTileKind.prism4:
            final reflected = _reflectPrism4(dir, tile.orientation);
            if (reflected != null) {
              enqueue(cx, cy, reflected, mask);
            }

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
      struckMeltables: struckMeltables,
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

  /// One-sided 4-orientation corner prism reflector (blocks beams hitting its obsidian back!).
  /// - 0 (open NE): south->east, west->north
  /// - 1 (open SE): north->east, west->south
  /// - 2 (open SW): north->west, east->south
  /// - 3 (open NW): south->west, east->north
  static LightDir? _reflectPrism4(LightDir incoming, int orientation) {
    switch (orientation % 4) {
      case 0:
        if (incoming == LightDir.south) return LightDir.east;
        if (incoming == LightDir.west) return LightDir.north;
        return null;
      case 1:
        if (incoming == LightDir.north) return LightDir.east;
        if (incoming == LightDir.west) return LightDir.south;
        return null;
      case 2:
        if (incoming == LightDir.north) return LightDir.west;
        if (incoming == LightDir.east) return LightDir.south;
        return null;
      case 3:
        if (incoming == LightDir.south) return LightDir.west;
        if (incoming == LightDir.east) return LightDir.north;
        return null;
      default:
        return null;
    }
  }
}
