import 'package:flutter/foundation.dart';
import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:material_ui/material_ui.dart';
import 'package:player/player_controller.dart';
import 'package:player/sound_track.dart';
import 'package:window_manager/window_manager.dart';

import 'dart:io';

import 'control_panel.dart';
import 'playlist_controller.dart';
import 'playlist_panel.dart';
import 'visal_area.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux)) {
    final window = WindowManager.instance.getCurrent();

    if (window != null) {
      window.minimumSize = const Size(720, 480).toNative();
      window.setSize(const Size(1000, 680).toNative(), false);
      window.center();
      window.show();
    }
  }

  await SoLoud.instance.init();
  runApp(PlayerApp());
}

class PlayerApp extends StatelessWidget {
  const PlayerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: const PlayerPage());
  }
}

class PlayerPage extends StatefulWidget {
  const PlayerPage({super.key});
  @override
  State<PlayerPage> createState() => _PlayerPageState();
}

class _PlayerPageState extends State<PlayerPage> {
  late final playlistController = PlaylistController(onImport: onMusicImported);
  late final playerController = PlayerController(onSoundTrackEnd: _playNext);

  void onMusicImported() {
    final soundTrack = playlistController.currentSelection;
    if (soundTrack != null) playerController.load(soundTrack);
  }

  void _playIndex(int i) {
    final soundTrack = playlistController.select(i);
    if (soundTrack != null) playerController.play(soundTrack);
  }

  void _playNext() {
    final soundTrack = playlistController.next();
    if (soundTrack != null) playerController.play(soundTrack);
  }

  void _playPrevious() {
    if (playerController.position > const Duration(seconds: 3)) {
      playerController.seek(Duration.zero);
      return;
    }
    final soundTrack = playlistController.previous();
    if (soundTrack != null) playerController.play(soundTrack);
  }

  @override
  void dispose() {
    playlistController.dispose();
    playerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SizedBox(
            width: 280,
            child: PlayListPanel(
              controller: playlistController,
              onSoundTrackTapped: _playIndex,
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: VisualArea(playlistController: playlistController),
                ),
                const Divider(height: 1),
                SizedBox(
                  height: 120,
                  child: ControlPanel(
                    playerController: playerController,
                    onNextTapped: _playNext,
                    onPreviousTapped: _playPrevious,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
