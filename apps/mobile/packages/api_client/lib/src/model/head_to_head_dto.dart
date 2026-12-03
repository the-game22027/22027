//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/meeting_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'head_to_head_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class HeadToHeadDto {
  /// Returns a new [HeadToHeadDto] instance.
  HeadToHeadDto({
    required this.awayWins,

    required this.draws,

    required this.homeWins,

    required this.meetings,
  });

  @JsonKey(name: r'awayWins', required: true, includeIfNull: false)
  final num awayWins;

  @JsonKey(name: r'draws', required: true, includeIfNull: false)
  final num draws;

  @JsonKey(name: r'homeWins', required: true, includeIfNull: false)
  final num homeWins;

  /// Newest first.
  @JsonKey(name: r'meetings', required: true, includeIfNull: false)
  final List<MeetingDto> meetings;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HeadToHeadDto &&
          other.awayWins == awayWins &&
          other.draws == draws &&
          other.homeWins == homeWins &&
          other.meetings == meetings;

  @override
  int get hashCode =>
      awayWins.hashCode +
      draws.hashCode +
      homeWins.hashCode +
      meetings.hashCode;

  factory HeadToHeadDto.fromJson(Map<String, dynamic> json) =>
      _$HeadToHeadDtoFromJson(json);

  Map<String, dynamic> toJson() => _$HeadToHeadDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
