// Copyright 2021 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-3-Clause license that can be
// found in the LICENSE file.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import 'timed_text_observer.dart';

const _bridgeName = 'youtubePlayerIframeTimedText';
const _observerScript =
    '''
(() => {
  if (window.__youtubePlayerIframeTimedTextObserver) return;
  window.__youtubePlayerIframeTimedTextObserver = true;

  const report = (entry) => {
    const url = typeof entry === 'string' ? entry : entry && entry.name;
    if (!url || !url.includes('timedtext')) return;

    try {
      const bridge = window.$_bridgeName ||
        (window.webkit && window.webkit.messageHandlers &&
          window.webkit.messageHandlers.$_bridgeName);
      if (!bridge) return;

      bridge.postMessage(JSON.stringify({
        timedText: url,
        userAgent: navigator.userAgent || null,
        cookies: document.cookie || null,
      }));
    } catch (_) {}
  };

  const scan = () => {
    try {
      performance.getEntriesByType('resource').forEach(report);
    } catch (_) {}
  };

  scan();
  if ('PerformanceObserver' in window) {
    try {
      new PerformanceObserver((list) => {
        list.getEntries().forEach(report);
      }).observe({entryTypes: ['resource']});
      return;
    } catch (_) {}
  }

  setInterval(scan, 500);
})();
''';

TimedTextObserver createTimedTextObserver({
  required String observerId,
  required void Function(TimedTextResource resource) onResource,
}) {
  return _IoTimedTextObserver(observerId: observerId, onResource: onResource);
}

final class _IoTimedTextObserver implements TimedTextObserver {
  _IoTimedTextObserver({required this.observerId, required this.onResource});

  static const _channel = MethodChannel(
    'youtube_player_iframe/timed_text_observer',
  );
  static final Map<String, void Function(TimedTextResource)> _callbacks = {};
  static bool _isHandlerInstalled = false;

  final String observerId;
  final void Function(TimedTextResource resource) onResource;

  bool _isAttached = false;

  @override
  Future<void> attach(WebViewController controller) async {
    if (_isAttached ||
        (!Platform.isAndroid && !Platform.isIOS && !Platform.isMacOS)) {
      return;
    }

    final platform = controller.platform;
    final webViewIdentifier = switch (platform) {
      AndroidWebViewController() => platform.webViewIdentifier,
      WebKitWebViewController() => platform.webViewIdentifier,
      _ => null,
    };
    if (webViewIdentifier == null) return;

    _installHandler();
    _callbacks[observerId] = onResource;

    try {
      _isAttached =
          await _channel.invokeMethod<bool>('attach', {
            'observerId': observerId,
            'webViewIdentifier': webViewIdentifier,
            'script': _observerScript,
          }) ??
          false;
    } on MissingPluginException {
      _isAttached = false;
    } on PlatformException {
      _isAttached = false;
    }

    if (!_isAttached) _callbacks.remove(observerId);
  }

  @override
  Future<void> close() async {
    _callbacks.remove(observerId);
    if (!_isAttached) return;

    _isAttached = false;
    try {
      await _channel.invokeMethod<void>('detach', {'observerId': observerId});
    } on MissingPluginException {
      // The host may not register native plugins in unit tests.
    } on PlatformException {
      // The WebView may already have been disposed by the host platform.
    }
  }

  static void _installHandler() {
    if (_isHandlerInstalled) return;
    _isHandlerInstalled = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'onTimedTextResource' || call.arguments is! Map) {
        return;
      }

      final arguments = Map<Object?, Object?>.from(call.arguments as Map);
      final observerId = arguments['observerId'];
      if (observerId is! String) return;

      try {
        _callbacks[observerId]?.call(TimedTextResource.fromMap(arguments));
      } on FormatException {
        // Ignore malformed or untrusted WebView messages.
      } on TypeError {
        // Ignore fields with unexpected platform-channel types.
      }
    });
  }
}
