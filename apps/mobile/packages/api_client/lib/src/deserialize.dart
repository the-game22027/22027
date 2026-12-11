import 'package:api_client/src/model/auth_tokens_dto.dart';
import 'package:api_client/src/model/avatar_report_created_dto.dart';
import 'package:api_client/src/model/battle_room_dto.dart';
import 'package:api_client/src/model/battle_room_member_dto.dart';
import 'package:api_client/src/model/battle_topic_counts_dto.dart';
import 'package:api_client/src/model/battle_topic_dto.dart';
import 'package:api_client/src/model/battle_topics_dto.dart';
import 'package:api_client/src/model/change_password_dto.dart';
import 'package:api_client/src/model/competition_dto.dart';
import 'package:api_client/src/model/competition_list_dto.dart';
import 'package:api_client/src/model/connected_user_dto.dart';
import 'package:api_client/src/model/connected_user_page_dto.dart';
import 'package:api_client/src/model/create_battle_room_dto.dart';
import 'package:api_client/src/model/dev_sign_in_dto.dart';
import 'package:api_client/src/model/device_dto.dart';
import 'package:api_client/src/model/friend_prediction_dto.dart';
import 'package:api_client/src/model/friend_prediction_page_dto.dart';
import 'package:api_client/src/model/friend_request_dto.dart';
import 'package:api_client/src/model/friend_request_page_dto.dart';
import 'package:api_client/src/model/google_sign_in_dto.dart';
import 'package:api_client/src/model/head_to_head_dto.dart';
import 'package:api_client/src/model/identity_dto.dart';
import 'package:api_client/src/model/invite_friends_to_room_dto.dart';
import 'package:api_client/src/model/invite_result_dto.dart';
import 'package:api_client/src/model/invite_results_dto.dart';
import 'package:api_client/src/model/join_battle_room_dto.dart';
import 'package:api_client/src/model/join_matchmaking_dto.dart';
import 'package:api_client/src/model/leaderboard_page_dto.dart';
import 'package:api_client/src/model/leaderboard_period_dto.dart';
import 'package:api_client/src/model/leaderboard_period_list_dto.dart';
import 'package:api_client/src/model/leaderboard_row_dto.dart';
import 'package:api_client/src/model/lineup_grid_dto.dart';
import 'package:api_client/src/model/lineup_player_dto.dart';
import 'package:api_client/src/model/login_dto.dart';
import 'package:api_client/src/model/man_of_the_match_dto.dart';
import 'package:api_client/src/model/match_competition_dto.dart';
import 'package:api_client/src/model/match_detail_dto.dart';
import 'package:api_client/src/model/match_event_dto.dart';
import 'package:api_client/src/model/match_form_dto.dart';
import 'package:api_client/src/model/match_lineups_dto.dart';
import 'package:api_client/src/model/match_page_dto.dart';
import 'package:api_client/src/model/match_preview_dto.dart';
import 'package:api_client/src/model/match_summary_dto.dart';
import 'package:api_client/src/model/match_timeline_dto.dart';
import 'package:api_client/src/model/matchmaking_ticket_dto.dart';
import 'package:api_client/src/model/me_dto.dart';
import 'package:api_client/src/model/meeting_dto.dart';
import 'package:api_client/src/model/motm_player_dto.dart';
import 'package:api_client/src/model/my_prediction_item_dto.dart';
import 'package:api_client/src/model/my_prediction_page_dto.dart';
import 'package:api_client/src/model/my_rank_dto.dart';
import 'package:api_client/src/model/penalties_dto.dart';
import 'package:api_client/src/model/play_state_battle_dto.dart';
import 'package:api_client/src/model/play_state_dto.dart';
import 'package:api_client/src/model/prediction_dto.dart';
import 'package:api_client/src/model/prediction_pick_dto.dart';
import 'package:api_client/src/model/prediction_score_breakdown_dto.dart';
import 'package:api_client/src/model/prediction_score_dto.dart';
import 'package:api_client/src/model/prediction_week_day_dto.dart';
import 'package:api_client/src/model/prediction_week_dto.dart';
import 'package:api_client/src/model/prediction_week_match_dto.dart';
import 'package:api_client/src/model/privacy_dto.dart';
import 'package:api_client/src/model/public_user_dto.dart';
import 'package:api_client/src/model/refresh_dto.dart';
import 'package:api_client/src/model/register_dto.dart';
import 'package:api_client/src/model/report_avatar_dto.dart';
import 'package:api_client/src/model/report_question_dto.dart';
import 'package:api_client/src/model/room_battle_started_dto.dart';
import 'package:api_client/src/model/room_invite_dto.dart';
import 'package:api_client/src/model/room_invites_dto.dart';
import 'package:api_client/src/model/room_segment_choice_dto.dart';
import 'package:api_client/src/model/room_segment_dto.dart';
import 'package:api_client/src/model/score_dto.dart';
import 'package:api_client/src/model/send_friend_request_dto.dart';
import 'package:api_client/src/model/session_info_dto.dart';
import 'package:api_client/src/model/squad_list_dto.dart';
import 'package:api_client/src/model/squad_player_dto.dart';
import 'package:api_client/src/model/submit_prediction_dto.dart';
import 'package:api_client/src/model/submitted_pick_dto.dart';
import 'package:api_client/src/model/team_dto.dart';
import 'package:api_client/src/model/team_form_dto.dart';
import 'package:api_client/src/model/team_lineup_dto.dart';
import 'package:api_client/src/model/team_standing_dto.dart';
import 'package:api_client/src/model/team_stat_dto.dart';
import 'package:api_client/src/model/update_battle_room_dto.dart';
import 'package:api_client/src/model/update_me_dto.dart';
import 'package:api_client/src/model/user_profile_dto.dart';
import 'package:api_client/src/model/user_search_page_dto.dart';
import 'package:api_client/src/model/visible_prediction_dto.dart';
import 'package:api_client/src/model/visible_prediction_page_dto.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

ReturnType deserialize<ReturnType, BaseType>(
  dynamic value,
  String targetType, {
  bool growable = true,
}) {
  switch (targetType) {
    case 'String':
      return '$value' as ReturnType;
    case 'int':
      return (value is int ? value : int.parse('$value')) as ReturnType;
    case 'bool':
      if (value is bool) {
        return value as ReturnType;
      }
      final valueString = '$value'.toLowerCase();
      return (valueString == 'true' || valueString == '1') as ReturnType;
    case 'double':
      return (value is double ? value : double.parse('$value')) as ReturnType;
    case 'AuthTokensDto':
      return AuthTokensDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AvatarReportCreatedDto':
      return AvatarReportCreatedDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BattleRoomDto':
      return BattleRoomDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BattleRoomMemberDto':
      return BattleRoomMemberDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BattleTopicCountsDto':
      return BattleTopicCountsDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BattleTopicDto':
      return BattleTopicDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'BattleTopicsDto':
      return BattleTopicsDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ChangePasswordDto':
      return ChangePasswordDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CompetitionDto':
      return CompetitionDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CompetitionListDto':
      return CompetitionListDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectedUserDto':
      return ConnectedUserDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ConnectedUserPageDto':
      return ConnectedUserPageDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateBattleRoomDto':
      return CreateBattleRoomDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DevSignInDto':
      return DevSignInDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DeviceDto':
      return DeviceDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'FriendPredictionDto':
      return FriendPredictionDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FriendPredictionPageDto':
      return FriendPredictionPageDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FriendRequestDto':
      return FriendRequestDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'FriendRequestPageDto':
      return FriendRequestPageDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'GoogleSignInDto':
      return GoogleSignInDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'HeadToHeadDto':
      return HeadToHeadDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IdentityDto':
      return IdentityDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'InviteFriendsToRoomDto':
      return InviteFriendsToRoomDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'InviteResultDto':
      return InviteResultDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'InviteResultsDto':
      return InviteResultsDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'JoinBattleRoomDto':
      return JoinBattleRoomDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'JoinMatchmakingDto':
      return JoinMatchmakingDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LeaderboardPageDto':
      return LeaderboardPageDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LeaderboardPeriodDto':
      return LeaderboardPeriodDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LeaderboardPeriodListDto':
      return LeaderboardPeriodListDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LeaderboardRowDto':
      return LeaderboardRowDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LineupGridDto':
      return LineupGridDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LineupPlayerDto':
      return LineupPlayerDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LoginDto':
      return LoginDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ManOfTheMatchDto':
      return ManOfTheMatchDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MatchCompetitionDto':
      return MatchCompetitionDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MatchDetailDto':
      return MatchDetailDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MatchEventDto':
      return MatchEventDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MatchFormDto':
      return MatchFormDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MatchLineupsDto':
      return MatchLineupsDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MatchPageDto':
      return MatchPageDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MatchPreviewDto':
      return MatchPreviewDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MatchSummaryDto':
      return MatchSummaryDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MatchTimelineDto':
      return MatchTimelineDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MatchmakingTicketDto':
      return MatchmakingTicketDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MeDto':
      return MeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MeetingDto':
      return MeetingDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MotmPlayerDto':
      return MotmPlayerDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MyPredictionItemDto':
      return MyPredictionItemDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MyPredictionPageDto':
      return MyPredictionPageDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MyRankDto':
      return MyRankDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PenaltiesDto':
      return PenaltiesDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PlayStateBattleDto':
      return PlayStateBattleDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PlayStateDto':
      return PlayStateDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PredictionDto':
      return PredictionDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PredictionPickDto':
      return PredictionPickDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PredictionScoreBreakdownDto':
      return PredictionScoreBreakdownDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PredictionScoreDto':
      return PredictionScoreDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PredictionWeekDayDto':
      return PredictionWeekDayDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PredictionWeekDto':
      return PredictionWeekDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PredictionWeekMatchDto':
      return PredictionWeekMatchDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PrivacyDto':
      return PrivacyDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PublicUserDto':
      return PublicUserDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RefreshDto':
      return RefreshDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RegisterDto':
      return RegisterDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ReportAvatarDto':
      return ReportAvatarDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReportQuestionDto':
      return ReportQuestionDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RoomBattleStartedDto':
      return RoomBattleStartedDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RoomInviteDto':
      return RoomInviteDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RoomInvitesDto':
      return RoomInvitesDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RoomSegmentChoiceDto':
      return RoomSegmentChoiceDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RoomSegmentDto':
      return RoomSegmentDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ScoreDto':
      return ScoreDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SendFriendRequestDto':
      return SendFriendRequestDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SessionInfoDto':
      return SessionInfoDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SquadListDto':
      return SquadListDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SquadPlayerDto':
      return SquadPlayerDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SubmitPredictionDto':
      return SubmitPredictionDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'SubmittedPickDto':
      return SubmittedPickDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TeamDto':
      return TeamDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TeamFormDto':
      return TeamFormDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TeamLineupDto':
      return TeamLineupDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TeamStandingDto':
      return TeamStandingDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TeamStatDto':
      return TeamStatDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'UpdateBattleRoomDto':
      return UpdateBattleRoomDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateMeDto':
      return UpdateMeDto.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'UserProfileDto':
      return UserProfileDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UserSearchPageDto':
      return UserSearchPageDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'VisiblePredictionDto':
      return VisiblePredictionDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'VisiblePredictionPageDto':
      return VisiblePredictionPageDto.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    default:
      RegExpMatch? match;

      if (value is List && (match = _regList.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toList(growable: growable)
            as ReturnType;
      }
      if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toSet()
            as ReturnType;
      }
      if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
        targetType = match![1]!.trim(); // ignore: parameter_assignments
        return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map(
                (dynamic v) => deserialize<BaseType, BaseType>(
                  v,
                  targetType,
                  growable: growable,
                ),
              ),
            )
            as ReturnType;
      }
      break;
  }
  throw Exception('Cannot deserialize');
}
