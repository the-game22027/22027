import 'package:image_picker/image_picker.dart';

import 'package:the_game/features/account/domain/ports/avatar_image_picker.dart';

/// [AvatarImagePicker] backed by `image_picker`, downscaling large photos to keep uploads fast
/// before the server normalizes them to 256×256 WebP (ADR-0041).
class PluginAvatarImagePicker implements AvatarImagePicker {
  PluginAvatarImagePicker({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<PickedAvatarImage?> pick(AvatarPhotoSource source) async {
    final file = await _picker.pickImage(
      source: switch (source) {
        AvatarPhotoSource.gallery => ImageSource.gallery,
        AvatarPhotoSource.camera => ImageSource.camera,
      },
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 90,
      preferredCameraDevice: CameraDevice.front,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    final name = file.name.trim().isEmpty ? 'avatar.jpg' : file.name.trim();
    return PickedAvatarImage(bytes: bytes, filename: name);
  }
}
