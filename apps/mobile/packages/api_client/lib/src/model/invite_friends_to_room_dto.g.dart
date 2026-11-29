// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_friends_to_room_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InviteFriendsToRoomDtoCWProxy {
  InviteFriendsToRoomDto userIds(List<String> userIds);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InviteFriendsToRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InviteFriendsToRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  InviteFriendsToRoomDto call({List<String> userIds});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfInviteFriendsToRoomDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfInviteFriendsToRoomDto.copyWith.fieldName(...)`
class _$InviteFriendsToRoomDtoCWProxyImpl
    implements _$InviteFriendsToRoomDtoCWProxy {
  const _$InviteFriendsToRoomDtoCWProxyImpl(this._value);

  final InviteFriendsToRoomDto _value;

  @override
  InviteFriendsToRoomDto userIds(List<String> userIds) =>
      this(userIds: userIds);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InviteFriendsToRoomDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InviteFriendsToRoomDto(...).copyWith(id: 12, name: "My name")
  /// ````
  InviteFriendsToRoomDto call({
    Object? userIds = const $CopyWithPlaceholder(),
  }) {
    return InviteFriendsToRoomDto(
      userIds: userIds == const $CopyWithPlaceholder()
          ? _value.userIds
          // ignore: cast_nullable_to_non_nullable
          : userIds as List<String>,
    );
  }
}

extension $InviteFriendsToRoomDtoCopyWith on InviteFriendsToRoomDto {
  /// Returns a callable class that can be used as follows: `instanceOfInviteFriendsToRoomDto.copyWith(...)` or like so:`instanceOfInviteFriendsToRoomDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InviteFriendsToRoomDtoCWProxy get copyWith =>
      _$InviteFriendsToRoomDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteFriendsToRoomDto _$InviteFriendsToRoomDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('InviteFriendsToRoomDto', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['userIds']);
  final val = InviteFriendsToRoomDto(
    userIds: $checkedConvert(
      'userIds',
      (v) => (v as List<dynamic>).map((e) => e as String).toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$InviteFriendsToRoomDtoToJson(
  InviteFriendsToRoomDto instance,
) => <String, dynamic>{'userIds': instance.userIds};
