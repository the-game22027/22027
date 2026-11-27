// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_invites_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RoomInvitesDtoCWProxy {
  RoomInvitesDto items(List<RoomInviteDto> items);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomInvitesDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomInvitesDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomInvitesDto call({List<RoomInviteDto> items});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfRoomInvitesDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfRoomInvitesDto.copyWith.fieldName(...)`
class _$RoomInvitesDtoCWProxyImpl implements _$RoomInvitesDtoCWProxy {
  const _$RoomInvitesDtoCWProxyImpl(this._value);

  final RoomInvitesDto _value;

  @override
  RoomInvitesDto items(List<RoomInviteDto> items) => this(items: items);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `RoomInvitesDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// RoomInvitesDto(...).copyWith(id: 12, name: "My name")
  /// ````
  RoomInvitesDto call({Object? items = const $CopyWithPlaceholder()}) {
    return RoomInvitesDto(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<RoomInviteDto>,
    );
  }
}

extension $RoomInvitesDtoCopyWith on RoomInvitesDto {
  /// Returns a callable class that can be used as follows: `instanceOfRoomInvitesDto.copyWith(...)` or like so:`instanceOfRoomInvitesDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RoomInvitesDtoCWProxy get copyWith => _$RoomInvitesDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomInvitesDto _$RoomInvitesDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RoomInvitesDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = RoomInvitesDto(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => RoomInviteDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RoomInvitesDtoToJson(RoomInvitesDto instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
