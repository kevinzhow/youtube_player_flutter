import 'package:flutter_test/flutter_test.dart';
import 'package:youtube_player_iframe/src/controller/timed_text_observer.dart';

void main() {
  group('TimedTextResource.fromMap', () {
    test('parses a valid platform message', () {
      final resource = TimedTextResource.fromMap({
        'timedText': 'https://www.youtube.com/api/timedtext?v=video',
        'userAgent': 'test-agent',
        'cookies': 'SID=test',
      });

      expect(
        resource.timedText,
        'https://www.youtube.com/api/timedtext?v=video',
      );
      expect(resource.userAgent, 'test-agent');
      expect(resource.cookies, 'SID=test');
    });

    test('rejects a missing URL', () {
      expect(() => TimedTextResource.fromMap(const {}), throwsFormatException);
    });

    test('rejects unexpected optional field types', () {
      expect(
        () => TimedTextResource.fromMap({
          'timedText': 'https://www.youtube.com/api/timedtext?v=video',
          'cookies': 1,
        }),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
