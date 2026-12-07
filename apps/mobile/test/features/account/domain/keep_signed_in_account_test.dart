import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/core/errors/app_error.dart';
import 'package:the_game/core/models/stored_session.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/models/signed_in_account.dart';
import 'package:the_game/features/account/domain/ports/app_language_setting.dart';
import 'package:the_game/features/account/domain/ports/local_session.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';
import 'package:the_game/features/account/domain/use_cases/keep_signed_in_account.dart';

/// The use case alone: no HTTP, no Riverpod, only its ports (ADR-0028).
void main() {
  late List<String> events;
  late _FakeLocalSession session;
  late _FakeLanguage language;
  late _FakeProfiles profiles;
  late KeepSignedInAccount keepSignedInAccount;

  setUp(() {
    events = [];
    session = _FakeLocalSession(events);
    language = _FakeLanguage(events);
    profiles = _FakeProfiles();
    keepSignedInAccount = KeepSignedInAccount(
      session: session,
      language: language,
      profiles: profiles,
    );
  });

  SignedInAccount accountWith({required bool isNewUser}) => SignedInAccount(
    session: StoredSession(
      accessToken: 'access',
      accessTokenExpiresAt: DateTime.utc(2030),
      refreshToken: 'refresh',
    ),
    userId: 'u-1',
    profileLocale: 'ar',
    isNewUser: isNewUser,
  );

  test(
    'an existing account on a fresh device adopts the profile language first',
    () async {
      await keepSignedInAccount(accountWith(isNewUser: false));

      expect(language.adopted, ['ar']);
      expect(events, ['language ar', 'start']);
      expect(profiles.sentLocales, isEmpty);
    },
  );

  test('a language the player chose on this device is kept', () async {
    language.hasSavedLanguage = true;

    await keepSignedInAccount(accountWith(isNewUser: false));

    expect(language.adopted, isEmpty);
    expect(events, ['start']);
  });

  test('a new account gets the app language sent to its profile', () async {
    await keepSignedInAccount(accountWith(isNewUser: true));

    expect(language.adopted, isEmpty);
    expect(profiles.sentLocales, ['en']);
  });

  test('a failed profile update still keeps the sign-in', () async {
    profiles.failsWith = const ServerUnreachableError();

    await keepSignedInAccount(accountWith(isNewUser: true));

    expect(events, ['start']);
  });
}

/// Both fakes write to one log, so a test can check the order of their calls.
class _FakeLocalSession implements LocalSession {
  _FakeLocalSession(this.events);

  final List<String> events;

  @override
  bool get isSignedIn => events.contains('start');

  @override
  Future<void> start(StoredSession session) async => events.add('start');

  @override
  Future<void> end() async => events.add('end');
}

class _FakeLanguage implements AppLanguageSetting {
  _FakeLanguage(this.events);

  final List<String> events;
  final adopted = <String>[];

  @override
  bool hasSavedLanguage = false;

  @override
  String get currentLanguageCode => 'en';

  @override
  Future<void> adoptLanguage(String languageCode) async {
    adopted.add(languageCode);
    events.add('language $languageCode');
  }
}

class _FakeProfiles implements ProfileRepository {
  final sentLocales = <String?>[];
  AppError? failsWith;

  @override
  Future<PlayerAccountProfile> updatePlayerAccountProfile(
    ProfileChanges changes,
  ) async {
    if (failsWith case final error?) throw error;
    sentLocales.add(changes.locale);
    return PlayerAccountProfile(
      userId: 'u-1',
      displayName: 'Alice',
      username: null,
      locale: changes.locale ?? 'en',
    );
  }

  @override
  Future<PlayerAccountProfile> fetchPlayerAccountProfile() =>
      throw UnimplementedError();

  @override
  Future<PlayerAccountProfile> uploadAvatar(Uint8List bytes, String filename) =>
      throw UnimplementedError();

  @override
  Future<PlayerAccountProfile> deleteAvatar() => throw UnimplementedError();

  @override
  Future<void> requestAccountDeletion() => throw UnimplementedError();
}
