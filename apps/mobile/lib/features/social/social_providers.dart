/// The social composition root: service and repository providers. Tests override the
/// repository providers with fakes.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:the_game/core/network/api_client_provider.dart';
import 'package:the_game/features/social/data/repositories/api_blocks_repository.dart';
import 'package:the_game/features/social/data/repositories/api_friends_repository.dart';
import 'package:the_game/features/social/data/repositories/api_user_directory_repository.dart';
import 'package:the_game/features/social/data/services/blocks_service.dart';
import 'package:the_game/features/social/data/services/friends_service.dart';
import 'package:the_game/features/social/data/services/user_directory_service.dart';
import 'package:the_game/features/social/domain/repositories/blocks_repository.dart';
import 'package:the_game/features/social/domain/repositories/friends_repository.dart';
import 'package:the_game/features/social/domain/repositories/user_directory_repository.dart';

final friendsServiceProvider = Provider<FriendsService>(
  (ref) => FriendsService(ref.watch(apiClientProvider).getSocialApi()),
);

final blocksServiceProvider = Provider<BlocksService>(
  (ref) => BlocksService(ref.watch(apiClientProvider).getSocialApi()),
);

final userDirectoryServiceProvider = Provider<UserDirectoryService>(
  (ref) => UserDirectoryService(ref.watch(apiClientProvider).getSocialApi()),
);

final friendsRepositoryProvider = Provider<FriendsRepository>(
  (ref) => ApiFriendsRepository(ref.watch(friendsServiceProvider)),
);

final blocksRepositoryProvider = Provider<BlocksRepository>(
  (ref) => ApiBlocksRepository(ref.watch(blocksServiceProvider)),
);

final userDirectoryRepositoryProvider = Provider<UserDirectoryRepository>(
  (ref) => ApiUserDirectoryRepository(ref.watch(userDirectoryServiceProvider)),
);
