import 'package:audioplayers/audioplayers.dart';

/// Built-in 100% offline focus soundscapes bundled in `assets/audio/`.
enum FocusSoundTrack { none, rain, whiteNoise, brownNoise }

/// Plays local looping ambient focus audio and gentle completion chimes without network calls.
class FocusAudioService {
  FocusAudioService({this.disabled = false});

  final bool disabled;
  AudioPlayer? _ambientPlayer;
  AudioPlayer? _chimePlayer;

  FocusSoundTrack _currentTrack = FocusSoundTrack.none;
  double _volume = 0.55;
  bool _isPlaying = false;

  FocusSoundTrack get currentTrack => _currentTrack;
  double get volume => _volume;
  bool get isPlaying => _isPlaying;

  Future<void> setTrack(FocusSoundTrack track, {required bool playNow}) async {
    _currentTrack = track;
    if (disabled) {
      _isPlaying = playNow && track != FocusSoundTrack.none;
      return;
    }

    if (track == FocusSoundTrack.none) {
      await pauseAmbient();
      return;
    }

    try {
      _ambientPlayer ??= AudioPlayer();
      await _ambientPlayer!.setReleaseMode(ReleaseMode.loop);
      await _ambientPlayer!.setVolume(_volume);
      final assetPath = switch (track) {
        FocusSoundTrack.none => '',
        FocusSoundTrack.rain => 'audio/rain.wav',
        FocusSoundTrack.whiteNoise => 'audio/white_noise.wav',
        FocusSoundTrack.brownNoise => 'audio/brown_noise.wav',
      };
      if (playNow) {
        await _ambientPlayer!.play(AssetSource(assetPath));
        _isPlaying = true;
      } else {
        await _ambientPlayer!.setSourceAsset(assetPath);
        _isPlaying = false;
      }
    } catch (_) {
      // Gracefully keep UI responsive on platforms/tests without audio hardware.
      _isPlaying = false;
    }
  }

  Future<void> resumeIfSelected() async {
    if (_currentTrack == FocusSoundTrack.none) return;
    await setTrack(_currentTrack, playNow: true);
  }

  Future<void> pauseAmbient() async {
    _isPlaying = false;
    if (disabled || _ambientPlayer == null) return;
    try {
      await _ambientPlayer!.pause();
    } catch (_) {}
  }

  Future<void> setVolume(double value) async {
    _volume = value.clamp(0.0, 1.0);
    if (disabled || _ambientPlayer == null) return;
    try {
      await _ambientPlayer!.setVolume(_volume);
    } catch (_) {}
  }

  Future<void> playCompletionChime() async {
    if (disabled) return;
    try {
      _chimePlayer ??= AudioPlayer();
      await _chimePlayer!.setReleaseMode(ReleaseMode.stop);
      await _chimePlayer!.setVolume((_volume + 0.25).clamp(0.35, 1.0));
      await _chimePlayer!.play(AssetSource('audio/bell.wav'));
    } catch (_) {}
  }

  Future<void> dispose() async {
    try {
      await _ambientPlayer?.dispose();
      await _chimePlayer?.dispose();
    } catch (_) {}
  }
}
