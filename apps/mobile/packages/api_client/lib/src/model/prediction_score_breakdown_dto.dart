//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'prediction_score_breakdown_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PredictionScoreBreakdownDto {
  /// Returns a new [PredictionScoreBreakdownDto] instance.
  PredictionScoreBreakdownDto({
    required this.motmPoints,

    required this.points,

    required this.scorePoints,

    required this.tier,
  });

  /// Man of the Match points (DEC-95); null until the Man of the Match is decided.
  @JsonKey(name: r'motmPoints', required: true, includeIfNull: true)
  final num? motmPoints;

  @JsonKey(name: r'points', required: true, includeIfNull: false)
  final num points;

  /// Score points, doubled on the week's double (DEC-104).
  @JsonKey(name: r'scorePoints', required: true, includeIfNull: false)
  final num scorePoints;

  /// How the predicted score matched the final one (DEC-01).
  @JsonKey(
    name: r'tier',
    required: true,
    includeIfNull: false,
    unknownEnumValue: PredictionScoreBreakdownDtoTierEnum.unknownDefaultOpenApi,
  )
  final PredictionScoreBreakdownDtoTierEnum tier;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PredictionScoreBreakdownDto &&
          other.motmPoints == motmPoints &&
          other.points == points &&
          other.scorePoints == scorePoints &&
          other.tier == tier;

  @override
  int get hashCode =>
      (motmPoints == null ? 0 : motmPoints.hashCode) +
      points.hashCode +
      scorePoints.hashCode +
      tier.hashCode;

  factory PredictionScoreBreakdownDto.fromJson(Map<String, dynamic> json) =>
      _$PredictionScoreBreakdownDtoFromJson(json);

  Map<String, dynamic> toJson() => _$PredictionScoreBreakdownDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

/// How the predicted score matched the final one (DEC-01).
enum PredictionScoreBreakdownDtoTierEnum {
  @JsonValue(r'WRONG')
  WRONG(r'WRONG'),
  @JsonValue(r'EXACT_SCORE')
  EXACT_SCORE(r'EXACT_SCORE'),
  @JsonValue(r'WINNER_AND_GOAL_DIFFERENCE')
  WINNER_AND_GOAL_DIFFERENCE(r'WINNER_AND_GOAL_DIFFERENCE'),
  @JsonValue(r'WINNER_ONLY')
  WINNER_ONLY(r'WINNER_ONLY'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PredictionScoreBreakdownDtoTierEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
