import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/storage/media_cache.dart';

void main() {
  group('MediaCache.safeHttpsUrl', () {
    test('returns trimmed https URLs', () {
      expect(
        MediaCache.safeHttpsUrl('  https://lh3.googleusercontent.com/a/photo '),
        'https://lh3.googleusercontent.com/a/photo',
      );
    });

    test('rejects null, blank, non-https, and hostless URLs', () {
      for (final raw in [
        null,
        '',
        '   ',
        'http://example.com/a.png',
        'javascript:alert(1)',
        'file:///etc/passwd',
        'https://',
        'not a url',
      ]) {
        expect(MediaCache.safeHttpsUrl(raw), isNull, reason: 'raw=$raw');
      }
    });
  });

  group('MediaCache managers', () {
    test('exposes distinct lazy managers for crests and avatars', () {
      expect(MediaCache.crests, same(MediaCache.crests));
      expect(MediaCache.avatars, same(MediaCache.avatars));
      expect(MediaCache.crests, isNot(same(MediaCache.avatars)));
    });
  });
}
