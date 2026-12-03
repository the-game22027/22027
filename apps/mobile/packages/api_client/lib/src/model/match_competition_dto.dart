//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'match_competition_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MatchCompetitionDto {
  /// Returns a new [MatchCompetitionDto] instance.
  MatchCompetitionDto({
    required this.code,

    this.emblemUrl,

    required this.id,

    required this.name,
  });

  @JsonKey(name: r'code', required: true, includeIfNull: false)
  final String code;

  /// The league logo; absent or null when the provider has none.
  @JsonKey(name: r'emblemUrl', required: false, includeIfNull: false)
  final String? emblemUrl;

  @JsonKey(name: r'id', required: true, includeIfNull: false)
  final String id;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MatchCompetitionDto &&
          other.code == code &&
          other.emblemUrl == emblemUrl &&
          other.id == id &&
          other.name == name;

  @override
  int get hashCode =>
      code.hashCode +
      (emblemUrl == null ? 0 : emblemUrl.hashCode) +
      id.hashCode +
      name.hashCode;

  factory MatchCompetitionDto.fromJson(Map<String, dynamic> json) =>
      _$MatchCompetitionDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MatchCompetitionDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
