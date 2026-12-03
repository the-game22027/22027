//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'motm_player_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MotmPlayerDto {
  /// Returns a new [MotmPlayerDto] instance.
  MotmPlayerDto({
    required this.name,

    required this.playerId,

    required this.rating,

    required this.side,
  });

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'playerId', required: true, includeIfNull: false)
  final String playerId;

  @JsonKey(name: r'rating', required: true, includeIfNull: false)
  final num rating;

  @JsonKey(
    name: r'side',
    required: true,
    includeIfNull: false,
    unknownEnumValue: MotmPlayerDtoSideEnum.unknownDefaultOpenApi,
  )
  final MotmPlayerDtoSideEnum side;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MotmPlayerDto &&
          other.name == name &&
          other.playerId == playerId &&
          other.rating == rating &&
          other.side == side;

  @override
  int get hashCode =>
      name.hashCode + playerId.hashCode + rating.hashCode + side.hashCode;

  factory MotmPlayerDto.fromJson(Map<String, dynamic> json) =>
      _$MotmPlayerDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MotmPlayerDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}

enum MotmPlayerDtoSideEnum {
  @JsonValue(r'HOME')
  HOME(r'HOME'),
  @JsonValue(r'AWAY')
  AWAY(r'AWAY'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MotmPlayerDtoSideEnum(this.value);

  final String value;

  @override
  String toString() => value;
}
