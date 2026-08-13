// Copyright 2020 Sarbagya Dhaubanjar. All rights reserved.
// Use of this source code is governed by a BSD-3-Clause license that can be
// found in the LICENSE file.
import 'enums/playback_rate.dart';
import 'enums/player_state.dart';
import 'enums/youtube_error.dart';
import 'meta_data.dart';

/// A snapshot of the player's current state, updated by [YoutubePlayerController].
class YoutubePlayerValue {
  /// Creates a [YoutubePlayerValue].
  YoutubePlayerValue({
    this.fullScreenOption = const FullScreenOption(enabled: false),
    this.playerState = .unknown,
    this.playbackRate = PlaybackRate.normal,
    this.playbackQuality,
    this.error = .none,
    this.metaData = const YoutubeMetaData(),
    this.timedText,
    this.userAgent,
    this.cookies,
  });

  /// Current fullscreen state.
  final FullScreenOption fullScreenOption;

  /// Current playback state.
  final PlayerState playerState;

  /// Current playback speed.
  final double playbackRate;

  /// Reports the error code as described [here](https://developers.google.com/youtube/iframe_api_reference#Events).
  ///
  /// See the onError Section.
  final YoutubeError error;

  /// Returns true if the player has an error.
  bool get hasError => error != YoutubeError.none;

  /// Current playback quality (e.g. `"hd1080"`, `"medium"`). Null until a video is playing.
  final String? playbackQuality;

  /// Metadata for the currently loaded or cued video.
  final YoutubeMetaData metaData;

  /// URL of the latest YouTube timed-text resource requested by the player.
  final String? timedText;

  /// User agent used by the WebView that requested [timedText].
  final String? userAgent;

  /// Cookie header associated with the latest [timedText] request.
  final String? cookies;

  static const Object _sentinel = Object();

  /// Returns a copy of this value with the given fields replaced.
  YoutubePlayerValue copyWith({
    FullScreenOption? fullScreenOption,
    PlayerState? playerState,
    double? playbackRate,
    String? playbackQuality,
    YoutubeError? error,
    YoutubeMetaData? metaData,
    Object? timedText = _sentinel,
    Object? userAgent = _sentinel,
    Object? cookies = _sentinel,
  }) {
    return YoutubePlayerValue(
      fullScreenOption: fullScreenOption ?? this.fullScreenOption,
      playerState: playerState ?? this.playerState,
      playbackRate: playbackRate ?? this.playbackRate,
      playbackQuality: playbackQuality ?? this.playbackQuality,
      error: error ?? this.error,
      metaData: metaData ?? this.metaData,
      timedText: timedText == _sentinel ? this.timedText : timedText as String?,
      userAgent: userAgent == _sentinel ? this.userAgent : userAgent as String?,
      cookies: cookies == _sentinel ? this.cookies : cookies as String?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is YoutubePlayerValue &&
            runtimeType == other.runtimeType &&
            fullScreenOption == other.fullScreenOption &&
            playerState == other.playerState &&
            playbackRate == other.playbackRate &&
            playbackQuality == other.playbackQuality &&
            error == other.error &&
            metaData == other.metaData &&
            timedText == other.timedText &&
            userAgent == other.userAgent &&
            cookies == other.cookies;
  }

  @override
  int get hashCode => Object.hash(
    fullScreenOption,
    playerState,
    playbackRate,
    playbackQuality,
    error,
    metaData,
    timedText,
    userAgent,
    cookies,
  );

  @override
  String toString() {
    return '$runtimeType('
        'metaData: ${metaData.toString()}, '
        'playerState: $playerState, '
        'playbackRate: $playbackRate, '
        'playbackQuality: $playbackQuality, '
        'isFullScreen: ${fullScreenOption.enabled}, '
        'hasTimedText: ${timedText != null}, '
        'hasUserAgent: ${userAgent != null}, '
        'hasCookies: ${cookies?.isNotEmpty == true}, '
        'error: $error)';
  }
}

/// The fullscreen option.
class FullScreenOption {
  /// Creates [FullScreenOption].
  const FullScreenOption({required this.enabled, this.locked = false});

  /// Denotes that the fullscreen mode is currently enabled.
  final bool enabled;

  /// Denotes that the fullscreen mode is currently locked for auto update.
  final bool locked;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is FullScreenOption &&
            runtimeType == other.runtimeType &&
            enabled == other.enabled &&
            locked == other.locked;
  }

  @override
  int get hashCode => enabled.hashCode ^ locked.hashCode;

  /// Returns a copy of this option with the given fields replaced.
  FullScreenOption copyWith({bool? enabled, bool? locked}) {
    return FullScreenOption(
      enabled: enabled ?? this.enabled,
      locked: locked ?? this.locked,
    );
  }

  @override
  String toString() => 'FullScreenOption(enabled: $enabled, locked: $locked)';
}
