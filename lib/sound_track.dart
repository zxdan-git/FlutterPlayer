import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:path/path.dart' as path;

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
