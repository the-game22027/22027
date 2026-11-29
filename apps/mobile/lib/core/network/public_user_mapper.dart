import 'package:api_client/api_client.dart';

import 'package:the_game/core/models/public_user.dart';

/// The generated client's user DTO as the app's [PublicUser].
PublicUser convertPublicUser(PublicUserDto user) => PublicUser(
  id: user.id,
  displayName: user.displayName,
  username: user.username,
  avatarUrl: user.avatarUrl,
);
