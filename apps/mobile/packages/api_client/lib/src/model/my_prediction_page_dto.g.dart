// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_prediction_page_dto.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MyPredictionPageDtoCWProxy {
  MyPredictionPageDto items(List<MyPredictionItemDto> items);

  MyPredictionPageDto nextCursor(String? nextCursor);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MyPredictionPageDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MyPredictionPageDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MyPredictionPageDto call({
    List<MyPredictionItemDto> items,
    String? nextCursor,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMyPredictionPageDto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMyPredictionPageDto.copyWith.fieldName(...)`
class _$MyPredictionPageDtoCWProxyImpl implements _$MyPredictionPageDtoCWProxy {
  const _$MyPredictionPageDtoCWProxyImpl(this._value);

  final MyPredictionPageDto _value;

  @override
  MyPredictionPageDto items(List<MyPredictionItemDto> items) =>
      this(items: items);

  @override
  MyPredictionPageDto nextCursor(String? nextCursor) =>
      this(nextCursor: nextCursor);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MyPredictionPageDto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MyPredictionPageDto(...).copyWith(id: 12, name: "My name")
  /// ````
  MyPredictionPageDto call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return MyPredictionPageDto(
      items: items == const $CopyWithPlaceholder()
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<MyPredictionItemDto>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $MyPredictionPageDtoCopyWith on MyPredictionPageDto {
  /// Returns a callable class that can be used as follows: `instanceOfMyPredictionPageDto.copyWith(...)` or like so:`instanceOfMyPredictionPageDto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MyPredictionPageDtoCWProxy get copyWith =>
      _$MyPredictionPageDtoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MyPredictionPageDto _$MyPredictionPageDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MyPredictionPageDto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = MyPredictionPageDto(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map(
                (e) => MyPredictionItemDto.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MyPredictionPageDtoToJson(
  MyPredictionPageDto instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
