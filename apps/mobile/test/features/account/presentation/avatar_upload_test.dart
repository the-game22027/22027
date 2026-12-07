import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:the_game/app/theme.dart';
import 'package:the_game/features/account/account_providers.dart';
import 'package:the_game/features/account/domain/models/player_account_profile.dart';
import 'package:the_game/features/account/domain/ports/avatar_image_picker.dart';
import 'package:the_game/features/account/domain/repositories/profile_repository.dart';
import 'package:the_game/features/account/presentation/views/account_screen.dart';
import 'package:the_game/features/account/presentation/views/player_card_setup_screen.dart';
import 'package:the_game/l10n/generated/app_localizations.dart';

class _FakeAvatarPicker implements AvatarImagePicker {
  PickedAvatarImage? nextImage;
  final requestedSources = <AvatarPhotoSource>[];

  @override
  Future<PickedAvatarImage?> pick(AvatarPhotoSource source) async {
    requestedSources.add(source);
    return nextImage;
  }
}

class _FakeProfileRepo implements ProfileRepository {
  _FakeProfileRepo(this.profile);

  PlayerAccountProfile profile;
  int uploadCount = 0;
  int deleteCount = 0;

  @override
  Future<PlayerAccountProfile> fetchPlayerAccountProfile() async => profile;

  @override
  Future<PlayerAccountProfile> updatePlayerAccountProfile(
    ProfileChanges changes,
  ) async => profile;

  @override
  Future<PlayerAccountProfile> uploadAvatar(
    Uint8List bytes,
    String filename,
  ) async {
    uploadCount++;
    return profile = profile.copyWith(
      avatarUrl:
          'https://media.example.test/avatars/u-1/photo-$uploadCount.webp',
    );
  }

  @override
  Future<PlayerAccountProfile> deleteAvatar() async {
    deleteCount++;
    return profile = profile.copyWith(avatarUrl: null);
  }

  @override
  Future<void> requestAccountDeletion() async {}
}

Future<void> _pumpScreen(
  WidgetTester tester, {
  required _FakeProfileRepo repo,
  required _FakeAvatarPicker picker,
  Widget screen = const PlayerCardSetupScreen(),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(repo),
        avatarImagePickerProvider.overrideWithValue(picker),
      ],
      child: MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildNightMatchTheme(),
        home: screen,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('uploads a chosen photo from gallery and removes it cleanly', (
    tester,
  ) async {
    final repo = _FakeProfileRepo(
      const PlayerAccountProfile(
        userId: 'u-1',
        displayName: 'محمد عادل',
        username: 'm_adel',
        locale: 'ar',
      ),
    );
    final picker = _FakeAvatarPicker()
      ..nextImage = PickedAvatarImage(
        bytes: Uint8List.fromList([1, 2, 3]),
        filename: 'me.jpg',
      );

    await _pumpScreen(tester, repo: repo, picker: picker);

    expect(find.text('أضف صورة'), findsOneWidget);
    expect(find.byKey(const Key('remove-avatar-button')), findsNothing);

    await tester.tap(find.byKey(const Key('change-avatar-button')));
    await tester.pumpAndSettle();

    expect(find.text('اختار من المعرض'), findsOneWidget);
    expect(find.text('صوّر بالكاميرا'), findsOneWidget);
    expect(find.byKey(const Key('avatar-option-remove')), findsNothing);

    await tester.tap(find.byKey(const Key('avatar-option-gallery')));
    await tester.pumpAndSettle();

    expect(picker.requestedSources, [AvatarPhotoSource.gallery]);
    expect(repo.uploadCount, 1);
    expect(find.text('غيّر الصورة'), findsOneWidget);
    expect(find.byKey(const Key('remove-avatar-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('remove-avatar-button')));
    await tester.pumpAndSettle();

    expect(repo.deleteCount, 1);
    expect(find.text('أضف صورة'), findsOneWidget);
    expect(find.byKey(const Key('remove-avatar-button')), findsNothing);
  });

  testWidgets(
    'tapping the avatar on AccountScreen opens photo options directly',
    (tester) async {
      final repo = _FakeProfileRepo(
        const PlayerAccountProfile(
          userId: 'u-1',
          displayName: 'محمد عادل',
          username: 'm_adel',
          locale: 'ar',
        ),
      );
      final picker = _FakeAvatarPicker()
        ..nextImage = PickedAvatarImage(
          bytes: Uint8List.fromList([4, 5, 6]),
          filename: 'avatar.jpg',
        );

      await _pumpScreen(
        tester,
        repo: repo,
        picker: picker,
        screen: const AccountScreen(),
      );

      await tester.tap(find.byKey(const Key('account-avatar-button')));
      await tester.pumpAndSettle();

      expect(find.text('اختار من المعرض'), findsOneWidget);
      await tester.tap(find.byKey(const Key('avatar-option-gallery')));
      await tester.pumpAndSettle();

      expect(picker.requestedSources, [AvatarPhotoSource.gallery]);
      expect(repo.uploadCount, 1);
    },
  );
}
