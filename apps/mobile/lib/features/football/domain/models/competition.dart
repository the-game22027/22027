import 'package:freezed_annotation/freezed_annotation.dart';

part 'competition.freezed.dart';

/// A competition the server covers, for example a league or the World Cup.
@freezed
abstract class Competition with _$Competition {
  const factory Competition({
    required String id,
    required String code,
    required String name,

    /// For example `LEAGUE` or `CUP`; kept as text because the API leaves it open.
    required String type,
    required String? countryCode,
    required bool isNationalTeams,
  }) = _Competition;
}
