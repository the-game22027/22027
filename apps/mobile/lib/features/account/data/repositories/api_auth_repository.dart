import 'package:api_client/api_client.dart';
import 'package:flutter/foundation.dart';

import 'package:the_game/features/account/data/mappers/account_mappers.dart';
import 'package:the_game/features/account/data/services/auth_service.dart';
import 'package:the_game/features/account/domain/models/signed_in_account.dart';
import 'package:the_game/features/account/domain/repositories/auth_repository.dart';

/// [AuthRepository] over the REST API.
class ApiAuthRepository implements AuthRepository {
  const ApiAuthRepository(this._service);

  final AuthService _service;

  @override
  Future<SignedInAccount> signInWithDevAccount({
    required String subject,
    String? displayName,
  }) async => convertAuthTokensToSignedInAccount(
    await _service.signInWithDevAccount(
      DevSignInDto(
        subject: subject,
        displayName: displayName,
        device: DeviceDto(platform: _describeCurrentPlatform()),
      ),
    ),
  );

  @override
  Future<SignedInAccount> signInWithGoogle({required String idToken}) async =>
      convertAuthTokensToSignedInAccount(
        await _service.signInWithGoogle(
          GoogleSignInDto(
            idToken: idToken,
            device: DeviceDto(platform: _describeCurrentPlatform()),
          ),
        ),
      );
}

DeviceDtoPlatformEnum _describeCurrentPlatform() =>
    defaultTargetPlatform == TargetPlatform.iOS
    ? DeviceDtoPlatformEnum.ios
    : DeviceDtoPlatformEnum.android;
