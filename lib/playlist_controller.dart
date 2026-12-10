import 'dart:io';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;

import 'sound_track.dart';

const _audioExts = {'.mp3', '.wav', '.flac', '.ogg', '.m4a', '.aac'};

List<SoundTrack> _scanFolder(Uri dir) {
  final soundTracks =
      Directory.fromUri(dir)
          .listSync(recursive: true, followLinks: false)
          .whereType<File>()
          .where(
            (entity) =>
                _audioExts.contains(path.extension(entity.path).toLowerCase()),
          )
          .map((entity) => SoundTrack.fromFile(entity.path))
          .toList()
        ..sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
  return soundTracks;
}

class PlaylistController extends ChangeNotifier {
  final VoidCallback onImport;

  final List<SoundTrack> _soundTracks = [];
  List<SoundTrack> get soundTracks => List.unmodifiable(_soundTracks);

  int _currentSelectionIndex = -1;
  int? get currentSelectionIndex =>
      _currentSelectionIndex < 0 ? null : _currentSelectionIndex;

  SoundTrack? get currentSelection =>
      _currentSelectionIndex < 0 ? null : _soundTracks[_currentSelectionIndex!];

  bool _loading = false;
  bool get loading => _loading;

  PlaylistController({required this.onImport});

  Future<void> importFolder() async {
    final dir = await FilePicker.pickDirectory(
      dialogTitle: 'Select a music folder',
    );
    if (dir == null) return;

    _loading = true;
    notifyListeners();

    try {
      final foundTracks = await Isolate.run(() => _scanFolder(dir));
      _soundTracks
        ..clear()
        ..addAll(foundTracks);
      _currentSelectionIndex = _soundTracks.isEmpty ? -1 : 0;
    } finally {
      _loading = false;
      onImport();
      notifyListeners();
    }
  }

  SoundTrack? select(int index) {
    if (index < 0 || index >= _soundTracks.length) return null;
    _currentSelectionIndex = index;
    notifyListeners();
    return _soundTracks[index];
  }

  SoundTrack? next() => _soundTracks.isEmpty
      ? null
      : select((_currentSelectionIndex + 1) % _soundTracks.length);

  SoundTrack? previous() => _soundTracks.isEmpty
      ? null
      : select(
          (_soundTracks.length + _currentSelectionIndex - 1) %
              _soundTracks.length,
        );
}
