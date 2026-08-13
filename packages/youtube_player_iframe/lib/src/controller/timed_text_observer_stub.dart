// Copyright 2021 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-3-Clause license that can be
// found in the LICENSE file.

import 'package:webview_flutter/webview_flutter.dart';

import 'timed_text_observer.dart';

TimedTextObserver createTimedTextObserver({
  required String observerId,
  required void Function(TimedTextResource resource) onResource,
}) {
  return const _NoOpTimedTextObserver();
}

final class _NoOpTimedTextObserver implements TimedTextObserver {
  const _NoOpTimedTextObserver();

  @override
  Future<void> attach(WebViewController controller) async {}

  @override
  Future<void> close() async {}
}
