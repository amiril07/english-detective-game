import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../game/overlays/stage.dart';
import '../../game/ui_theme.dart';
import '../widgets/fullscreen_button.dart';
import '../widgets/settings_dialog.dart';

/// The title screen: a torn parchment with the Play / Settings / Exit plaques.
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key, required this.onPlay});

  /// Called when the player taps Play (goes to the level select).
  final VoidCallback onPlay;

  static const String _bg = 'assets/images/main menu ui/main menu.png';
  static const String _play = 'assets/images/main menu ui/play_trim.png';
  static const String _settings = 'assets/images/main menu ui/setting.png';
  static const String _exit = 'assets/images/main menu ui/exit.png';

  Future<void> _confirmExit(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 560,
          padding: const EdgeInsets.fromLTRB(34, 30, 34, 26),
          decoration: BoxDecoration(
            color: UiTheme.parchment,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: UiTheme.wood, width: 12),
            boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 30)],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('LEAVE THE CASE?',
                  style: UiTheme.display(size: 40, height: 1, letterSpacing: 2)),
              const SizedBox(height: 14),
              Text('Are you sure you want to exit Tag Quest?',
                  style: UiTheme.text(size: 28, weight: FontWeight.w600)),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _DialogButton(
                    label: 'Stay',
                    filled: false,
                    onTap: () => Navigator.of(dialogContext).pop(false),
                  ),
                  const SizedBox(width: 14),
                  _DialogButton(
                    label: 'Exit',
                    filled: true,
                    onTap: () => Navigator.of(dialogContext).pop(true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (leave != true) return;
    if (kIsWeb) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Close the browser tab to exit Tag Quest.')),
      );
      return;
    }
    await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(_bg, fit: BoxFit.cover),
        // A soft vignette keeps the parchment edges from glowing too brightly.
        const Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 1.1,
                  colors: [Color(0x00000000), Color(0x33000000)],
                  stops: [0.55, 1],
                ),
              ),
            ),
          ),
        ),
        Stage(
          children: [
            const Positioned(
              right: 44,
              top: 38,
              child: FullscreenButton(size: 64),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'TAG QUEST',
                    style: UiTheme.display(
                      size: 32,
                      color: UiTheme.rust,
                      letterSpacing: 12,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "THE DETECTIVE'S INTERROGATION",
                    textAlign: TextAlign.center,
                    style: UiTheme.display(
                      size: 66,
                      color: UiTheme.ink,
                      letterSpacing: 2,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(width: 460, height: 5, color: UiTheme.wood),
                  const SizedBox(height: 34),
                  _MenuButton(asset: _play, onTap: onPlay),
                  const SizedBox(height: 14),
                  _MenuButton(
                    asset: _settings,
                    onTap: () => SettingsDialog.show(context),
                  ),
                  const SizedBox(height: 14),
                  _MenuButton(
                    asset: _exit,
                    onTap: () => _confirmExit(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MenuButton extends StatefulWidget {
  const _MenuButton({required this.asset, required this.onTap});

  final String asset;
  final VoidCallback onTap;

  @override
  State<_MenuButton> createState() => _MenuButtonState();
}

class _MenuButtonState extends State<_MenuButton> {
  bool _down = false;

  void _setDown(bool value) {
    if (_down == value) return;
    setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setDown(true),
      onTapCancel: () => _setDown(false),
      onTapUp: (_) => _setDown(false),
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: _down ? 0.95 : 1,
          duration: const Duration(milliseconds: 90),
          child: Image.asset(
            widget.asset,
            width: 560,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
        decoration: BoxDecoration(
          color: filled ? UiTheme.wood : UiTheme.parchmentDeep,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: UiTheme.woodDark, width: 4),
        ),
        child: Text(
          label,
          style: UiTheme.display(
            size: 30,
            color: filled ? Colors.white : UiTheme.ink,
            height: 1,
          ),
        ),
      ),
    );
  }
}
