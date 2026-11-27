import 'package:api_client/api_client.dart';

import 'package:the_game/features/home/domain/models/player_profile.dart';

PlayerProfile convertMeToPlayerProfile(MeDto me) =>
    PlayerProfile(displayName: me.displayName, locale: me.locale);
