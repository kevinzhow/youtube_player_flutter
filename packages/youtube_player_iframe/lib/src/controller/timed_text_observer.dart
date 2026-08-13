// Copyright 2021 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-3-Clause license that can be
// found in the LICENSE file.

import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Metadata captured when the player requests a timed-text resource.
@immutable
class TimedTextResource {
  /// Creates timed-text resource metadata.
  const TimedTextResource({
    required this.timedText,
    this.userAgent,
    this.cookies,
  });

  /// Creates metadata from a platform-channel message.
  factory TimedTextResource.fromMap(Map<Object?, Object?> map) {
    final timedText = map['timedText'];
    if (timedText is! String || timedText.isEmpty) {
      throw const FormatException('Missing timed-text URL.');
    }

    return TimedTextResource(
      timedText: timedText,
      userAgent: map['userAgent'] as String?,
      cookies: map['cookies'] as String?,
    );
  }

  /// URL of the timed-text resource.
  final String timedText;

  /// User agent used by the WebView.
  final String? userAgent;

  /// Cookies associated with the resource request.
  final String? cookies;
}

/// Observes timed-text resources loaded by a native WebView.
abstract interface class TimedTextObserver {
  /// Starts observing [controller].
  Future<void> attach(WebViewController controller);

  /// Stops observing and releases platform resources.
  Future<void> close();
}
