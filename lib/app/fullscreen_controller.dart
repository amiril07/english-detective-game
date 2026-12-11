import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'fullscreen_platform_stub.dart'
    if (dart.library.js_interop) 'fullscreen_platform_web.dart' as platform;

/// Drives fullscreen presentation on every target.
///
/// On the web it uses the browser Fullscreen API, so the page fills the whole
/// monitor. On Android and desktop it falls back to hiding the system bars
/// with [SystemUiMode.immersiveSticky].
class FullscreenController {
  FullscreenController._();

  static final FullscreenController instance = FullscreenController._();

  /// Whether the current platform can actually go fullscreen.
  bool get isSupported => platform.fullscreenSupported || !kIsWeb;

  /// Notifies listeners whenever the fullscreen state changes, including when
  /// the player leaves fullscreen with the Escape key.
  final ValueNotifier<bool> isFullscreen = ValueNotifier<bool>(false);

  bool _initialized = false;

  /// Call once during startup, after the Flutter binding is initialized.
  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    platform.register(_onPlatformChanged);

    if (platform.fullscreenSupported) {
      isFullscreen.value = platform.isFullscreen;
      return;
    }

    // Native targets launch edge-to-edge; keep the starting state in sync.
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    isFullscreen.value = true;
  }

  Future<void> toggle() => setFullscreen(!isFullscreen.value);

  Future<void> setFullscreen(bool value) async {
    if (platform.fullscreenSupported) {
      await (value ? platform.enterFullscreen() : platform.exitFullscreen());
      isFullscreen.value = platform.isFullscreen;
      return;
    }

    await SystemChrome.setEnabledSystemUIMode(
      value ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
    isFullscreen.value = value;
  }

  /// Re-applies immersive mode after the app comes back to the foreground,
  /// where some Android builds briefly restore the system bars.
  Future<void> restore() async {
    if (platform.fullscreenSupported || !isFullscreen.value) return;
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  void _onPlatformChanged(bool value) {
    isFullscreen.value = value;
  }
}
