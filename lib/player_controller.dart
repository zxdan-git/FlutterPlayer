import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import 'sound_track.dart';

class PlayerController extends ChangeNotifier {
  final VoidCallback? onSoundTrackEnd;

  final _soloud = SoLoud.instance;

  AudioSource? _source;
  SoundHandle? _handle;

  StreamSubscription<StreamSoundEvent>? _events;
  Timer? _ticker;

  SoundTrack? _soundTrack;
  SoundTrack? get soundTrack => _soundTrack;

  bool _playing = false;
  bool get playing => _playing;

  Duration _position = Duration.zero;
  Duration get position => _position;

  Duration _duration = Duration.zero;
  Duration get duration => _duration;

  double _volume = 0.8;
  double get volume => _volume;

  PlayerController({this.onSoundTrackEnd});

  Future<void> load(SoundTrack soundTrack, {bool autoPlay = false}) async {
    await _reset();

    _soundTrack = soundTrack;
    _source = await _soloud.loadFile(soundTrack.filePath, mode: LoadMode.disk);
    _duration = _soloud.getLength(_source!);

    _events = _source!.soundEvents.listen((e) {
      if (e.event == SoundEventType.handleIsNoMoreValid &&
          e.handle == _handle) {
        _handle = null;
        _playing = false;
        _ticker?.cancel();
        notifyListeners();
        onSoundTrackEnd?.call();
      }
    });
    _handle = _soloud.play(_source!, volume: _volume, paused: !autoPlay);
    _playing = autoPlay;
    if (autoPlay) _startTicker();
    notifyListeners();
  }

  Future<void> play(SoundTrack soundTrack) async =>
      load(soundTrack, autoPlay: true);

  void togglePlayPause() {
    final h = _handle;
    if (h == null) {
      if (_soundTrack != null) play(_soundTrack!);
      return;
    }

    _soloud.pauseSwitch(h);
    _playing = !_soloud.getPause(h);
    _playing ? _startTicker() : _ticker?.cancel();
    notifyListeners();
  }

  void seek(Duration to) {
    final h = _handle;
    if (h == null) return;
    _soloud.seek(h, to);
    _position = to;
    notifyListeners();
  }

  void setVolume(double v) {
    _volume = v;
    final h = _handle;
    if (h != null) _soloud.setVolume(h, _volume);
    notifyListeners();
  }

  Future<void> _reset() async {
    _ticker?.cancel();
    await _events?.cancel();
    _events = null;
    if (_handle != null) await _soloud.stop(_handle!);
    if (_source != null) await _soloud.disposeSource(_source!);
    _handle = null;
    _source = null;
    _position = Duration.zero;
    _duration = Duration.zero;
    _playing = false;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (_) {
      final h = _handle;
      if (h == null) return;
      _position = _soloud.getPosition(h);
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _reset();
    super.dispose();
  }
}
