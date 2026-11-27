// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_result_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InviteResultDtoCWProxy {
  InviteResultDto result(InviteResultDtoResultEnum result);

  InviteResultDto userId(String userId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InviteResultDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InviteResultDto(...).copyWith(id: 12, name: "My name")
  /// ````
  InviteResultDto call({InviteResultDtoResultEnum result, String userId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfInviteResultDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfInviteResultDto.copyWith.fieldName(...)`
class _$InviteResultDtoCWProxyImpl implements _$InviteResultDtoCWProxy {
  const _$InviteResultDtoCWProxyImpl(this._value);

  final InviteResultDto _value;

  @override
  InviteResultDto result(InviteResultDtoResultEnum result) =>
      this(result: result);

  @override
  InviteResultDto userId(String userId) => this(userId: userId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InviteResultDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InviteResultDto(...).copyWith(id: 12, name: "My name")
  /// ````
  InviteResultDto call({
    Object? result = const $CopyWithPlaceholder(),
    Object? userId = const $CopyWithPlaceholder(),
  }) {
    return InviteResultDto(
      result: result == const $CopyWithPlaceholder()
          ? _value.result
          // ignore: cast_nullable_to_non_nullable
          : result as InviteResultDtoResultEnum,
      userId: userId == const $CopyWithPlaceholder()
          ? _value.userId
          // ignore: cast_nullable_to_non_nullable
          : userId as String,
    );
  }
}

extension $InviteResultDtoCopyWith on InviteResultDto {
  /// Returns a callable class that can be used as follows: `instanceOfInviteResultDto.copyWith(...)` or like so:`instanceOfInviteResultDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InviteResultDtoCWProxy get copyWith => _$InviteResultDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteResultDto _$InviteResultDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InviteResultDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['result', 'userId']);
      final val = InviteResultDto(
        result: $checkedConvert(
          'result',
          (v) => $enumDecode(
            _$InviteResultDtoResultEnumEnumMap,
            v,
            unknownValue: InviteResultDtoResultEnum.unknownDefaultOpenApi,
          ),
        ),
        userId: $checkedConvert('userId', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$InviteResultDtoToJson(InviteResultDto instance) =>
    <String, dynamic>{
      'result': _$InviteResultDtoResultEnumEnumMap[instance.result]!,
      'userId': instance.userId,
    };

const _$InviteResultDtoResultEnumEnumMap = {
  InviteResultDtoResultEnum.INVITED: 'INVITED',
  InviteResultDtoResultEnum.ALREADY_INVITED: 'ALREADY_INVITED',
  InviteResultDtoResultEnum.ALREADY_MEMBER: 'ALREADY_MEMBER',
  InviteResultDtoResultEnum.NOT_AVAILABLE: 'NOT_AVAILABLE',
  InviteResultDtoResultEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
