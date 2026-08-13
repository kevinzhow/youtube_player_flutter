import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_player_iframe/src/helpers/player_render_mode.dart';

void main() {
  test('mobile player uses the overlay by default', () {
    final usesOverlay = shouldUseYoutubePlayerMobileOverlay(
      isMobile: true,
      useInlinePlayerOnMobile: false,
    );

    expect(usesOverlay, isTrue);
  });

  test('inline mobile mode disables the overlay', () {
    final usesOverlay = shouldUseYoutubePlayerMobileOverlay(
      isMobile: true,
      useInlinePlayerOnMobile: true,
    );

    expect(usesOverlay, isFalse);
  });

  test('non-mobile players never use the mobile overlay', () {
    final usesOverlay = shouldUseYoutubePlayerMobileOverlay(
      isMobile: false,
      useInlinePlayerOnMobile: false,
    );

    expect(usesOverlay, isFalse);
  });
}
