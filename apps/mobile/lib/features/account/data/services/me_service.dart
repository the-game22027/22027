import 'dart:typed_data';

import 'package:api_client/api_client.dart';
import 'package:dio/dio.dart';

import 'package:the_game/core/network/send_request.dart';

/// The `/v1/me` endpoints of the generated client (API §6.2). Returns DTOs, throws `AppError`.
class MeService {
  const MeService(this._meApi);

  final MeApi _meApi;

  Future<MeDto> fetchMe() => sendRequestAndReadData(_meApi.meControllerGetMeV1);

  Future<MeDto> updateMe(UpdateMeDto request) => sendRequestAndReadData(
    () => _meApi.meControllerUpdateMeV1(updateMeDto: request),
  );

  Future<MeDto> uploadAvatar(Uint8List bytes, String filename) =>
      sendRequestAndReadData(
        () => _meApi.meControllerUploadAvatarV1(
          file: MultipartFile.fromBytes(bytes, filename: filename),
        ),
      );

  Future<MeDto> deleteAvatar() =>
      sendRequestAndReadData(_meApi.meControllerDeleteAvatarV1);

  Future<void> deleteMe() =>
      sendRequestWithoutData(_meApi.meControllerDeleteMeV1);
}
