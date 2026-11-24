//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/battle_topic_counts_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'battle_topic_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BattleTopicDto {
  /// Returns a new [BattleTopicDto] instance.
  BattleTopicDto({
    required this.counts,

    required this.name,

    required this.slug,
  });

  @JsonKey(name: r'counts', required: true, includeIfNull: false)
  final BattleTopicCountsDto counts;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'slug', required: true, includeIfNull: false)
  final String slug;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BattleTopicDto &&
          other.counts == counts &&
          other.name == name &&
          other.slug == slug;

  @override
  int get hashCode => counts.hashCode + name.hashCode + slug.hashCode;

  factory BattleTopicDto.fromJson(Map<String, dynamic> json) =>
      _$BattleTopicDtoFromJson(json);

  Map<String, dynamic> toJson() => _$BattleTopicDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
