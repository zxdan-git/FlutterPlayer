import 'package:material_ui/material_ui.dart';

class ControlPanel extends StatelessWidget {
  const ControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(onPressed: () {}, icon: Icon(Icons.shuffle_rounded)),
        IconButton(onPressed: () {}, icon: Icon(Icons.skip_previous)),
        IconButton(
          onPressed: () {},
          icon: Icon(Icons.play_circle_fill),
          iconSize: 48,
        ),
        IconButton(onPressed: () {}, icon: Icon(Icons.skip_next)),
        const SizedBox(width: 24),
        const Icon(Icons.volume_up),
        SizedBox(width: 150, child: Slider(value: 0.7, onChanged: (v) {})),
      ],
    );
  }
}
