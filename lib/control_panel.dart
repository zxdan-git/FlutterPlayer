import 'package:material_ui/material_ui.dart';
import 'package:player/player_controller.dart';
import 'package:player/playlist_controller.dart';

class ControlPanel extends StatelessWidget {
  final PlayerController playerController;
  final VoidCallback? onNextTapped;
  final VoidCallback? onPreviousTapped;

  const ControlPanel({
    super.key,
    required this.playerController,
    this.onNextTapped,
    this.onPreviousTapped,
  });

  String _fmt(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  Widget _timeWidget(Duration d, TextAlign align) => SizedBox(
    width: 48,
    child: Text(
      _fmt(d),
      style: TextStyle(fontFeatures: [FontFeature.tabularFigures()]),
      textAlign: align,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: playerController,
      builder: (context, _) {
        final maxMs = playerController.duration.inMilliseconds.toDouble();
        final posMs = playerController.position.inMilliseconds.toDouble().clamp(
          0.0,
          maxMs > 0.0 ? maxMs : 0.0,
        );
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  _timeWidget(playerController.position, TextAlign.right),
                  Expanded(
                    child: Slider(
                      max: maxMs > 0 ? maxMs : 1,
                      value: posMs,
                      onChanged: (v) => playerController.seek(
                        Duration(milliseconds: v.round()),
                      ),
                    ),
                  ),
                  _timeWidget(playerController.duration, TextAlign.left),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: IconButton(
                      onPressed: () {},
                      icon: Icon(Icons.shuffle_rounded),
                    ),
                  ),
                  IconButton(
                    onPressed: onPreviousTapped,
                    icon: Icon(Icons.skip_previous),
                  ),
                  IconButton(
                    onPressed: playerController.togglePlayPause,
                    icon: Icon(
                      playerController.playing
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                    ),
                    iconSize: 48,
                  ),
                  IconButton(
                    onPressed: onNextTapped,
                    icon: Icon(Icons.skip_next),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          playerController.volume == 0
                              ? Icons.volume_off
                              : Icons.volume_up,
                        ),
                        Flexible(
                          child: SizedBox(
                            width: 140,
                            child: Slider(
                              value: playerController.volume,
                              onChanged: playerController.setVolume,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
