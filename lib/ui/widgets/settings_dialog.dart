import 'package:flutter/material.dart';

import '../../app/fullscreen_controller.dart';
import '../../app/game_settings.dart';
import '../../game/ui_theme.dart';

/// Parchment-styled settings panel opened from the main menu.
class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => const SettingsDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height - 48;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: Container(
        width: 620,
        constraints: BoxConstraints(maxHeight: maxHeight < 300 ? 300 : maxHeight),
        padding: const EdgeInsets.fromLTRB(38, 32, 38, 28),
        decoration: BoxDecoration(
          color: UiTheme.parchment,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: UiTheme.wood, width: 12),
          boxShadow: const [
            BoxShadow(color: Colors.black87, blurRadius: 30),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.settings_rounded, color: UiTheme.rust, size: 44),
                const SizedBox(width: 14),
                Text('SETTINGS',
                    style: UiTheme.display(size: 44, height: 1, letterSpacing: 3)),
              ],
            ),
            const SizedBox(height: 26),
            // Landscape phones are short, so let the toggles scroll instead of
            // overflowing once Fullscreen joins the list.
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ToggleRow(
                      icon: Icons.music_note_rounded,
                      label: 'Background music',
                      notifier: GameSettings.instance.musicEnabled,
                    ),
                    const SizedBox(height: 16),
                    _ToggleRow(
                      icon: Icons.graphic_eq_rounded,
                      label: 'Sound effects',
                      notifier: GameSettings.instance.sfxEnabled,
                    ),
                    if (FullscreenController.instance.isSupported) ...[
                      const SizedBox(height: 16),
                      _ToggleRow(
                        icon: Icons.fullscreen_rounded,
                        label: 'Fullscreen',
                        notifier: FullscreenController.instance.isFullscreen,
                        onChanged: FullscreenController.instance.setFullscreen,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Align(
              alignment: Alignment.centerRight,
              child: _CloseButton(onTap: () => Navigator.of(context).pop()),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.notifier,
    this.onChanged,
  });

  final IconData icon;
  final String label;
  final ValueNotifier<bool> notifier;

  /// When provided, the switch asks this callback to change the value instead
  /// of writing to [notifier] directly (used for platform actions).
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: UiTheme.parchmentDeep.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: UiTheme.wood.withValues(alpha: 0.55), width: 3),
      ),
      child: Row(
        children: [
          Icon(icon, color: UiTheme.inkSoft, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: UiTheme.text(size: 30, weight: FontWeight.w600)),
          ),
          ValueListenableBuilder<bool>(
            valueListenable: notifier,
            builder: (_, value, __) => Switch(
              value: value,
              activeThumbColor: UiTheme.parchment,
              activeTrackColor: UiTheme.rust,
              inactiveThumbColor: UiTheme.parchment,
              inactiveTrackColor: UiTheme.inkSoft.withValues(alpha: 0.45),
              onChanged: onChanged ?? (next) => notifier.value = next,
            ),
          ),
        ],
      ),
    );
  }
}

class _CloseButton extends StatefulWidget {
  const _CloseButton({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_CloseButton> createState() => _CloseButtonState();
}

class _CloseButtonState extends State<_CloseButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.94 : 1,
        duration: const Duration(milliseconds: 90),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
          decoration: BoxDecoration(
            color: UiTheme.wood,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: UiTheme.woodDark, width: 4),
          ),
          child: Text('Close',
              style: UiTheme.display(size: 34, color: Colors.white, height: 1)),
        ),
      ),
    );
  }
}
