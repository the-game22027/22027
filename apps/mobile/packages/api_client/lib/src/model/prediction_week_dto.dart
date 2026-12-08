//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/prediction_week_day_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'prediction_week_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PredictionWeekDto {
  /// Returns a new [PredictionWeekDto] instance.
  PredictionWeekDto({
    required this.days,

    required this.doubleMatchId,

    required this.lastDay,

    required this.serverTime,

    required this.timezone,

    required this.today,

    required this.weekStartsOn,
  });

  /// Every day from `weekStartsOn` to `lastDay`, empty days included; matches in kickoff order.
  @JsonKey(name: r'days', required: true, includeIfNull: false)
  final List<PredictionWeekDayDto> days;

  /// The match holding the double of the week that holds today.
  @JsonKey(name: r'doubleMatchId', required: true, includeIfNull: true)
  final String? doubleMatchId;

  /// Tomorrow: nothing after it is shown or predictable.
  @JsonKey(name: r'lastDay', required: true, includeIfNull: false)
  final String lastDay;

  @JsonKey(name: r'serverTime', required: true, includeIfNull: false)
  final String serverTime;

  @JsonKey(name: r'timezone', required: true, includeIfNull: false)
  final String timezone;

  @JsonKey(name: r'today', required: true, includeIfNull: false)
  final String today;

  @JsonKey(name: r'weekStartsOn', required: true, includeIfNull: false)
  final String weekStartsOn;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PredictionWeekDto &&
          other.days == days &&
          other.doubleMatchId == doubleMatchId &&
          other.lastDay == lastDay &&
          other.serverTime == serverTime &&
          other.timezone == timezone &&
          other.today == today &&
          other.weekStartsOn == weekStartsOn;

  @override
  int get hashCode =>
      days.hashCode +
      (doubleMatchId == null ? 0 : doubleMatchId.hashCode) +
      lastDay.hashCode +
      serverTime.hashCode +
      timezone.hashCode +
      today.hashCode +
      weekStartsOn.hashCode;

  factory PredictionWeekDto.fromJson(Map<String, dynamic> json) =>
      _$PredictionWeekDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PredictionWeekDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
