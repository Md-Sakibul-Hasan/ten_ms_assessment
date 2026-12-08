import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice_category.dart';

part 'notice.freezed.dart';

/// A notice shown on the board.
///
/// Both languages are kept on the entity so the presentation layer can pick
/// the right one for the active locale. It carries no JSON annotations so the
/// domain stays independent of the wire format.
@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? attachmentUrl,
  }) = _Notice;
}
