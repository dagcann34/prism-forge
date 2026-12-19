/// Pure-Dart real-time RGB optical laser ray-tracing engine for PRISM FORGE 2.0.
///
/// Features:
/// - True additive RGB light color mixing (Red, Green, Blue, Cyan, Magenta, Yellow, White)
/// - Continuous ray-tracing with cycle detection across Mirrors (/ and \),
///   Beam Splitters (T / +), Chromatic Filters (R/G/B), Obsidian Walls, and Crystal Receivers
/// - Tap-to-rotate optical components + optional placeable toolbelt components
/// - Deterministic canonical-solution hint engine & 1-3 star par scoring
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
  mirror, // orientation 0 = '/' (N<->E, S<->W), orientation 1 = '\' (N<->W, S<->E)
  splitter, // orientation 0 = '/' half-mirror (passes straight + reflects 90°), 1 = '\' half-mirror
  filter, // shifts any passing beam to `color`
}

class OpticalTile {
  const OpticalTile({
    required this.kind,
    this.orientation = 0,
    this.color = LightColor.none,
    this.direction = LightDir.east,
    this.locked = false,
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

/// Complete real-time optical trace snapshot for rendering & win detection.
class OpticalTraceResult {
  const OpticalTraceResult({
    required this.segments,
    required this.receiverPower,
    required this.allReceiversSolved,
    required this.litReceiverCount,
    required this.totalReceiverCount,
  });

  final List<BeamSegment> segments;

  /// Key = y * 100 + x -> mixed incoming LightColor hitting that receiver.
  final Map<int, LightColor> receiverPower;
  final bool allReceiversSolved;
  final int litReceiverCount;
  final int totalReceiverCount;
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
  });

  final int id;
  final int realmIndex; // 0..3
  final String titleTr;
  final String titleEn;
  final String subtitleTr;
  final String subtitleEn;
  final int width;
  final int height;
  final int parMoves;

  /// Initial tile map: key = y * 100 + x.
  final Map<int, OpticalTile> tiles;

  /// Canonical target orientation (0 or 1) for every rotatable tile (key = y * 100 + x).
  final Map<int, int> solutionOrientations;
}

/// Hint suggestion pointing to the next rotatable optical tile to adjust.
class OpticalHint {
  const OpticalHint({
    required this.x,
    required this.y,
    required this.targetOrientation,
  });

  final int x;
  final int y;
  final int targetOrientation;
}

/// Live mutable session for a single Optical Chamber with unlimited Undo.
class OpticsEngine {
  OpticsEngine({required OpticalChamberSpec chamber}) : _chamber = chamber {
    reset();
  }

  OpticalChamberSpec _chamber;
  late List<List<OpticalTile>> _grid;
  final List<List<List<OpticalTile>>> _history = <List<List<OpticalTile>>>[];
  int _moves = 0;
  late OpticalTraceResult _trace;

  OpticalChamberSpec get chamber => _chamber;
  int get width => _chamber.width;
  int get height => _chamber.height;
  int get moves => _moves;
  bool get canUndo => _history.isNotEmpty;
  OpticalTraceResult get trace => _trace;
  bool get isSolved => _trace.allReceiversSolved;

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
    _history.clear();
    _moves = 0;
    _trace = traceGrid(_grid);
  }

  /// Taps a rotatable mirror or splitter to rotate it 90 degrees.
  /// Returns true if the tile was rotated.
  bool tapTile(int x, int y) {
    if (x < 0 || x >= width || y < 0 || y >= height) return false;
    final tile = _grid[y][x];
    if (!tile.isRotatable) return false;
    _history.add(
      <List<OpticalTile>>[
        for (final row in _grid) List<OpticalTile>.from(row),
      ],
    );
    _grid[y][x] = tile.rotated();
    _moves++;
    _trace = traceGrid(_grid);
    return true;
  }

  bool undo() {
    if (_history.isEmpty) return false;
    _grid = _history.removeLast();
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

  /// Returns the next rotatable tile whose orientation differs from canonical solution.
  OpticalHint? nextHint() {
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
        );
      }
    }
    _trace = traceGrid(_grid);
  }

  /// Pure deterministic real-time ray tracer with cycle protection & RGB color mixing.
  static OpticalTraceResult traceGrid(List<List<OpticalTile>> grid) {
    final h = grid.length;
    final w = h == 0 ? 0 : grid[0].length;
    final segments = <BeamSegment>[];
    final receiverPower = <int, LightColor>{};
    var totalReceivers = 0;

    // Queue entries: (x, y, dir, colorMask)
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

        // Hit a non-empty optical element at (cx, cy).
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

          case OpticalTileKind.receiver:
            final key = cy * 100 + cx;
            receiverPower[key] = (receiverPower[key] ?? LightColor.none).mix(
              beamColor,
            );
            // Receivers are translucent crystal lenses: light passes through to allow inline chaining!
            enqueue(cx, cy, dir, mask);

          case OpticalTileKind.mirror:
            final reflected = _reflect(dir, tile.orientation);
            enqueue(cx, cy, reflected, mask);

          case OpticalTileKind.splitter:
            // Half-silvered prism splitter: transmits straight AND reflects 90°!
            enqueue(cx, cy, dir, mask);
            final reflected = _reflect(dir, tile.orientation);
            enqueue(cx, cy, reflected, mask);

          case OpticalTileKind.filter:
            // Chromatic filter shifts passing light wavelength to tile.color.
            if (!tile.color.isNone) {
              enqueue(cx, cy, dir, tile.color.mask);
            }

          case OpticalTileKind.empty:
            break;
        }
        break;
      }

      // If beam exited the board boundary, draw segment to the edge.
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
      allReceiversSolved: totalReceivers > 0 && litCount == totalReceivers,
      litReceiverCount: litCount,
      totalReceiverCount: totalReceivers,
    );
  }

  /// Mirror reflection table:
  /// orientation 0 = '/' (bottom-left to top-right):
  ///   east -> north, north -> east, west -> south, south -> west
  /// orientation 1 = '\' (top-left to bottom-right):
  ///   east -> south, south -> east, west -> north, north -> west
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
