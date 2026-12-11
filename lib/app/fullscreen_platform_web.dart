/// Fullscreen support backed by the browser's Fullscreen API.
library;

import 'dart:async';
import 'dart:js_interop';

/// Whether the browser lets the page request fullscreen (mobile Safari, for
/// example, only supports it for video elements).
bool get fullscreenSupported => _document.fullscreenEnabled ?? false;

bool get isFullscreen => _document.fullscreenElement != null;

void Function(bool)? _onFullscreenChanged;

void register(void Function(bool) onChanged) {
  _onFullscreenChanged = onChanged;
  _document.addEventListener(
    'fullscreenchange',
    _handleFullscreenChange.toJS,
  );
}

void _handleFullscreenChange(JSAny? _) {
  _onFullscreenChanged?.call(isFullscreen);
}

Future<void> enterFullscreen() async {
  if (isFullscreen) return;
  try {
    await _document.documentElement.requestFullscreen().toDart;
  } catch (_) {
    // The browser can refuse (e.g. no user gesture); stay windowed.
  }
}

Future<void> exitFullscreen() async {
  if (!isFullscreen) return;
  try {
    await _document.exitFullscreen().toDart;
  } catch (_) {
    // Already outside fullscreen.
  }
}

@JS('document')
external _Document get _document;

extension type _Document._(JSObject _) implements JSObject {
  external bool? get fullscreenEnabled;
  external _Element? get fullscreenElement;
  external _Element get documentElement;
  external JSPromise<JSAny?> exitFullscreen();
  external void addEventListener(String type, JSFunction listener);
}

extension type _Element._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> requestFullscreen();
}
