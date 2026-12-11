import 'package:flutter/material.dart';

/// Lays overlay children out on a fixed 1920x1080 canvas and scales it to
/// fit the screen - the exact same letterboxing the Flame
/// `CameraComponent.withFixedResolution` viewport does, so overlays always
/// line up with the world.
class Stage extends StatelessWidget {
  const Stage({super.key, required this.children});

  final List<Widget> children;

  static const double width = 1920;
  static const double height = 1080;

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(clipBehavior: Clip.none, children: children),
        ),
      ),
    );
  }
}
