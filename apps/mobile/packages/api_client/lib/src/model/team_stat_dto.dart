//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'team_stat_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TeamStatDto {
  /// Returns a new [TeamStatDto] instance.
  TeamStatDto({required this.away, required this.home, required this.key});

  @JsonKey(name: r'away', required: true, includeIfNull: false)
  final num away;

  @JsonKey(name: r'home', required: true, includeIfNull: false)
  final num home;

  /// `POSSESSION` (percent), `SHOTS`, `SHOTS_ON_TARGET` or `CORNERS`.
  @JsonKey(name: r'key', required: true, includeIfNull: false)
  final String key;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeamStatDto &&
          other.away == away &&
          other.home == home &&
          other.key == key;

  @override
  int get hashCode => away.hashCode + home.hashCode + key.hashCode;

  factory TeamStatDto.fromJson(Map<String, dynamic> json) =>
      _$TeamStatDtoFromJson(json);

  Map<String, dynamic> toJson() => _$TeamStatDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
