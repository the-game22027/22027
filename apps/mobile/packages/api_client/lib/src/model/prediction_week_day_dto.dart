//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/prediction_week_match_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'prediction_week_day_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PredictionWeekDayDto {
  /// Returns a new [PredictionWeekDayDto] instance.
  PredictionWeekDayDto({required this.date, required this.matches});

  /// Local date in the week's time zone, e.g. `2026-12-09`.
  @JsonKey(name: r'date', required: true, includeIfNull: false)
  final String date;

  @JsonKey(name: r'matches', required: true, includeIfNull: false)
  final List<PredictionWeekMatchDto> matches;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PredictionWeekDayDto &&
          other.date == date &&
          other.matches == matches;

  @override
  int get hashCode => date.hashCode + matches.hashCode;

  factory PredictionWeekDayDto.fromJson(Map<String, dynamic> json) =>
      _$PredictionWeekDayDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PredictionWeekDayDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
