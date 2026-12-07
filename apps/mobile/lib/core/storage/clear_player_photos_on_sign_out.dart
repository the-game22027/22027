import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/session/session_controller.dart';
import 'package:the_game/core/storage/media_cache.dart';

/// The disk cache of player photos, so tests can replace it.
final playerPhotoCacheProvider = Provider<BaseCacheManager>(
  (ref) => MediaCache.avatars,
);

/// Deletes the cached player photos once nobody is signed in, whatever ended the session
/// (signing out, deleting the account, a refused refresh token). Team crests are not personal
/// and stay. The app watches this from its root.
final clearPlayerPhotosOnSignOutProvider = Provider<void>((ref) {
  ref.listen(sessionControllerProvider, (previous, next) {
    final hasSignedOut =
        previous?.value != null && next is AsyncData && next.value == null;
    if (hasSignedOut) {
      unawaited(_deletePlayerPhotos(ref.read(playerPhotoCacheProvider)));
    }
  });
});

Future<void> _deletePlayerPhotos(BaseCacheManager cache) async {
  PaintingBinding.instance.imageCache
    ..clear()
    ..clearLiveImages();
  try {
    await cache.emptyCache();
  } on Object catch (error) {
    // A cache that cannot be emptied must not break signing out.
    debugPrint('Could not delete cached player photos: ${error.runtimeType}');
  }
}
