//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/prediction_dto.dart';
import 'package:api_client/src/model/match_summary_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'prediction_week_match_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PredictionWeekMatchDto {
  /// Returns a new [PredictionWeekMatchDto] instance.
  PredictionWeekMatchDto({required this.match, required this.prediction});

  @JsonKey(name: r'match', required: true, includeIfNull: false)
  final MatchSummaryDto match;

  @JsonKey(name: r'prediction', required: true, includeIfNull: true)
  final PredictionDto? prediction;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PredictionWeekMatchDto &&
          other.match == match &&
          other.prediction == prediction;

  @override
  int get hashCode =>
      match.hashCode + (prediction == null ? 0 : prediction.hashCode);

  factory PredictionWeekMatchDto.fromJson(Map<String, dynamic> json) =>
      _$PredictionWeekMatchDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PredictionWeekMatchDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
