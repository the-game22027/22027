/// Leaderboard DTOs of the generated client as domain models. Pure functions, no I/O.
library;

import 'package:api_client/api_client.dart';

import 'package:the_game/core/network/public_user_mapper.dart';
import 'package:the_game/core/time/parse_server_timestamp.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_codes.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_page.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_period.dart';
import 'package:the_game/features/leaderboards/domain/models/leaderboard_row.dart';
import 'package:the_game/features/leaderboards/domain/models/my_rank.dart';

LeaderboardPeriod convertLeaderboardPeriod(LeaderboardPeriodDto period) =>
    LeaderboardPeriod(
      kind: switch (period.kind) {
        LeaderboardPeriodDtoKindEnum.WEEKLY => LeaderboardKind.weekly,
        LeaderboardPeriodDtoKindEnum.MONTHLY => LeaderboardKind.monthly,
        LeaderboardPeriodDtoKindEnum.SEASONAL => LeaderboardKind.seasonal,
        LeaderboardPeriodDtoKindEnum.ALL_TIME => LeaderboardKind.allTime,
        LeaderboardPeriodDtoKindEnum.unknownDefaultOpenApi => null,
      },
      key: period.key,
      startsAt: parseServerTimestamp(period.startsAt),
      endsAt: parseOptionalServerTimestamp(period.endsAt),
      status: switch (period.status) {
        LeaderboardPeriodDtoStatusEnum.OPEN => LeaderboardPeriodStatus.open,
        LeaderboardPeriodDtoStatusEnum.CLOSED => LeaderboardPeriodStatus.closed,
        LeaderboardPeriodDtoStatusEnum.unknownDefaultOpenApi =>
          LeaderboardPeriodStatus.unknown,
      },
    );

LeaderboardRow convertLeaderboardRow(LeaderboardRowDto row) => LeaderboardRow(
  rank: row.rank.toInt(),
  user: convertPublicUser(row.user),
  points: row.points.toInt(),
  isMe: row.isMe,
);

LeaderboardPage convertLeaderboardPage(LeaderboardPageDto page) =>
    LeaderboardPage(
      period: convertLeaderboardPeriod(page.period),
      category: switch (page.category) {
        LeaderboardPageDtoCategoryEnum.BATTLES => LeaderboardCategory.battles,
        LeaderboardPageDtoCategoryEnum.PREDICTIONS =>
          LeaderboardCategory.predictions,
        LeaderboardPageDtoCategoryEnum.unknownDefaultOpenApi => null,
      },
      rows: [for (final row in page.items) convertLeaderboardRow(row)],
      nextCursor: page.nextCursor,
    );

MyRank convertMyRank(MyRankDto myRank) => MyRank(
  rank: myRank.rank?.toInt(),
  points: myRank.points.toInt(),
  around: [for (final row in myRank.around) convertLeaderboardRow(row)],
);
