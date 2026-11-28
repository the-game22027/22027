import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/models/stored_session.dart';
import 'package:the_game/features/account/domain/models/signed_in_account.dart';
import 'package:the_game/features/account/domain/ports/known_device_tokens.dart';
import 'package:the_game/features/account/domain/repositories/auth_repository.dart';
import 'package:the_game/features/account/domain/use_cases/keep_signed_in_account.dart';
import 'package:the_game/features/account/domain/use_cases/sign_in_with_password.dart';

/// The use case alone: no HTTP, no Riverpod, only its ports (ADR-0028).
void main() {
  late _FakeAuth auth;
  late _FakeTokens tokens;
  late _RecordingKeep keep;
  late SignInWithPassword useCase;

  setUp(() {
    auth = _FakeAuth();
    tokens = _FakeTokens();
    keep = _RecordingKeep();
    useCase = SignInWithPassword(
      auth: auth,
      knownDeviceTokens: tokens,
      keepSignedInAccount: keep,
    );
  });

  test('sends the token this device kept for the username', () async {
    tokens.saved['m_adel'] = 'device-1';

    await useCase.signIn(username: 'm_adel', password: 'correct horse');

    expect(auth.sentKnownDeviceToken, 'device-1');
    expect(keep.keptUserIds, ['u-1']);
  });

  test('keeps a new token from the server, then the session', () async {
    auth.givesKnownDeviceToken = 'device-2';

    await useCase.register(username: 'm_adel', password: 'correct horse');

    expect(tokens.saved, {'m_adel': 'device-2'});
    expect(keep.keptUserIds, ['u-1']);
  });

  test('a sign-in without a new token leaves the kept one alone', () async {
    tokens.saved['m_adel'] = 'device-1';

    await useCase.signIn(username: 'm_adel', password: 'correct horse');

    expect(tokens.saved, {'m_adel': 'device-1'});
  });
}

SignedInAccount _account(String? knownDeviceToken) => SignedInAccount(
  session: StoredSession(
    accessToken: 'access',
    accessTokenExpiresAt: DateTime.utc(2030),
    refreshToken: 'refresh',
  ),
  userId: 'u-1',
  profileLocale: 'ar',
  isNewUser: false,
  knownDeviceToken: knownDeviceToken,
);

class _FakeAuth implements AuthRepository {
  String? sentKnownDeviceToken;
  String? givesKnownDeviceToken;

  @override
  Future<SignedInAccount> signInWithUsernameAndPassword({
    required String username,
    required String password,
    String? knownDeviceToken,
  }) async {
    sentKnownDeviceToken = knownDeviceToken;
    return _account(givesKnownDeviceToken);
  }

  @override
  Future<SignedInAccount> registerWithUsernameAndPassword({
    required String username,
    required String password,
  }) async => _account(givesKnownDeviceToken);

  @override
  Future<SignedInAccount> signInWithDevAccount({
    required String subject,
    String? displayName,
  }) => throw UnimplementedError();

  @override
  Future<SignedInAccount> signInWithGoogle({required String idToken}) =>
      throw UnimplementedError();
}

class _FakeTokens implements KnownDeviceTokens {
  final saved = <String, String>{};

  @override
  Future<String?> readTokenForUsername(String username) async =>
      saved[username];

  @override
  Future<void> rememberTokenForUsername(String username, String token) async =>
      saved[username] = token;
}

class _RecordingKeep implements KeepSignedInAccount {
  final keptUserIds = <String>[];

  @override
  Future<void> call(SignedInAccount account) async =>
      keptUserIds.add(account.userId);
}
