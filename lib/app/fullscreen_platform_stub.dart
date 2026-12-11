/// Fullscreen support for platforms without a browser Fullscreen API.
///
/// Android (and desktop) use the system chrome instead, so the controller
/// falls back to [SystemUiMode.immersiveSticky] for these targets.
library;

const bool fullscreenSupported = false;

bool get isFullscreen => false;

void register(void Function(bool) onChanged) {}

Future<void> enterFullscreen() async {}

Future<void> exitFullscreen() async {}
