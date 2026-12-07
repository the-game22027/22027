import 'dart:async';
import 'dart:typed_data';

import 'package:file/memory.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// A disk cache in memory: it serves [bytes] for every URL, or fails when there are none, and
/// counts how often it was emptied.
class FakeImageCache implements BaseCacheManager {
  FakeImageCache({this.bytes});

  final Uint8List? bytes;
  final requestedUrls = <String>[];
  int timesEmptied = 0;

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool? withProgress,
  }) async* {
    requestedUrls.add(url);
    final image = bytes;
    if (image == null) throw const HttpExceptionWithStatus(404, 'not found');
    final file = MemoryFileSystem().file('photo.png')..writeAsBytesSync(image);
    yield FileInfo(file, FileSource.Cache, DateTime(2100), url);
  }

  @override
  Future<void> emptyCache() async => timesEmptied++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
