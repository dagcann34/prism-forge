/// PRISM FORGE 2.1 — Real-Time RGB Optical Laser & Mirror Routing Atelier.
///
/// Features:
/// - 120 handcrafted & verified optical chambers across 6 Realms + Endless Lab + Daily Circuit
/// - 12 distinct lush visual chamber themes + 4 unlockable Laser Beam Styles
/// - Inventory Toolbelt Placement (place & pick up mirrors/splitters), Quantum Portals,
///   Overload Hazard Crystals, and Move-Limited Boss Cathedrals
/// - Radiant Victory Showcase Animation keeping the completed glowing circuit visible!
/// - Prism Observatory Meta-Goal (6 Prism Monuments & 5 Mastery Ranks)
/// - Native iPad Two-Column Optical Atelier + One-Handed iPhone layout
library;

import 'dart:async';
import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../audio/prism_audio.dart';
import '../../audio/prism_synth.dart';
import '../../engine/models.dart';
import '../../optics/optics_chambers.dart';
import '../../optics/optics_engine.dart';
import '../../optics/optics_themes.dart';
import '../../services/achievements_service.dart';
import '../../services/ad_service.dart';
import '../../storage/prism_storage.dart';
import '../widgets/prism_juicy_button.dart';
import '../widgets/prism_launch_splash.dart';
import 'optics_board_painter.dart';

enum _OpticsPlayMode { campaign, daily, endless }

class OpticsGameScreen extends StatefulWidget {
  const OpticsGameScreen({
    super.key,
    required this.storage,
    required this.audio,
    required this.adService,
    required this.gamesService,
    this.initialChamberId = 1,
    this.skipSplashForTest = false,
  });

  final PrismStorage storage;
  final PrismAudio audio;
  final AdService adService;
  final PlatformGamesService gamesService;
  final int initialChamberId;
  final bool skipSplashForTest;

  @override
  State<OpticsGameScreen> createState() => _OpticsGameScreenState();
}

class _OpticsGameScreenState extends State<OpticsGameScreen>
    with TickerProviderStateMixin {
  late final AnimationController _ticker;
  late final AnimationController _victoryCtrl;
  late final AnimationController _fxCtrl;
  late OpticsEngine _engine;
  PrismSaveData _save = const PrismSaveData();
  bool _showSplash = true;
  _OpticsPlayMode _playMode = _OpticsPlayMode.campaign;
  int _endlessStreak = 0;
  int _selectedLaserStyle = 0;
  OpticalToolKind? _selectedTool;
  bool _removeToolActive = false;
  OpticalHint? _activeHint;
  (int, int)? _lastTapped;
  bool _showVictoryCard = false;

  // v3.0 Explosive Shatter Particles, Shockwaves & Micro Screen Shake!
  final List<OpticalShatterParticle> _particles = <OpticalShatterParticle>[];
  final List<OpticalShockwave> _shockwaves = <OpticalShockwave>[];
  final math.Random _fxRng = math.Random(20270101);
  double _shakeIntensity = 0.0;
  double _lastFxValue = 0.0;

  AppLocale get _locale => _save.locale;
  bool get _isTr => _locale == AppLocale.tr;
  int get _totalStars =>
      _save.questStarsByStage.values.fold<int>(0, (sum, v) => sum + v);
  OpticalChamberTheme get _theme =>
      OpticalThemeCatalog.forIndex(_engine.chamber.themeIndex);
  LaserBeamStyle get _beamStyle =>
      OpticalThemeCatalog.laserStyles[_selectedLaserStyle.clamp(
        0,
        OpticalThemeCatalog.laserStyles.length - 1,
      )];

  @override
  void initState() {
    super.initState();
    _showSplash = !widget.skipSplashForTest;
    _engine = OpticsEngine(
      chamber: OpticalChamberCatalog.byId(widget.initialChamberId),
    );
    _autoSelectInitialTool();
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
      value: 0.25,
    );
    _victoryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed &&
            mounted &&
            _engine.isSolved) {
          setState(() => _showVictoryCard = true);
        }
      });
    _fxCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..addListener(_stepFx);
    unawaited(_bootstrap());
  }

  void _stepFx() {
    final v = _fxCtrl.value;
    final dt = ((v - _lastFxValue).abs()).clamp(0.004, 0.05) * 0.95;
    _lastFxValue = v;

    for (var i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.life -= dt;
      if (p.life <= 0) {
        _particles.removeAt(i);
        continue;
      }
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.vy += 3.2 * dt; // subtle gravity on crystal shards
      p.vx *= 0.97;
      p.rotation += p.vRot * dt;
    }
    for (var i = _shockwaves.length - 1; i >= 0; i--) {
      final sw = _shockwaves[i];
      sw.age += dt;
      if (sw.isDone) {
        _shockwaves.removeAt(i);
      }
    }
    _shakeIntensity *= 0.86;
    if (_shakeIntensity < 0.15) _shakeIntensity = 0.0;
  }

  void _spawnTapSparks(int gx, int gy) {
    if (_save.reducedMotion) return;
    final col = _theme.accent;
    for (var i = 0; i < 8; i++) {
      final a = _fxRng.nextDouble() * math.pi * 2;
      final spd = 1.4 + _fxRng.nextDouble() * 2.4;
      _particles.add(
        OpticalShatterParticle(
          x: gx + 0.5,
          y: gy + 0.5,
          vx: math.cos(a) * spd,
          vy: math.sin(a) * spd - 0.5,
          size: 3.0 + _fxRng.nextDouble() * 2.5,
          color: i.isEven ? col : Colors.white,
          maxLife: 0.38 + _fxRng.nextDouble() * 0.2,
          rotation: a,
          vRot: (_fxRng.nextDouble() - 0.5) * 10,
          isShard: false,
        ),
      );
    }
    _lastFxValue = 0.0;
    unawaited(_fxCtrl.forward(from: 0.0));
  }

  void _spawnExplosionEffects(List<OpticalExplosionEvent> events) {
    if (events.isEmpty || _save.reducedMotion) return;
    var hasBomb = false;
    for (final ev in events) {
      if (ev.isNovaBomb) hasBomb = true;
      final col = ev.isNovaBomb
          ? const Color(0xFFFFD84D)
          : const Color(0xFF7DF9FF);
      final label = ev.isNovaBomb
          ? (_isTr
              ? '💥 ×${events.length} NOVA!'
              : '💥 ×${events.length} NOVA!')
          : (ev.comboIndex == events.length
              ? (_isTr ? '❄ ERİDİ!' : '❄ SHATTER!')
              : '');
      _shockwaves.add(
        OpticalShockwave(
          gridX: ev.x + 0.5,
          gridY: ev.y + 0.5,
          color: col,
          maxRadiusCells: ev.isNovaBomb ? 2.6 : 1.35,
          duration: ev.isNovaBomb ? 0.72 : 0.48,
          label: label,
        ),
      );
      final shardCount = ev.isNovaBomb ? 22 : 12;
      for (var i = 0; i < shardCount; i++) {
        final a = _fxRng.nextDouble() * math.pi * 2;
        final spd = (ev.isNovaBomb ? 2.4 : 1.6) + _fxRng.nextDouble() * 3.8;
        _particles.add(
          OpticalShatterParticle(
            x: ev.x + 0.5,
            y: ev.y + 0.5,
            vx: math.cos(a) * spd,
            vy: math.sin(a) * spd - 1.1,
            size: (ev.isNovaBomb ? 6.5 : 5.0) + _fxRng.nextDouble() * 4.0,
            color: i % 3 == 0
                ? Colors.white
                : (ev.isNovaBomb
                    ? (i.isEven ? const Color(0xFFFFD84D) : const Color(0xFFF04BFF))
                    : const Color(0xFF7DF9FF)),
            maxLife: 0.55 + _fxRng.nextDouble() * 0.35,
            rotation: _fxRng.nextDouble() * math.pi,
            vRot: (_fxRng.nextDouble() - 0.5) * 14,
            isShard: true,
          ),
        );
      }
    }
    _shakeIntensity = hasBomb ? 6.5 : 3.2;
    _lastFxValue = 0.0;
    unawaited(_fxCtrl.forward(from: 0.0));
  }

  Future<void> _bootstrap() async {
    final loaded = await widget.storage.load();
    if (!mounted) return;
    setState(() {
      _save = loaded;
      widget.audio.soundEnabled = loaded.soundEnabled;
      if (widget.initialChamberId == 1 && loaded.currentQuestStage > 1) {
        final safeId = loaded.currentQuestStage.clamp(
          1,
          OpticalChamberCatalog.chambers120.length,
        );
        _engine.loadChamber(OpticalChamberCatalog.byId(safeId));
        _autoSelectInitialTool();
      }
    });
    if (!_save.reducedMotion) {
      unawaited(_ticker.repeat());
    }
    unawaited(widget.adService.initialize());
    await widget.gamesService.trySilentSignIn();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    _victoryCtrl.dispose();
    _fxCtrl.dispose();
    widget.adService.dispose();
    super.dispose();
  }

  void _autoSelectInitialTool() {
    _removeToolActive = false;
    if (_engine.remainingToolCount(OpticalToolKind.mirror) > 0) {
      _selectedTool = OpticalToolKind.mirror;
    } else if (_engine.remainingToolCount(OpticalToolKind.splitter) > 0) {
      _selectedTool = OpticalToolKind.splitter;
    } else {
      _selectedTool = null;
    }
  }

  Future<void> _persistSave(PrismSaveData updated) async {
    setState(() => _save = updated);
    await widget.storage.save(updated);
  }

  void _toggleLocale() {
    final next = _locale == AppLocale.tr ? AppLocale.en : AppLocale.tr;
    unawaited(_persistSave(_save.copyWith(locale: next)));
  }

  void _toggleSound() {
    final next = !_save.soundEnabled;
    widget.audio.soundEnabled = next;
    unawaited(_persistSave(_save.copyWith(soundEnabled: next)));
  }

  Future<void> _handleGamesSignIn() async {
    await widget.gamesService.signInOptional();
    if (mounted) setState(() {});
  }

  void _loadChamber(
    OpticalChamberSpec spec, {
    _OpticsPlayMode mode = _OpticsPlayMode.campaign,
  }) {
    _victoryCtrl.reset();
    _fxCtrl.reset();
    _particles.clear();
    _shockwaves.clear();
    _shakeIntensity = 0.0;
    setState(() {
      _playMode = mode;
      _activeHint = null;
      _lastTapped = null;
      _showVictoryCard = false;
      _engine.loadChamber(spec);
      _autoSelectInitialTool();
    });
    if (mode == _OpticsPlayMode.campaign) {
      unawaited(_persistSave(_save.copyWith(currentQuestStage: spec.id)));
    }
  }

  void _handleBoardTap(TapUpDetails details, Size boardWidgetSize) {
    if (_engine.isSolved || _engine.isOutOfMoves) return;
    final w = _engine.width;
    final h = _engine.height;
    final cell = math.min(
      (boardWidgetSize.width - OpticsBoardPainter.pad * 2) / w,
      (boardWidgetSize.height - OpticsBoardPainter.pad * 2) / h,
    );
    final ox = (boardWidgetSize.width - cell * w) / 2.0;
    final oy = (boardWidgetSize.height - cell * h) / 2.0;
    final gx = ((details.localPosition.dx - ox) / cell).floor();
    final gy = ((details.localPosition.dy - oy) / cell).floor();
    if (gx < 0 || gx >= w || gy < 0 || gy >= h) return;

    var changed = false;
    final tappedTile = _engine.tileAt(gx, gy);
    if (_removeToolActive && tappedTile.playerPlaced) {
      changed = _engine.removePlacedTile(gx, gy);
      if (changed) {
        widget.audio.playCue(PrismSoundCue.pickup);
        _autoSelectInitialTool();
      }
    } else {
      changed = _engine.tapTile(gx, gy, selectedTool: _selectedTool);
      if (changed && _selectedTool != null) {
        if (_engine.remainingToolCount(_selectedTool!) <= 0) {
          _autoSelectInitialTool();
        }
      }
    }
    if (!changed) return;

    final explosions = _engine.lastExplosions;
    if (explosions.isNotEmpty) {
      _spawnExplosionEffects(explosions);
      final hasBomb = explosions.any((e) => e.isNovaBomb);
      widget.audio.playCue(
        hasBomb ? PrismSoundCue.prismBlast : PrismSoundCue.frostCrack,
      );
      if (_save.hapticsEnabled) {
        unawaited(
          hasBomb
              ? HapticFeedback.heavyImpact()
              : HapticFeedback.mediumImpact(),
        );
      }
    } else {
      _spawnTapSparks(gx, gy);
      if (_save.hapticsEnabled) {
        unawaited(HapticFeedback.lightImpact());
      }
    }

    setState(() {
      _lastTapped = (gx, gy);
      if (_activeHint != null &&
          _activeHint!.x == gx &&
          _activeHint!.y == gy) {
        _activeHint = null;
      }
    });

    if (_engine.isSolved) {
      widget.audio.playCue(PrismSoundCue.stageClear);
      if (_save.hapticsEnabled) {
        unawaited(HapticFeedback.heavyImpact());
      }
      _recordChamberVictory();
      if (_save.reducedMotion) {
        _victoryCtrl.value = 1.0;
        setState(() => _showVictoryCard = true);
      } else {
        unawaited(_victoryCtrl.forward(from: 0.0));
      }
    } else if (_engine.trace.hasHazardShortCircuit) {
      widget.audio.playCue(PrismSoundCue.fail);
    } else if (explosions.isEmpty) {
      widget.audio.playCue(PrismSoundCue.rotate);
    }
  }

  void _recordChamberVictory() {
    final stars = _engine.computeStars();
    if (_playMode == _OpticsPlayMode.endless) {
      _endlessStreak++;
      final best = math.max(_save.bestBlitzScore, _endlessStreak);
      unawaited(
        _persistSave(
          _save.copyWith(
            bestBlitzScore: best,
            bestEndlessScore: _save.bestEndlessScore + stars * 120,
          ),
        ),
      );
      return;
    }

    final id = _engine.chamber.id;
    final prevStars = _save.questStarsByStage[id] ?? 0;
    final updatedStars = Map<int, int>.from(_save.questStarsByStage);
    if (stars > prevStars) {
      updatedStars[id] = stars;
    }
    unawaited(
      _persistSave(
        _save.copyWith(
          questStarsByStage: updatedStars,
          bestEndlessScore: _save.bestEndlessScore + stars * 100,
        ),
      ),
    );
  }

  void _handleNextChamber() {
    unawaited(widget.adService.maybeShowInterstitial());
    if (_playMode == _OpticsPlayMode.endless) {
      _loadChamber(
        OpticalChamberCatalog.generateEndlessChamber(_endlessStreak),
        mode: _OpticsPlayMode.endless,
      );
      return;
    }
    if (_playMode == _OpticsPlayMode.daily) {
      _loadChamber(OpticalChamberCatalog.byId(1), mode: _OpticsPlayMode.campaign);
      return;
    }
    final nextId = _engine.chamber.id < OpticalChamberCatalog.chambers120.length
        ? _engine.chamber.id + 1
        : 1;
    _loadChamber(
      OpticalChamberCatalog.byId(nextId),
      mode: _OpticsPlayMode.campaign,
    );
  }

  void _handleHint() {
    final next = _engine.nextHint();
    if (next == null) return;
    widget.audio.playCue(PrismSoundCue.pickup);
    setState(() {
      _activeHint = next;
      if (next.toolToPlace != null) {
        _removeToolActive = false;
        _selectedTool = next.toolToPlace;
      }
    });
  }

  void _handleUndo() {
    if (_engine.undo()) {
      _victoryCtrl.reset();
      widget.audio.playCue(PrismSoundCue.pickup);
      setState(() {
        _activeHint = null;
        _showVictoryCard = false;
      });
    }
  }

  void _handleReset() {
    _victoryCtrl.reset();
    widget.audio.playCue(PrismSoundCue.pickup);
    setState(() {
      _activeHint = null;
      _showVictoryCard = false;
      _engine.reset();
      _autoSelectInitialTool();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
      return PrismLaunchSplash(
        key: const ValueKey<String>('launch_splash_curtain'),
        locale: _locale,
        hasResumableRun: _save.currentQuestStage > 1,
        currentStage: _save.currentQuestStage,
        reducedMotion: _save.reducedMotion,
        gamesConnected: widget.gamesService.isConnected,
        gamesDisplayName: widget.gamesService.displayName,
        gamesServiceName: widget.gamesService.platformServiceName,
        onTapSignInGames: () => unawaited(_handleGamesSignIn()),
        onPlay: () => setState(() => _showSplash = false),
        onHowToPlay: _openHowToPlay,
        onToggleLocale: _toggleLocale,
      );
    }

    final th = _theme;
    return Scaffold(
      key: const ValueKey<String>('optics_game_scaffold'),
      backgroundColor: th.bgTop,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          // Nano Banana Illustrated Realm Backdrop (graceful fallback if unavailable)
          Positioned.fill(
            child: Image.asset(
              th.backdropAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
          // Smooth per-chamber color-tinted translucent veil for crisp laser contrast
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 450),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    th.bgTop.withValues(alpha: 0.70),
                    th.bgMid.withValues(alpha: 0.56),
                    th.bgBottom.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWideStudio =
                    constraints.maxWidth >= 810 && constraints.maxHeight >= 700;
                if (isWideStudio) {
                  return _buildWideStudioLayout();
                }
                return _buildPhoneLayout();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWideStudioLayout() {
    final th = _theme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeader(),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  flex: 56,
                  child: Container(
                    key: const ValueKey<String>('ipad_optical_workbench'),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: th.cardBg.withValues(alpha: 0.70),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: th.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: _buildBoardArea(),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  flex: 44,
                  child: SingleChildScrollView(
                    key: const ValueKey<String>('ipad_command_console'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _buildChamberHeaderCard(),
                        const SizedBox(height: 10),
                        _buildTelemetryRow(),
                        if (_engine.trace.hasHazardShortCircuit) ...<Widget>[
                          const SizedBox(height: 10),
                          _buildHazardAlertBanner(),
                        ],
                        if (_engine.chamber.hasInventory) ...<Widget>[
                          const SizedBox(height: 10),
                          _buildInventoryDock(),
                        ],
                        if (_showVictoryCard) ...<Widget>[
                          const SizedBox(height: 10),
                          _buildVictoryBannerCard(),
                        ],
                        const SizedBox(height: 10),
                        _buildRgbLegendCard(),
                        const SizedBox(height: 10),
                        _buildActionControls(),
                        const SizedBox(height: 10),
                        _buildModeQuickButtons(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.adService.isBannerVisible) ...<Widget>[
            const SizedBox(height: 10),
            _buildAdBannerSlot(),
          ],
        ],
      ),
    );
  }

  Widget _buildPhoneLayout() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeader(),
          const SizedBox(height: 7),
          _buildChamberHeaderCard(),
          const SizedBox(height: 7),
          _buildTelemetryRow(),
          if (_engine.trace.hasHazardShortCircuit) ...<Widget>[
            const SizedBox(height: 6),
            _buildHazardAlertBanner(),
          ],
          const SizedBox(height: 7),
          Expanded(child: _buildBoardArea()),
          if (_showVictoryCard) ...<Widget>[
            const SizedBox(height: 7),
            _buildVictoryBannerCard(),
          ] else if (_engine.chamber.hasInventory) ...<Widget>[
            const SizedBox(height: 7),
            _buildInventoryDock(),
          ] else ...<Widget>[
            const SizedBox(height: 7),
            _buildRgbLegendCard(compact: true),
          ],
          const SizedBox(height: 7),
          _buildActionControls(),
          if (widget.adService.isBannerVisible) ...<Widget>[
            const SizedBox(height: 6),
            _buildAdBannerSlot(),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final th = _theme;
    return Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: <Color>[th.accent, th.secondaryAccent],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.flare_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'PRISM FORGE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                _isTr ? th.nameTr : th.nameEn,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: th.accent.withValues(alpha: 0.90),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        PrismJuicyButton(
          key: const ValueKey<String>('observatory_button'),
          style: PrismJuiceStyle.gold,
          height: 32,
          borderRadius: 10,
          lipHeight: 2.4,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          reducedMotion: _save.reducedMotion,
          onTap: _openObservatoryModal,
          child: const Icon(Icons.auto_awesome_rounded, size: 15),
        ),
        const SizedBox(width: 5),
        PrismJuicyButton(
          key: const ValueKey<String>('chambers_button'),
          style: PrismJuiceStyle.lagoon,
          height: 32,
          borderRadius: 10,
          lipHeight: 2.4,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          reducedMotion: _save.reducedMotion,
          onTap: _openChamberPicker,
          child: Text(
            _isTr ? '150 Oda' : '150 Labs',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
          ),
        ),
        const SizedBox(width: 5),
        PrismJuicyButton(
          key: const ValueKey<String>('sound_button'),
          style: _save.soundEnabled
              ? PrismJuiceStyle.mint
              : PrismJuiceStyle.crimson,
          height: 32,
          borderRadius: 10,
          lipHeight: 2.4,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          reducedMotion: _save.reducedMotion,
          onTap: _toggleSound,
          child: Icon(
            _save.soundEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded,
            size: 15,
          ),
        ),
        const SizedBox(width: 5),
        PrismJuicyButton(
          key: const ValueKey<String>('lang_button'),
          style: PrismJuiceStyle.violet,
          height: 32,
          borderRadius: 10,
          lipHeight: 2.4,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          reducedMotion: _save.reducedMotion,
          onTap: _toggleLocale,
          child: Text(
            _isTr ? 'TR' : 'EN',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
          ),
        ),
      ],
    );
  }

  Widget _buildChamberHeaderCard() {
    final c = _engine.chamber;
    final th = _theme;
    final realm = OpticalChamberCatalog.realms[c.realmIndex.clamp(
      0,
      OpticalChamberCatalog.realms.length - 1,
    )];
    final modeTag = _playMode == _OpticsPlayMode.daily
        ? (_isTr ? 'GÜNLÜK OPTİK DEVRE' : 'DAILY OPTICAL CIRCUIT')
        : _playMode == _OpticsPlayMode.endless
            ? (_isTr
                ? 'SONSUZ LAB • SERİ: $_endlessStreak'
                : 'ENDLESS LAB • STREAK: $_endlessStreak')
            : '${_isTr ? realm.nameTr : realm.nameEn} • #${c.id}/150';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: th.cardBg.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: c.isBoss
              ? const Color(0xFFFFD84D).withValues(alpha: 0.75)
              : th.accent.withValues(alpha: 0.35),
          width: c.isBoss ? 1.6 : 1.0,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (c.isBoss)
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD84D),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'BOSS',
                          style: TextStyle(
                            color: Color(0xFF1E1B08),
                            fontSize: 9.5,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    Expanded(
                      child: Text(
                        modeTag,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: th.accent,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _isTr ? c.titleTr : c.titleEn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  _isTr ? c.subtitleTr : c.subtitleEn,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 10.8,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            key: const ValueKey<String>('master_mode_toggle'),
            onTap: () {
              _victoryCtrl.reset();
              setState(() {
                _showVictoryCard = false;
                _activeHint = null;
                _engine.setMasterMode(!_engine.masterMode);
                _autoSelectInitialTool();
              });
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
              decoration: BoxDecoration(
                color: _engine.masterMode
                    ? const Color(0xFF7F1D1D)
                    : th.boardSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _engine.masterMode
                      ? const Color(0xFFFF4D6D)
                      : th.accent.withValues(alpha: 0.35),
                ),
              ),
              child: Text(
                _engine.masterMode
                    ? (_isTr ? '🔥 ZOR' : '🔥 HARD')
                    : (_isTr ? 'NORMAL' : 'NORMAL'),
                style: TextStyle(
                  color: _engine.masterMode
                      ? const Color(0xFFFFD84D)
                      : const Color(0xFF94A3B8),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            key: const ValueKey<String>('how_to_play_button'),
            onTap: _openHowToPlay,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: th.boardSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: th.accent.withValues(alpha: 0.40)),
              ),
              child: Icon(
                Icons.help_outline_rounded,
                color: th.accent,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryRow() {
    final tr = _engine.trace;
    final hasLimit = _engine.maxMoves != null;
    final moveLabel = hasLimit
        ? (_isTr ? 'Kalan Hamle' : 'Moves Left')
        : (_isTr ? 'Hamle / Hedef' : 'Moves / Par');
    final moveVal = hasLimit
        ? '${_engine.movesRemaining} / ${_engine.maxMoves}'
        : '${_engine.moves} / ${_engine.chamber.parMoves}';
    final moveColor = hasLimit && (_engine.movesRemaining ?? 9) <= 2
        ? const Color(0xFFFF4D6D)
        : const Color(0xFFFFE047);

    return Row(
      children: <Widget>[
        _telemetryPill(
          label: _isTr ? 'Kristal Hedef' : 'Receivers Lit',
          value: '${tr.litReceiverCount} / ${tr.totalReceiverCount}',
          accent: tr.allReceiversSolved
              ? const Color(0xFF22E58B)
              : _theme.accent,
        ),
        const SizedBox(width: 8),
        _telemetryPill(
          label: moveLabel,
          value: moveVal,
          accent: moveColor,
        ),
        const SizedBox(width: 8),
        _telemetryPill(
          label: _isTr ? 'Gözlemevi ★' : 'Observatory ★',
          value: '$_totalStars / ${OpticalChamberCatalog.maxTotalStars}',
          accent: const Color(0xFFF04BFF),
        ),
      ],
    );
  }

  Widget _telemetryPill({
    required String label,
    required String value,
    required Color accent,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: _theme.cardBg.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF94A3B8),
                fontSize: 9.8,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 1),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  color: accent,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHazardAlertBanner() {
    return Container(
      key: const ValueKey<String>('hazard_warning_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF450A18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFF3860)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFFF4D6D),
            size: 16,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              _isTr
                  ? 'KISA DEVRE! Işını Karanlık Tehlike Kristalinden uzak tut!'
                  : 'SHORT-CIRCUIT! Keep laser beams away from the Dark Hazard!',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFFFFB3C1),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryDock() {
    final mirrors = _engine.remainingToolCount(OpticalToolKind.mirror);
    final splitters = _engine.remainingToolCount(OpticalToolKind.splitter);
    return Container(
      key: const ValueKey<String>('inventory_toolbelt_dock'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: _theme.cardBg.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFF22E58B).withValues(alpha: 0.45)),
      ),
      child: Row(
        children: <Widget>[
          _toolChip(
            key: const ValueKey<String>('tool_mirror_button'),
            icon: Icons.flip_rounded,
            label: _isTr ? 'Ayna ×$mirrors' : 'Mirror ×$mirrors',
            selected: !_removeToolActive && _selectedTool == OpticalToolKind.mirror,
            enabled: mirrors > 0,
            accent: const Color(0xFF22E8FF),
            onTap: () => setState(() {
              _removeToolActive = false;
              _selectedTool = OpticalToolKind.mirror;
            }),
          ),
          const SizedBox(width: 6),
          _toolChip(
            key: const ValueKey<String>('tool_splitter_button'),
            icon: Icons.call_split_rounded,
            label: _isTr ? 'Bölücü ×$splitters' : 'Split ×$splitters',
            selected: !_removeToolActive && _selectedTool == OpticalToolKind.splitter,
            enabled: splitters > 0,
            accent: const Color(0xFFFFE047),
            onTap: () => setState(() {
              _removeToolActive = false;
              _selectedTool = OpticalToolKind.splitter;
            }),
          ),
          const SizedBox(width: 6),
          _toolChip(
            key: const ValueKey<String>('tool_remove_button'),
            icon: Icons.backspace_outlined,
            label: _isTr ? 'Kaldır' : 'Pick Up',
            selected: _removeToolActive,
            enabled: true,
            accent: const Color(0xFFFF6B6B),
            onTap: () => setState(() {
              _removeToolActive = !_removeToolActive;
              if (_removeToolActive) _selectedTool = null;
            }),
          ),
        ],
      ),
    );
  }

  Widget _toolChip({
    required Key key,
    required IconData icon,
    required String label,
    required bool selected,
    required bool enabled,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        key: key,
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.24)
                : const Color(0xFF0B1328).withValues(alpha: enabled ? 0.85 : 0.4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected
                  ? accent
                  : Colors.white.withValues(alpha: enabled ? 0.2 : 0.08),
              width: selected ? 1.8 : 1.0,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon,
                  size: 14,
                  color: enabled ? accent : Colors.white30,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: enabled ? Colors.white : Colors.white38,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBoardArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight);
        final boardSize = Size(side, side);
        return Center(
          child: SizedBox(
            width: side,
            height: side,
            child: Stack(
              children: <Widget>[
                GestureDetector(
                  key: const ValueKey<String>('optics_board_canvas'),
                  onTapUp: (details) => _handleBoardTap(details, boardSize),
                  child: AnimatedBuilder(
                    animation: Listenable.merge(<Listenable>[
                      _ticker,
                      _victoryCtrl,
                      _fxCtrl,
                    ]),
                    builder: (context, _) {
                      final shakeX = _shakeIntensity > 0
                          ? math.sin(_fxCtrl.value * math.pi * 16) *
                              _shakeIntensity
                          : 0.0;
                      final shakeY = _shakeIntensity > 0
                          ? math.cos(_fxCtrl.value * math.pi * 12) *
                              _shakeIntensity *
                              0.7
                          : 0.0;
                      return Transform.translate(
                        offset: Offset(shakeX, shakeY),
                        child: CustomPaint(
                          size: boardSize,
                          painter: OpticsBoardPainter(
                            engine: _engine,
                            theme: _theme,
                            beamStyle: _beamStyle,
                            phase: _save.reducedMotion ? 0.25 : _ticker.value,
                            reducedMotion: _save.reducedMotion,
                            hint: _engine.masterMode ? null : _activeHint,
                            lastTappedCell: _lastTapped,
                            victoryProgress: _engine.isSolved
                                ? (_save.reducedMotion
                                    ? 1.0
                                    : _victoryCtrl.value)
                                : 0.0,
                            particles: _particles,
                            shockwaves: _shockwaves,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (_engine.isOutOfMoves) _buildOutOfMovesOverlay(),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Sleek non-blocking Victory Banner shown BELOW the completed glowing board
  /// after the 1.35s showcase animation finishes — so the solved laser circuit stays 100% visible!
  Widget _buildVictoryBannerCard() {
    final stars = _engine.computeStars();
    return Container(
      key: const ValueKey<String>('victory_banner_card'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF0A2E23), Color(0xFF102447)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF22E58B), width: 1.8),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    for (var i = 0; i < 3; i++)
                      Icon(
                        i < stars
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: const Color(0xFFFFE047),
                        size: 18,
                      ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _isTr ? 'DEVRE KİLİTLENDİ!' : 'CIRCUIT LOCKED!',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF22E58B),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  _isTr
                      ? '${_engine.moves} hamlede çözüldü (Hedef: ${_engine.chamber.parMoves})'
                      : 'Solved in ${_engine.moves} moves (Par: ${_engine.chamber.parMoves})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PrismJuicyButton(
            key: const ValueKey<String>('next_chamber_button'),
            style: PrismJuiceStyle.mint,
            height: 38,
            borderRadius: 11,
            lipHeight: 3.0,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            reducedMotion: _save.reducedMotion,
            onTap: _handleNextChamber,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    _isTr ? 'SONRAKİ' : 'NEXT',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_rounded, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutOfMovesOverlay() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xCC1A0710),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF2B0B17),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFFF4D6D), width: 2.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.bolt_rounded,
                  color: Color(0xFFFF4D6D),
                  size: 36,
                ),
                const SizedBox(height: 6),
                Text(
                  _isTr ? 'HAMLE HAKKI BİTTİ!' : 'OUT OF MOVES!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _isTr
                      ? 'Boss odasını hamle bütçesi içinde tamamlamalısın.'
                      : 'Complete the Boss Chamber within the move limit.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFFFB3C1),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 14),
                PrismJuicyButton(
                  key: const ValueKey<String>('retry_boss_button'),
                  style: PrismJuiceStyle.coral,
                  height: 40,
                  borderRadius: 12,
                  lipHeight: 3.0,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  reducedMotion: _save.reducedMotion,
                  onTap: _handleReset,
                  child: Text(
                    _isTr ? 'TEKRAR DENE' : 'TRY AGAIN',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRgbLegendCard({bool compact = false}) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 10,
        vertical: compact ? 6 : 9,
      ),
      decoration: BoxDecoration(
        color: _theme.cardBg.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _theme.secondaryAccent.withValues(alpha: 0.35),
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 5,
        alignment: WrapAlignment.center,
        children: <Widget>[
          _mixChip(
            const Color(0xFFFFE047),
            _isTr ? 'K + Y = Sarı' : 'R + G = Yellow',
          ),
          _mixChip(
            const Color(0xFFF04BFF),
            _isTr ? 'K + M = Eflatun' : 'R + B = Magenta',
          ),
          _mixChip(
            const Color(0xFF22E8FF),
            _isTr ? 'Y + M = Camgöbeği' : 'G + B = Cyan',
          ),
          _mixChip(
            Colors.white,
            _isTr ? 'K+Y+M = Beyaz' : 'R+G+B = White',
          ),
        ],
      ),
    );
  }

  Widget _mixChip(Color dotColor, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 10.2,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildActionControls() {
    return Row(
      children: <Widget>[
        Expanded(
          child: PrismJuicyButton(
            key: const ValueKey<String>('undo_button'),
            style: PrismJuiceStyle.lagoon,
            height: 39,
            borderRadius: 12,
            lipHeight: 2.8,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            enabled: _engine.canUndo,
            reducedMotion: _save.reducedMotion,
            onTap: _engine.canUndo ? _handleUndo : null,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.undo_rounded, size: 15),
                  const SizedBox(width: 4),
                  Text(
                    _isTr ? 'Geri Al' : 'Undo',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: PrismJuicyButton(
            key: const ValueKey<String>('hint_button'),
            style: PrismJuiceStyle.gold,
            height: 39,
            borderRadius: 12,
            lipHeight: 2.8,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            reducedMotion: _save.reducedMotion,
            onTap: _handleHint,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.lightbulb_rounded, size: 15),
                  const SizedBox(width: 4),
                  Text(
                    _isTr ? 'İpucu' : 'Hint',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: PrismJuicyButton(
            key: const ValueKey<String>('endless_lab_button'),
            style: PrismJuiceStyle.violet,
            height: 39,
            borderRadius: 12,
            lipHeight: 2.8,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            reducedMotion: _save.reducedMotion,
            onTap: () {
              _endlessStreak = 0;
              _loadChamber(
                OpticalChamberCatalog.generateEndlessChamber(0),
                mode: _OpticsPlayMode.endless,
              );
            },
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.all_inclusive_rounded, size: 15),
                  const SizedBox(width: 4),
                  Text(
                    _isTr ? 'Sonsuz' : 'Endless',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: PrismJuicyButton(
            key: const ValueKey<String>('reset_button'),
            style: PrismJuiceStyle.coral,
            height: 39,
            borderRadius: 12,
            lipHeight: 2.8,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            reducedMotion: _save.reducedMotion,
            onTap: _handleReset,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.refresh_rounded, size: 15),
                  const SizedBox(width: 4),
                  Text(
                    _isTr ? 'Sıfırla' : 'Reset',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildModeQuickButtons() {
    return Row(
      children: <Widget>[
        Expanded(
          child: PrismJuicyButton(
            key: const ValueKey<String>('daily_circuit_button'),
            style: PrismJuiceStyle.violet,
            height: 38,
            borderRadius: 12,
            lipHeight: 2.6,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            reducedMotion: _save.reducedMotion,
            onTap: () => _loadChamber(
              OpticalChamberCatalog.dailyForDate(DateTime.now()),
              mode: _OpticsPlayMode.daily,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.calendar_today_rounded, size: 14),
                  const SizedBox(width: 5),
                  Text(
                    _isTr ? 'Günlük Devre' : 'Daily Circuit',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: PrismJuicyButton(
            key: const ValueKey<String>('prev_next_picker_button'),
            style: PrismJuiceStyle.mint,
            height: 38,
            borderRadius: 12,
            lipHeight: 2.6,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            reducedMotion: _save.reducedMotion,
            onTap: _openObservatoryModal,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Icon(Icons.auto_awesome_rounded, size: 14),
                  const SizedBox(width: 5),
                  Text(
                    _isTr ? 'Gözlemevi' : 'Observatory',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdBannerSlot() {
    final fallbackLabel = _isTr
        ? 'PRISM FORGE 2.1 • Optik Lazer Gözlemevi'
        : 'PRISM FORGE 2.1 • Optical Laser Observatory';
    return LayoutBuilder(
      builder: (context, constraints) => AnimatedBuilder(
        animation: widget.adService.statusListenable,
        builder: (context, _) => Center(
          child: widget.adService.buildBannerWidget(
            maxWidth: constraints.maxWidth,
            surfaceColor: _theme.cardBg,
            borderColor: _theme.accent.withValues(alpha: 0.25),
            textColor: const Color(0xFF94A3B8),
            fallbackLabel: fallbackLabel,
          ),
        ),
      ),
    );
  }

  /// Prism Observatory Meta-Goal Modal: 6 Monuments + Mastery Rank + 4 Unlockable Laser Styles!
  void _openObservatoryModal() {
    final rank = OpticalThemeCatalog.rankForStars(_totalStars);
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF0B132B),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        isScrollControlled: true,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (ctx, setModalState) {
              return DraggableScrollableSheet(
                initialChildSize: 0.80,
                minChildSize: 0.55,
                maxChildSize: 0.92,
                expand: false,
                builder: (context, scrollCtrl) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    _isTr
                                        ? 'Prizma Gözlemevi • $_totalStars/450 ★'
                                        : 'Prism Observatory • $_totalStars/450 ★',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    '${_isTr ? "Rütbe:" : "Rank:"} ${_isTr ? rank.titleTr : rank.titleEn} • ${_isTr ? "Sonsuz Rekor:" : "Endless Best:"} ${_save.bestBlitzScore}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: rank.accent,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(ctx).pop(),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: ListView(
                            controller: scrollCtrl,
                            children: <Widget>[
                              Text(
                                _isTr
                                    ? 'Lazer Işın Temaları (Yıldızla Açılır)'
                                    : 'Laser Beam Styles (Unlock with Stars)',
                                style: const TextStyle(
                                  color: Color(0xFF38BDF8),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: OpticalThemeCatalog.laserStyles
                                    .map((style) {
                                  final unlocked =
                                      _totalStars >= style.requiredStars;
                                  final active =
                                      _selectedLaserStyle == style.index;
                                  return InkWell(
                                    onTap: unlocked
                                        ? () {
                                            setState(
                                              () => _selectedLaserStyle =
                                                  style.index,
                                            );
                                            setModalState(() {});
                                          }
                                        : null,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      width: 152,
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: active
                                            ? style.swatch.withValues(
                                                alpha: 0.22,
                                              )
                                            : const Color(0xFF142142),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: active
                                              ? style.swatch
                                              : Colors.white24,
                                        ),
                                      ),
                                      child: Row(
                                        children: <Widget>[
                                          Container(
                                            width: 14,
                                            height: 14,
                                            decoration: BoxDecoration(
                                              color: style.swatch,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  _isTr
                                                      ? style.nameTr
                                                      : style.nameEn,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                Text(
                                                  unlocked
                                                      ? (active
                                                          ? (_isTr
                                                              ? 'Aktif'
                                                              : 'Active')
                                                          : (_isTr
                                                              ? 'Seç'
                                                              : 'Equip'))
                                                      : '🔒 ${style.requiredStars} ★',
                                                  style: TextStyle(
                                                    color: unlocked
                                                        ? const Color(
                                                            0xFF22E58B,
                                                          )
                                                        : const Color(
                                                            0xFFFFE047,
                                                          ),
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _isTr
                                    ? '7 Antik Prizma Anıtı (Diyar İlerlemesi)'
                                    : '7 Ancient Prism Monuments (Realm Progress)',
                                style: const TextStyle(
                                  color: Color(0xFF38BDF8),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (final realm in OpticalChamberCatalog.realms)
                                _buildMonumentRow(realm),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildMonumentRow(OpticalRealmMeta realm) {
    final startId = realm.index * 20 + 1;
    final endId = startId + 19;
    var stars = 0;
    for (var id = startId; id <= endId; id++) {
      stars += _save.questStarsByStage[id] ?? 0;
    }
    final pct = (stars / 60.0).clamp(0.0, 1.0);
    final th = OpticalThemeCatalog.forIndex(realm.index * 2);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: th.cardBg.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: th.accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                pct >= 1.0 ? Icons.verified_rounded : Icons.diamond_rounded,
                color: th.accent,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${realm.index + 1}. ${_isTr ? realm.monumentTr : realm.monumentEn}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '$stars / 60 ★',
                style: TextStyle(
                  color: th.accent,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 6,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(th.accent),
            ),
          ),
        ],
      ),
    );
  }

  void _openChamberPicker() {
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF0D1730),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        isScrollControlled: true,
        builder: (ctx) {
          return DraggableScrollableSheet(
            initialChildSize: 0.80,
            minChildSize: 0.5,
            maxChildSize: 0.92,
            expand: false,
            builder: (context, scrollCtrl) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                child: Column(
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _isTr
                                ? 'Optik Odalar (7 Diyar • 150 Devre)'
                                : 'Optical Chambers (7 Realms • 150 Circuits)',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(ctx).pop(),
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollCtrl,
                        itemCount: OpticalChamberCatalog.realms.length,
                        itemBuilder: (context, realmIdx) {
                          final realm = OpticalChamberCatalog.realms[realmIdx];
                          final items = OpticalChamberCatalog.chambers120
                              .where((c) => c.realmIndex == realmIdx)
                              .toList();
                          final realmTheme =
                              OpticalThemeCatalog.forIndex(realmIdx * 2);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '${realmIdx + 1}. ${_isTr ? realm.nameTr : realm.nameEn}',
                                  style: TextStyle(
                                    color: realmTheme.accent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 7,
                                  runSpacing: 7,
                                  children: items.map((spec) {
                                    final stars =
                                        _save.questStarsByStage[spec.id] ?? 0;
                                    final isCurrent =
                                        _playMode == _OpticsPlayMode.campaign &&
                                        _engine.chamber.id == spec.id;
                                    return InkWell(
                                      key: ValueKey<String>(
                                        'chamber_tile_${spec.id}',
                                      ),
                                      onTap: () {
                                        Navigator.of(ctx).pop();
                                        _loadChamber(
                                          spec,
                                          mode: _OpticsPlayMode.campaign,
                                        );
                                      },
                                      borderRadius: BorderRadius.circular(11),
                                      child: Container(
                                        width: 68,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 7,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isCurrent
                                              ? const Color(0xFF1D4ED8)
                                              : spec.isBoss
                                                  ? const Color(0xFF3B2409)
                                                  : const Color(0xFF162447),
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          border: Border.all(
                                            color: isCurrent
                                                ? const Color(0xFF38BDF8)
                                                : spec.isBoss
                                                    ? const Color(0xFFFFD84D)
                                                    : Colors.white24,
                                          ),
                                        ),
                                        child: Column(
                                          children: <Widget>[
                                            Text(
                                              spec.isBoss
                                                  ? '👑#${spec.id}'
                                                  : '#${spec.id}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: <Widget>[
                                                for (var s = 0; s < 3; s++)
                                                  Icon(
                                                    s < stars
                                                        ? Icons.star_rounded
                                                        : Icons
                                                            .star_border_rounded,
                                                    size: 11,
                                                    color: const Color(
                                                      0xFFFFE047,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openHowToPlay() {
    var step = 0;
    final steps = <({
      IconData icon,
      Color accent,
      String titleTr,
      String titleEn,
      String bodyTr,
      String bodyEn,
      String tipTr,
      String tipEn,
    })>[
      (
        icon: Icons.flip_rounded,
        accent: const Color(0xFF22E8FF),
        titleTr: 'Aynalar & Işın Bölücüler',
        titleEn: 'Mirrors & Beam Splitters',
        bodyTr:
            'Herhangi bir aynaya dokunarak 90° döndür ve lazer ışınını kristal hedeflere yönlendir. Yarı geçirgen Işın Bölücüler ışığı hem düz geçirir hem de 90° yansıtarak tek lazerle birden fazla hedefi yakmanı sağlar!',
        bodyEn:
            'Tap any Mirror to rotate it 90° and steer laser beams into crystal receivers. Half-silvered Beam Splitters transmit straight AND reflect 90° to power multiple crystals at once!',
        tipTr: 'İpucu: Kristal alıcılar saydamdır — ışık içlerinden geçip arkadaki kristale ulaşabilir.',
        tipEn: 'Tip: Crystal receivers are translucent — beams pass right through them to inline targets.',
      ),
      (
        icon: Icons.construction_rounded,
        accent: const Color(0xFF22E58B),
        titleTr: 'Envanterden Parça Yerleştirme',
        titleEn: 'Toolbelt Piece Placement',
        bodyTr:
            'Optik Mühendislik (#41+) ve ileri odalarda alttaki envanterden Ayna veya Bölücü seçip boş karelere kendin yerleştir! Yerleştirdiğin parçaya tekrar dokunarak açısını çevirebilir veya "Kaldır" ile envantere geri alabilirsin.',
        bodyEn:
            'In Optical Engineering (#41+) and advanced labs, pick a Mirror or Splitter from your dock and place it on any empty cell! Tap placed pieces to rotate, or use Pick Up to reclaim them.',
        tipTr: 'İpucu: Yeşil çerçeveli parçalar senin yerleştirdiğin parçalardır.',
        tipEn: 'Tip: Green-rimmed pieces mark the tools you placed from your dock.',
      ),
      (
        icon: Icons.palette_rounded,
        accent: const Color(0xFFFFE047),
        titleTr: 'Gerçek RGB Işık Sentezi & Filtreler',
        titleEn: 'True RGB Mixing & Filters',
        bodyTr:
            'Farklı renkli lazerleri aynı kristal alıcıda buluşturarak yeni renkler üret:\n• Kırmızı + Yeşil = Sarı\n• Kırmızı + Mavi = Eflatun\n• Yeşil + Mavi = Camgöbeği\n• Kırmızı + Yeşil + Mavi = Saf Beyaz!\nElmas şeklindeki Kromatik Filtreler içinden geçen ışını kendi rengine dönüştürür.',
        bodyEn:
            'Merge primary lasers inside a crystal receiver to synthesize new colors:\n• Red + Green = Yellow\n• Red + Blue = Magenta\n• Green + Blue = Cyan\n• Red + Green + Blue = Pure White!\nDiamond Chromatic Filters shift any passing beam to their wavelength.',
        tipTr: 'İpucu: Tek bir Kırmızı lazeri bölücü ve filtrelerle Saf Beyaz ışığa dönüştürebilirsin!',
        tipEn: 'Tip: Split one Red laser through Green & Blue filters to forge Pure White light!',
      ),
      (
        icon: Icons.trip_origin_rounded,
        accent: const Color(0xFFF04BFF),
        titleTr: 'Kuantum Portallar & Tehlike Kristalleri',
        titleEn: 'Quantum Portals & Hazard Crystals',
        bodyTr:
            'Dönen Kuantum Portallara giren lazer, duvarların ötesindeki eş portaldan aynı yönde çıkar! Ancak sivri Karanlık Tehlike Kristallerine tek bir ışın bile çarparsa devre kısa devre yapar — ışınları mutlaka etrafından dolaştır.',
        bodyEn:
            'Beams entering a spinning Quantum Portal teleport out of its twin in the same direction! Beware spiky Dark Hazard Crystals: hitting one triggers a short-circuit that blocks completion.',
        tipTr: 'İpucu: Kısa devre uyarısı çıktığında kırmızı yanan tehlike kristalinden ışını uzaklaştır.',
        tipEn: 'Tip: Whenever Short-Circuit triggers, deflect the beam away from the glowing red hazard.',
      ),
      (
        icon: Icons.whatshot_rounded,
        accent: const Color(0xFFFF8A00),
        titleTr: 'Buzul Erimesi, Nova Bombası & 4 Açılı Prizma',
        titleEn: 'Ice Melt, Nova Bombs & 4-Way Prisms',
        bodyTr:
            'Lazeri buzlu kristal bloklara çevirdiğinde eriyip paramparça olurlar ve yeni koridorlar açılır! Altın-eflatun Nova Bombasını vurduğunda 3×3 şok dalgasıyla çevresindeki tüm buzulları zincirleme patlatır. Üçgen zırhlı 4 Açılı Prizmalar ise 4 yöne döner ve yalnızca parlak yüzünden yansıtır!',
        bodyEn:
            'Strike Frosted Ice Blocks with a laser to melt and shatter them open! Hit a golden-magenta Nova Bomb to trigger a 3×3 chain-reaction shockwave! Armored 4-Way Corner Prisms rotate across 4 angles and only reflect from their chrome face.',
        tipTr: 'Zorluk mu istiyorsun? Üstteki "🔥 ZOR" modunu açarak hamle limitiyle ustalaş!',
        tipEn: 'Want a real challenge? Toggle "🔥 HARD" mode for tight move limits & no hints!',
      ),
      (
        icon: Icons.auto_awesome_rounded,
        accent: const Color(0xFFFFD84D),
        titleTr: '150 Oda, Gözlemevi & Sonsuz Lab',
        titleEn: '150 Labs, Observatory & Endless Mode',
        bodyTr:
            '7 Diyar boyunca 150 benzersiz temalı odayı çöz, hamle limitli Boss Katedrallerini fethet ve 450 yıldız toplayarak Prizma Gözlemevi\'ndeki 7 Antik Anıtı aydınlat! Yıldız biriktirdikçe 4 özel Lazer Stili açılır; sınırsız seri için Sonsuz Lab seni bekliyor.',
        bodyEn:
            'Conquer 150 uniquely themed labs across 7 Realms, beat Move-Limited Boss Cathedrals, and collect 450 stars to illuminate all 7 Ancient Monuments in the Prism Observatory! Unlock 4 Laser Styles or test your streak in Endless Lab.',
        tipTr: 'Hedef hamlede (Par) bitirerek her odadan 3★ kazanabilirsin!',
        tipEn: 'Finish within Par moves to earn 3★ on every single chamber!',
      ),
    ];

    unawaited(
      showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setModalState) {
            final cur = steps[step];
            return AlertDialog(
              backgroundColor: const Color(0xFF0D1633),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(color: cur.accent.withValues(alpha: 0.75), width: 1.5),
              ),
              title: Row(
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cur.accent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(cur.icon, color: cur.accent, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          _isTr
                              ? 'Optik Lazer Rehberi • Adım ${step + 1} / ${steps.length}'
                              : 'Optical Guide • Step ${step + 1} / ${steps.length}',
                          style: TextStyle(
                            color: cur.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          _isTr ? cur.titleTr : cur.titleEn,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _isTr ? cur.bodyTr : cur.bodyEn,
                      style: const TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: cur.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: cur.accent.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        _isTr ? cur.tipTr : cur.tipEn,
                        style: TextStyle(
                          color: cur.accent,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (var i = 0; i < steps.length; i++)
                          Container(
                            width: i == step ? 20 : 7,
                            height: 7,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            decoration: BoxDecoration(
                              color: i == step ? cur.accent : Colors.white24,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                if (step > 0)
                  TextButton(
                    key: const ValueKey<String>('guide_prev_button'),
                    onPressed: () => setModalState(() => step--),
                    child: Text(
                      _isTr ? 'Geri' : 'Back',
                      style: const TextStyle(
                        color: Color(0xFF94A3B8),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                TextButton(
                  key: const ValueKey<String>('guide_next_button'),
                  onPressed: () {
                    if (step < steps.length - 1) {
                      setModalState(() => step++);
                    } else {
                      Navigator.of(ctx).pop();
                    }
                  },
                  child: Text(
                    step < steps.length - 1
                        ? (_isTr ? 'İleri →' : 'Next →')
                        : (_isTr ? 'Anladım!' : 'Got It!'),
                    style: TextStyle(
                      color: cur.accent,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
