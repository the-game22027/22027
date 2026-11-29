// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_results_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$InviteResultsDtoCWProxy {
  InviteResultsDto results(List<InviteResultDto> results);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InviteResultsDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InviteResultsDto(...).copyWith(id: 12, name: "My name")
  /// ````
  InviteResultsDto call({List<InviteResultDto> results});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfInviteResultsDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfInviteResultsDto.copyWith.fieldName(...)`
class _$InviteResultsDtoCWProxyImpl implements _$InviteResultsDtoCWProxy {
  const _$InviteResultsDtoCWProxyImpl(this._value);

  final InviteResultsDto _value;

  @override
  InviteResultsDto results(List<InviteResultDto> results) =>
      this(results: results);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `InviteResultsDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// InviteResultsDto(...).copyWith(id: 12, name: "My name")
  /// ````
  InviteResultsDto call({Object? results = const $CopyWithPlaceholder()}) {
    return InviteResultsDto(
      results: results == const $CopyWithPlaceholder()
          ? _value.results
          // ignore: cast_nullable_to_non_nullable
          : results as List<InviteResultDto>,
    );
  }
}

extension $InviteResultsDtoCopyWith on InviteResultsDto {
  /// Returns a callable class that can be used as follows: `instanceOfInviteResultsDto.copyWith(...)` or like so:`instanceOfInviteResultsDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$InviteResultsDtoCWProxy get copyWith => _$InviteResultsDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteResultsDto _$InviteResultsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('InviteResultsDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['results']);
      final val = InviteResultsDto(
        results: $checkedConvert(
          'results',
          (v) => (v as List<dynamic>)
              .map((e) => InviteResultDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$InviteResultsDtoToJson(InviteResultsDto instance) =>
    <String, dynamic>{
      'results': instance.results.map((e) => e.toJson()).toList(),
    };
