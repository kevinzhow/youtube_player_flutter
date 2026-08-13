import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

void main() {
  group('YoutubePlayerValue timed-text metadata', () {
    test('copyWith stores captured metadata', () {
      final value = YoutubePlayerValue().copyWith(
        timedText: 'https://www.youtube.com/api/timedtext?v=video',
        userAgent: 'test-agent',
        cookies: 'SID=test',
      );

      expect(value.timedText, 'https://www.youtube.com/api/timedtext?v=video');
      expect(value.userAgent, 'test-agent');
      expect(value.cookies, 'SID=test');
    });

    test('copyWith can explicitly clear captured metadata', () {
      final value = YoutubePlayerValue(
        timedText: 'https://www.youtube.com/api/timedtext?v=video',
        userAgent: 'test-agent',
        cookies: 'SID=test',
      );

      final cleared = value.copyWith(
        timedText: null,
        userAgent: null,
        cookies: null,
      );

      expect(cleared.timedText, isNull);
      expect(cleared.userAgent, isNull);
      expect(cleared.cookies, isNull);
    });

    test('equality includes captured metadata', () {
      final first = YoutubePlayerValue(timedText: 'first');
      final second = YoutubePlayerValue(timedText: 'second');

      expect(first, isNot(second));
    });
  });
}
