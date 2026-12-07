import 'dart:typed_data';

enum AvatarPhotoSource { gallery, camera }

class PickedAvatarImage {
  const PickedAvatarImage({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}

/// Platform port for choosing a profile photo from the device gallery or camera (ADR-0041).
abstract interface class AvatarImagePicker {
  /// Returns `null` when the player cancels the picker.
  Future<PickedAvatarImage?> pick(AvatarPhotoSource source);
}
