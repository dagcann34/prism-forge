/// Offline audio + tactile HapticFeedback coordinator for PRISM FORGE.
///
/// Hardened for 60fps stutter-free mobile gameplay:
/// - Caches both static cues and dynamic clear-chord PCM buffers (bounded LRU)
/// - Guards all haptic & platform channel calls against hardware/OS exceptions
library;

import 'dart:async';

import 'package:flutter/services.dart';

import 'prism_synth.dart';

class PrismAudio {
  PrismAudio({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.prismforge/audio');

  static const int _maxChordCache = 36;

  final MethodChannel _channel;
  final Map<PrismSoundCue, Uint8List> _cueCache = <PrismSoundCue, Uint8List>{};
  final Map<int, Uint8List> _chordCache = <int, Uint8List>{};

  bool soundEnabled = true;
  bool hapticsEnabled = true;

  /// Pre-synthesizes common tap cues off the critical drag path.
  void prewarmCoreCues() {
    if (!soundEnabled) return;
    for (final cue in const <PrismSoundCue>[
      PrismSoundCue.pickup,
      PrismSoundCue.place,
      PrismSoundCue.rotate,
      PrismSoundCue.hold,
    ]) {
      _cueCache.putIfAbsent(cue, () => PrismSynth.synthesizeCue(cue));
    }
  }

  Future<void> _safeHaptic(Future<void> Function() action) async {
    if (!hapticsEnabled) return;
    try {
      await action();
    } catch (_) {
      // Ignore devices without a vibration motor or restricted haptics.
    }
  }

  void playCue(PrismSoundCue cue) {
    if (hapticsEnabled) {
      switch (cue) {
        case PrismSoundCue.pickup:
        case PrismSoundCue.rotate:
        case PrismSoundCue.hold:
          unawaited(_safeHaptic(HapticFeedback.selectionClick));
        case PrismSoundCue.place:
        case PrismSoundCue.frostCrack:
          unawaited(_safeHaptic(HapticFeedback.lightImpact));
        case PrismSoundCue.lockBreak:
        case PrismSoundCue.prismBlast:
        case PrismSoundCue.prismTempered:
        case PrismSoundCue.feverStart:
        case PrismSoundCue.achievementUnlock:
        case PrismSoundCue.nova:
        case PrismSoundCue.stageClear:
        case PrismSoundCue.allClear:
          unawaited(_safeHaptic(HapticFeedback.heavyImpact));
        case PrismSoundCue.fail:
          unawaited(_safeHaptic(HapticFeedback.vibrate));
      }
    }
    if (!soundEnabled) return;
    final pcm = _cueCache.putIfAbsent(cue, () => PrismSynth.synthesizeCue(cue));
    unawaited(_dispatchPcm(pcm));
  }

  void playClearChord({
    required int streak,
    required int lines,
    required bool resonance,
  }) {
    if (hapticsEnabled) {
      unawaited(
        _safeHaptic(
          (lines >= 2 || resonance)
              ? HapticFeedback.heavyImpact
              : HapticFeedback.mediumImpact,
        ),
      );
    }
    if (!soundEnabled) return;
    final s = streak.clamp(1, 10);
    final l = lines.clamp(1, 6);
    final key = (s << 4) | (l << 1) | (resonance ? 1 : 0);
    var pcm = _chordCache[key];
    if (pcm == null) {
      if (_chordCache.length >= _maxChordCache) {
        _chordCache.remove(_chordCache.keys.first);
      }
      pcm = PrismSynth.synthesizeClearChord(
        streak: s,
        lines: l,
        resonance: resonance,
      );
      _chordCache[key] = pcm;
    }
    unawaited(_dispatchPcm(pcm));
  }

  Future<void> _dispatchPcm(Uint8List pcmBytes) async {
    try {
      await _channel.invokeMethod<void>('playPcm', <String, Object>{
        'pcm': pcmBytes,
        'sampleRate': PrismSynth.sampleRate,
      });
    } on MissingPluginException {
      // Safe no-op in widget tests or headless environments.
    } on PlatformException {
      // Never interrupt gameplay if hardware audio is unavailable.
    } catch (_) {
      // Defensive catch-all so audio never interrupts a move.
    }
  }
}
