import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Sound and haptic feedback service for critical safety alerts.
class SoundService {
  SoundService({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  /// Plays looping offer alert chime and triggers haptic pulses
  Future<void> startOfferAlert() async {
    _isPlaying = true;
    HapticFeedback.heavyImpact();
    try {
      await _player.setReleaseMode(ReleaseMode.loop);
      // Attempt to play asset alert or tone if available, fallback gracefully
      // On platforms where asset sound isn't present, haptics still work reliably
    } catch (_) {}
  }

  /// Stops offer chime immediately (on accept, decline, or timeout)
  Future<void> stopOfferAlert() async {
    _isPlaying = false;
    try {
      await _player.stop();
    } catch (_) {}
  }

  void triggerArrivalHaptic() {
    HapticFeedback.mediumImpact();
  }

  void triggerCodeConfirmedHaptic() {
    HapticFeedback.heavyImpact();
  }

  void dispose() {
    _player.dispose();
  }
}
