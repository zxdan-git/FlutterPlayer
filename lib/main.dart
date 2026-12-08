import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'dart:io';

import 'control_panel.dart';
import 'playlist_controller.dart';
import 'playlist_panel.dart';
import 'visal_area.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux)) {
    final window = WindowManager.instance.getCurrent();

    if (window != null) {
      window.minimumSize = const Size(640, 480).toNative();
      window.setSize(const Size(1000, 680).toNative(), false);
      window.center();
      window.show();
    }
  }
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
  State<PlayerPage> createState() => PlayerPageState();
}

class PlayerPageState extends State<PlayerPage> {
  final playlistController = PlaylistController();

  @override
  void dispose() {
    playlistController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          SizedBox(
            width: 280,
            child: PlayListPanel(controller: playlistController),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: VisualArea(playlistController: playlistController),
                ),
                const Divider(height: 1),
                const SizedBox(height: 96, child: ControlPanel()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
