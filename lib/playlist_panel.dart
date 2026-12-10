import 'package:material_ui/material_ui.dart';

import 'playlist_controller.dart';

class PlayListPanel extends StatelessWidget {
  final PlaylistController controller;
  final void Function(int index) onSoundTrackTapped;
  const PlayListPanel({
    super.key,
    required this.controller,
    required this.onSoundTrackTapped,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: controller.loading ? null : controller.importFolder,
                icon: const Icon(Icons.folder_open),
                label: const Text('Import folder'),
              ),
            ),
          ),
          if (controller.loading) const LinearProgressIndicator(),
          Expanded(
            child: controller.soundTracks.isEmpty
                ? const Center(child: Text("No music yet"))
                : ListView.builder(
                    itemCount: controller.soundTracks.length,
                    itemBuilder: (context, i) {
                      final soundTrack = controller.soundTracks[i];
                      return ListTile(
                        leading: const Icon(Icons.music_note),
                        title: Text(
                          soundTrack.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: i == controller.currentSelectionIndex,
                        onTap: () => onSoundTrackTapped(i),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
