//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/my_prediction_item_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'my_prediction_page_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MyPredictionPageDto {
  /// Returns a new [MyPredictionPageDto] instance.
  MyPredictionPageDto({required this.items, required this.nextCursor});

  @JsonKey(name: r'items', required: true, includeIfNull: false)
  final List<MyPredictionItemDto> items;

  @JsonKey(name: r'nextCursor', required: true, includeIfNull: true)
  final String? nextCursor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MyPredictionPageDto &&
          other.items == items &&
          other.nextCursor == nextCursor;

  @override
  int get hashCode =>
      items.hashCode + (nextCursor == null ? 0 : nextCursor.hashCode);

  factory MyPredictionPageDto.fromJson(Map<String, dynamic> json) =>
      _$MyPredictionPageDtoFromJson(json);

  Map<String, dynamic> toJson() => _$MyPredictionPageDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
