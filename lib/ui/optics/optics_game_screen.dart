/// PRISM FORGE 2.0 — Real-Time RGB Optical Laser & Mirror Routing Puzzle Screen.
///
/// Completely original gameplay built from scratch:
/// - Tap mirrors & half-silvered beam splitters to rotate 90° and route live RGB lasers
/// - True additive light mixing (R+G=Yellow, R+B=Magenta, G+B=Cyan, R+G+B=White)
/// - 40 handcrafted chambers across 4 Realms + Daily Optical Challenge
/// - Native iPad Two-Column Optical Atelier layout + One-Handed iPhone layout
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
import '../../services/achievements_service.dart';
import '../../services/ad_service.dart';
import '../../storage/prism_storage.dart';
import '../widgets/prism_juicy_button.dart';
import '../widgets/prism_launch_splash.dart';
import 'optics_board_painter.dart';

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
    with SingleTickerProviderStateMixin {
  late final AnimationController _ticker;
  late OpticsEngine _engine;
  PrismSaveData _save = const PrismSaveData();
  bool _showSplash = true;
  bool _isDailyMode = false;
  OpticalHint? _activeHint;
  (int, int)? _lastTapped;

  AppLocale get _locale => _save.locale;
  bool get _isTr => _locale == AppLocale.tr;
  int get _totalStars =>
      _save.questStarsByStage.values.fold<int>(0, (sum, v) => sum + v);

  @override
  void initState() {
    super.initState();
    _showSplash = !widget.skipSplashForTest;
    _engine = OpticsEngine(
      chamber: OpticalChamberCatalog.byId(widget.initialChamberId),
    );
    _ticker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
      value: 0.25,
    );
    unawaited(_bootstrap());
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
          OpticalChamberCatalog.chambers40.length,
        );
        _engine.loadChamber(OpticalChamberCatalog.byId(safeId));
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
    widget.adService.dispose();
    super.dispose();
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

  void _loadChamber(OpticalChamberSpec spec, {bool daily = false}) {
    setState(() {
      _isDailyMode = daily;
      _activeHint = null;
      _lastTapped = null;
      _engine.loadChamber(spec);
    });
    if (!daily) {
      unawaited(_persistSave(_save.copyWith(currentQuestStage: spec.id)));
    }
  }

  void _handleBoardTap(TapUpDetails details, Size boardWidgetSize) {
    if (_engine.isSolved) return;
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

    final rotated = _engine.tapTile(gx, gy);
    if (!rotated) return;

    if (_save.hapticsEnabled) {
      unawaited(HapticFeedback.lightImpact());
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
        unawaited(HapticFeedback.mediumImpact());
      }
      _recordChamberVictory();
    } else {
      widget.audio.playCue(PrismSoundCue.rotate);
    }
  }

  void _recordChamberVictory() {
    final stars = _engine.computeStars();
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
    if (_isDailyMode) {
      _loadChamber(OpticalChamberCatalog.byId(1), daily: false);
      return;
    }
    final nextId = _engine.chamber.id < OpticalChamberCatalog.chambers40.length
        ? _engine.chamber.id + 1
        : 1;
    _loadChamber(OpticalChamberCatalog.byId(nextId), daily: false);
  }

  void _handleHint() {
    final next = _engine.nextHint();
    if (next == null) return;
    widget.audio.playCue(PrismSoundCue.pickup);
    setState(() => _activeHint = next);
  }

  void _handleUndo() {
    if (_engine.undo()) {
      widget.audio.playCue(PrismSoundCue.pickup);
      setState(() => _activeHint = null);
    }
  }

  void _handleReset() {
    widget.audio.playCue(PrismSoundCue.pickup);
    setState(() {
      _activeHint = null;
      _engine.reset();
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

    return Scaffold(
      key: const ValueKey<String>('optics_game_scaffold'),
      backgroundColor: const Color(0xFF070D1F),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFF070D1F),
              Color(0xFF0F1B3D),
              Color(0xFF091229),
            ],
          ),
        ),
        child: SafeArea(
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
      ),
    );
  }

  Widget _buildWideStudioLayout() {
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
                      color: const Color(0xFF0D1730).withValues(alpha: 0.72),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.30),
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
                        const SizedBox(height: 12),
                        _buildTelemetryRow(),
                        const SizedBox(height: 12),
                        _buildRgbLegendCard(),
                        const SizedBox(height: 12),
                        _buildActionControls(),
                        const SizedBox(height: 12),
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
          const SizedBox(height: 8),
          _buildChamberHeaderCard(),
          const SizedBox(height: 8),
          _buildTelemetryRow(),
          const SizedBox(height: 8),
          Expanded(child: _buildBoardArea()),
          const SizedBox(height: 8),
          _buildRgbLegendCard(compact: true),
          const SizedBox(height: 8),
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
    return Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFF06B6D4), Color(0xFF7C3AED)],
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
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.6,
                ),
              ),
              Text(
                _isTr
                    ? 'Gerçek Zamanlı Optik Lazer Atölyesi'
                    : 'Real-Time Optical Laser Atelier',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        PrismJuicyButton(
          key: const ValueKey<String>('chambers_button'),
          style: PrismJuiceStyle.lagoon,
          height: 32,
          borderRadius: 10,
          lipHeight: 2.4,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          reducedMotion: _save.reducedMotion,
          onTap: _openChamberPicker,
          child: Text(
            _isTr ? '40 Oda' : '40 Labs',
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
    final realm = OpticalChamberCatalog.realms[c.realmIndex];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF111C3A),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF38BDF8).withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _isDailyMode
                      ? (_isTr ? 'GÜNLÜK OPTİK DEVRE' : 'DAILY OPTICAL CIRCUIT')
                      : '${_isTr ? realm.nameTr : realm.nameEn} • #${c.id}/40',
                  style: const TextStyle(
                    color: Color(0xFF38BDF8),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isTr ? c.titleTr : c.titleEn,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _isTr ? c.subtitleTr : c.subtitleEn,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            key: const ValueKey<String>('how_to_play_button'),
            onTap: _openHowToPlay,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(
                Icons.help_outline_rounded,
                color: Color(0xFF7DD3FC),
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
    return Row(
      children: <Widget>[
        _telemetryPill(
          label: _isTr ? 'Kristal Hedef' : 'Receivers Lit',
          value: '${tr.litReceiverCount} / ${tr.totalReceiverCount}',
          accent: tr.allReceiversSolved
              ? const Color(0xFF22E58B)
              : const Color(0xFF22E8FF),
        ),
        const SizedBox(width: 8),
        _telemetryPill(
          label: _isTr ? 'Hamle / Hedef' : 'Moves / Par',
          value: '${_engine.moves} / ${_engine.chamber.parMoves}',
          accent: const Color(0xFFFFE047),
        ),
        const SizedBox(width: 8),
        _telemetryPill(
          label: _isTr ? 'Toplam Yıldız' : 'Total Stars',
          value: '$_totalStars / 120',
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
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF111C3A),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: 0.32)),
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
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: TextStyle(
                  color: accent,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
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
                    animation: _ticker,
                    builder: (context, _) => CustomPaint(
                      size: boardSize,
                      painter: OpticsBoardPainter(
                        engine: _engine,
                        phase: _save.reducedMotion ? 0.25 : _ticker.value,
                        reducedMotion: _save.reducedMotion,
                        hint: _activeHint,
                        lastTappedCell: _lastTapped,
                      ),
                    ),
                  ),
                ),
                if (_engine.isSolved) _buildVictoryOverlay(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVictoryOverlay() {
    final stars = _engine.computeStars();
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xCC070D1F),
          borderRadius: BorderRadius.circular(20),
        ),
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF111C3A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF22E58B), width: 2.0),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (var i = 0; i < 3; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          i < stars
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          color: const Color(0xFFFFE047),
                          size: 32,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _isTr ? 'OPTİK DEVRE KİLİTLENDİ!' : 'OPTICAL CIRCUIT LOCKED!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF22E58B),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _isTr
                      ? '${_engine.moves} hamlede tamamlandı (Hedef: ${_engine.chamber.parMoves})'
                      : 'Solved in ${_engine.moves} moves (Par: ${_engine.chamber.parMoves})',
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                PrismJuicyButton(
                  key: const ValueKey<String>('next_chamber_button'),
                  style: PrismJuiceStyle.mint,
                  height: 44,
                  borderRadius: 13,
                  lipHeight: 3.5,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  reducedMotion: _save.reducedMotion,
                  onTap: _handleNextChamber,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const Icon(Icons.arrow_forward_rounded, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        _isTr ? 'SONRAKİ ODA' : 'NEXT CHAMBER',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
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
        vertical: compact ? 6 : 10,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF111C3A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF7C3AED).withValues(alpha: 0.35),
        ),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 6,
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
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 10.5,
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
            height: 40,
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
                mainAxisAlignment: MainAxisAlignment.center,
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
        const SizedBox(width: 8),
        Expanded(
          child: PrismJuicyButton(
            key: const ValueKey<String>('hint_button'),
            style: PrismJuiceStyle.gold,
            height: 40,
            borderRadius: 12,
            lipHeight: 2.8,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            reducedMotion: _save.reducedMotion,
            onTap: _handleHint,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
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
        const SizedBox(width: 8),
        Expanded(
          child: PrismJuicyButton(
            key: const ValueKey<String>('reset_button'),
            style: PrismJuiceStyle.coral,
            height: 40,
            borderRadius: 12,
            lipHeight: 2.8,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            reducedMotion: _save.reducedMotion,
            onTap: _handleReset,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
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
              daily: true,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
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
            onTap: _openChamberPicker,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const Icon(Icons.grid_view_rounded, size: 14),
                  const SizedBox(width: 5),
                  Text(
                    _isTr ? 'Tüm Odalar' : 'All Chambers',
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
        ? 'PRISM FORGE • Optik Lazer Atölyesi'
        : 'PRISM FORGE • Optical Laser Atelier';
    return LayoutBuilder(
      builder: (context, constraints) => AnimatedBuilder(
        animation: widget.adService.statusListenable,
        builder: (context, _) => Center(
          child: widget.adService.buildBannerWidget(
            maxWidth: constraints.maxWidth,
            surfaceColor: const Color(0xFF111C3A),
            borderColor: const Color(0xFF38BDF8).withValues(alpha: 0.22),
            textColor: const Color(0xFF94A3B8),
            fallbackLabel: fallbackLabel,
          ),
        ),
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
          initialChildSize: 0.78,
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
                              ? 'Optik Odalar (4 Diyar • 40 Devre)'
                              : 'Optical Chambers (4 Realms • 40 Circuits)',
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
                        final items = OpticalChamberCatalog.chambers40
                            .where((c) => c.realmIndex == realmIdx)
                            .toList();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '${realmIdx + 1}. ${_isTr ? realm.nameTr : realm.nameEn}',
                                style: const TextStyle(
                                  color: Color(0xFF38BDF8),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: items.map((spec) {
                                  final stars =
                                      _save.questStarsByStage[spec.id] ?? 0;
                                  final isCurrent =
                                      !_isDailyMode &&
                                      _engine.chamber.id == spec.id;
                                  return InkWell(
                                    key: ValueKey<String>(
                                      'chamber_tile_${spec.id}',
                                    ),
                                    onTap: () {
                                      Navigator.of(ctx).pop();
                                      _loadChamber(spec, daily: false);
                                    },
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      width: 82,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isCurrent
                                            ? const Color(0xFF1D4ED8)
                                            : const Color(0xFF162447),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: isCurrent
                                              ? const Color(0xFF38BDF8)
                                              : Colors.white24,
                                        ),
                                      ),
                                      child: Column(
                                        children: <Widget>[
                                          Text(
                                            '#${spec.id}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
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
                                                  size: 12,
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
    unawaited(
      showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0F1B3D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0xFF38BDF8)),
        ),
        title: Text(
          _isTr ? 'Optik Lazer Rehberi' : 'Optical Laser Guide',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _guideRow(
              Icons.flip_rounded,
              _isTr
                  ? 'Aynalara dokunarak 90° döndür ve lazer ışınını yönlendir.'
                  : 'Tap any Mirror to rotate it 90° and bounce the laser beam.',
            ),
            const SizedBox(height: 8),
            _guideRow(
              Icons.call_split_rounded,
              _isTr
                  ? 'Işın Bölücüler ışığı hem düz geçirir hem 90° yansıtır.'
                  : 'Beam Splitters transmit straight AND reflect 90° at once.',
            ),
            const SizedBox(height: 8),
            _guideRow(
              Icons.palette_rounded,
              _isTr
                  ? 'RGB Karışım: Kırmızı + Yeşil = Sarı, Kırmızı + Mavi = Eflatun, Yeşil + Mavi = Camgöbeği, Üçü = Beyaz!'
                  : 'RGB Mixing: R+G=Yellow, R+B=Magenta, G+B=Cyan, R+G+B=White!',
            ),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              _isTr ? 'Anladım' : 'Got It',
              style: const TextStyle(
                color: Color(0xFF38BDF8),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _guideRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: const Color(0xFF38BDF8), size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 12.5),
          ),
        ),
      ],
    );
  }
}
