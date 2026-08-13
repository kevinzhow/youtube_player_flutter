import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() {
  group('YoutubePlayerParams baseUrl', () {
    test('defaults to the Miraa HTTPS origin', () {
      const params = YoutubePlayerParams();

      expect(params.resolvedBaseUrl, 'https://miraa.app');
    });

    test('normalizes a bare host and preserves an absolute URL', () {
      const bareHost = YoutubePlayerParams(baseUrl: 'example.com');
      const absolute = YoutubePlayerParams(
        baseUrl: 'http://localhost:8080/player',
      );

      expect(bareHost.resolvedBaseUrl, 'https://example.com');
      expect(absolute.resolvedBaseUrl, 'http://localhost:8080/player');
    });

    test('supports the legacy blank sentinel and explicit null', () {
      const blank = YoutubePlayerParams(baseUrl: 'blank');
      final cleared = const YoutubePlayerParams().copyWith(baseUrl: null);

      expect(blank.resolvedBaseUrl, isNull);
      expect(cleared.resolvedBaseUrl, isNull);
    });

    test('rejects unsupported URL schemes', () {
      const params = YoutubePlayerParams(baseUrl: 'file:///tmp/player');

      expect(() => params.resolvedBaseUrl, throwsFormatException);
    });
  });

  test('copyWith preserves timed-text tracking unless overridden', () {
    const params = YoutubePlayerParams(enableTimedTextTracking: false);

    expect(params.copyWith().enableTimedTextTracking, isFalse);
    expect(
      params.copyWith(enableTimedTextTracking: true).enableTimedTextTracking,
      isTrue,
    );
  });
}
