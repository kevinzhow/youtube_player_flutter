import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_player_iframe/src/widgets/player_loading_overlay_state.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() {
  group('YouTube player loading overlay', () {
    test('is visible while the player is unstarted without an error', () {
      final value = YoutubePlayerValue(playerState: PlayerState.unStarted);

      expect(shouldShowYoutubePlayerLoadingOverlay(value), isTrue);
    });

    test('is hidden when an unstarted player has an error', () {
      final value = YoutubePlayerValue(
        playerState: PlayerState.unStarted,
        error: YoutubeError.sameAsNotEmbeddable,
      );

      expect(shouldShowYoutubePlayerLoadingOverlay(value), isFalse);
    });

    test('rebuilds when only the error state changes', () {
      final previous = YoutubePlayerValue(playerState: PlayerState.unStarted);
      final current = previous.copyWith(
        error: YoutubeError.sameAsNotEmbeddable,
      );

      expect(
        shouldRebuildYoutubePlayerLoadingOverlay(previous, current),
        isTrue,
      );
    });
  });
}
