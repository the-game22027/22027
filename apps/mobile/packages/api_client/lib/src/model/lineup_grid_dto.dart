//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'lineup_grid_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LineupGridDto {
  /// Returns a new [LineupGridDto] instance.
  LineupGridDto({required this.column, required this.row});

  @JsonKey(name: r'column', required: true, includeIfNull: false)
  final num column;

  @JsonKey(name: r'row', required: true, includeIfNull: false)
  final num row;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LineupGridDto && other.column == column && other.row == row;

  @override
  int get hashCode => column.hashCode + row.hashCode;

  factory LineupGridDto.fromJson(Map<String, dynamic> json) =>
      _$LineupGridDtoFromJson(json);

  Map<String, dynamic> toJson() => _$LineupGridDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
