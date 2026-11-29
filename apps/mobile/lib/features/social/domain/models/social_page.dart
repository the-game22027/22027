import 'package:freezed_annotation/freezed_annotation.dart';

part 'social_page.freezed.dart';

/// One cursor-paged slice of a social list (API §1). [nextCursor] is opaque; `null` means the
/// last page.
@freezed
abstract class SocialPage<T> with _$SocialPage<T> {
  const SocialPage._();

  const factory SocialPage({
    required List<T> items,
    required String? nextCursor,
  }) = _SocialPage<T>;

  bool get hasMorePages => nextCursor != null;
}
