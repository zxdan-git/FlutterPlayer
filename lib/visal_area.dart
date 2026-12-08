import 'package:material_ui/material_ui.dart';
import 'package:player/playlist_controller.dart';

class VisualArea extends StatelessWidget {
  final PlaylistController playlistController;
  const VisualArea({super.key, required this.playlistController});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: Container(color: Colors.grey)),
        Positioned(
          left: 12,
          bottom: 12,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
            ),
            child: ListenableBuilder(
              listenable: playlistController,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (playlistController.currentSelection != null)
                    Text(
                      playlistController.currentSelection!.title,
                      style: TextStyle(color: Colors.black, fontSize: 28),
                    ),
                  if (playlistController.currentSelection != null &&
                      playlistController.currentSelection!.artist != null)
                    Text(
                      'Artist: ${playlistController.currentSelection!.artist}',
                      style: TextStyle(color: Colors.black, fontSize: 16),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
