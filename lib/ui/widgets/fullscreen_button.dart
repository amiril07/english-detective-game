import 'package:flutter/material.dart';

import '../../app/fullscreen_controller.dart';
import '../../game/ui_theme.dart';

/// Round fullscreen toggle that matches the HUD/menu button styling.
class FullscreenButton extends StatelessWidget {
  const FullscreenButton({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    final controller = FullscreenController.instance;
    if (!controller.isSupported) return const SizedBox.shrink();

    return ValueListenableBuilder<bool>(
      valueListenable: controller.isFullscreen,
      builder: (context, isFullscreen, _) {
        final label = isFullscreen ? 'Exit fullscreen' : 'Fullscreen';
        return Tooltip(
          message: label,
          child: Semantics(
            button: true,
            label: label,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: controller.toggle,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xCC1A0E08),
                    border: Border.all(color: UiTheme.parchment, width: 3),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black45,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    isFullscreen
                        ? Icons.fullscreen_exit_rounded
                        : Icons.fullscreen_rounded,
                    color: UiTheme.parchment,
                    size: size * 0.58,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
