import 'dart:io';
import 'dart:isolate';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:path/path.dart' as path;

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

class SoundTrack {
  final String filePath;
  final String title;
  final String? artist;
  final String? alum;
  final Duration? duration;

  SoundTrack(
    this.filePath, {
    required this.title,
    this.artist,
    this.alum,
    this.duration,
  });

  factory SoundTrack.fromFile(String filePath) {
    final defaultTitle = path.basenameWithoutExtension(filePath);
    try {
      final metaData = readMetadata(File(filePath), getImage: false);
      return SoundTrack(
        filePath,
        title: (metaData.title?.trim().isNotEmpty ?? false)
            ? metaData.title!
            : defaultTitle,
        artist: metaData.artist,
        alum: metaData.album,
        duration: metaData.duration,
      );
    } catch (_) {
      return SoundTrack(filePath, title: defaultTitle);
    }
  }
}

class PlaylistController extends ChangeNotifier {
  final List<SoundTrack> _soundTracks = [];
  List<SoundTrack> get soundTracks => List.unmodifiable(_soundTracks);

  int? _currentSelectionIndex;
  int? get currentSelectionIndex => _currentSelectionIndex;

  SoundTrack? get currentSelection => _currentSelectionIndex == null
      ? null
      : _soundTracks[_currentSelectionIndex!];

  bool _loading = false;
  bool get loading => _loading;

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
      _currentSelectionIndex = _soundTracks.isEmpty ? null : 0;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void select(int index) {
    _currentSelectionIndex = index;
    notifyListeners();
  }
}
