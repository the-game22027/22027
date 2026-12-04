//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:api_client/src/model/lineup_grid_dto.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';

part 'lineup_player_dto.g.dart';

@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LineupPlayerDto {
  /// Returns a new [LineupPlayerDto] instance.
  LineupPlayerDto({
    required this.grid,

    required this.name,

    required this.playerId,

    required this.position,

    required this.rating,

    required this.shirtNumber,
  });

  /// Place on the pitch, keeper on row 1; null for the bench.
  @JsonKey(name: r'grid', required: true, includeIfNull: true)
  final LineupGridDto? grid;

  @JsonKey(name: r'name', required: true, includeIfNull: false)
  final String name;

  @JsonKey(name: r'playerId', required: true, includeIfNull: false)
  final String playerId;

  /// `GK`, `DF`, `MF`, `FW`, or null.
  @JsonKey(name: r'position', required: true, includeIfNull: true)
  final String? position;

  /// The provider's match rating, 0-10; null before the player has one.
  @JsonKey(name: r'rating', required: true, includeIfNull: true)
  final num? rating;

  @JsonKey(name: r'shirtNumber', required: true, includeIfNull: true)
  final num? shirtNumber;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LineupPlayerDto &&
          other.grid == grid &&
          other.name == name &&
          other.playerId == playerId &&
          other.position == position &&
          other.rating == rating &&
          other.shirtNumber == shirtNumber;

  @override
  int get hashCode =>
      (grid == null ? 0 : grid.hashCode) +
      name.hashCode +
      playerId.hashCode +
      (position == null ? 0 : position.hashCode) +
      (rating == null ? 0 : rating.hashCode) +
      (shirtNumber == null ? 0 : shirtNumber.hashCode);

  factory LineupPlayerDto.fromJson(Map<String, dynamic> json) =>
      _$LineupPlayerDtoFromJson(json);

  Map<String, dynamic> toJson() => _$LineupPlayerDtoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }
}
