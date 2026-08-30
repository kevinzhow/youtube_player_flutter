// Copyright 2020 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-3-Clause license that can be
// found in the LICENSE file.

import '../enums/player_state.dart';
import '../player_value.dart';

/// Returns whether the loading overlay needs to react to a player value change.
bool shouldRebuildYoutubePlayerLoadingOverlay(
  YoutubePlayerValue previous,
  YoutubePlayerValue current,
) {
  return previous.playerState != current.playerState ||
      previous.hasError != current.hasError;
}

/// Returns whether the loading overlay should cover the player surface.
bool shouldShowYoutubePlayerLoadingOverlay(YoutubePlayerValue value) {
  return !value.hasError &&
      (value.playerState == PlayerState.unknown ||
          value.playerState == PlayerState.unStarted);
}
