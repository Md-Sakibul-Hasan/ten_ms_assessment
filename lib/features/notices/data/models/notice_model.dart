import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';

part 'notice_model.freezed.dart';
part 'notice_model.g.dart';

/// Data-transfer representation of a notice from the mock API.
///
/// It mirrors the JSON keys and is mapped to the domain [Notice] entity so the
/// rest of the app is insulated from the wire format.
///
/// Sample serialization:
/// ```dart
/// final model = NoticeModel.fromJson({
///   'id': 'n_001',
///   'category': 'classes',
///   'title_en': 'Class rescheduled',
///   'title_bn': 'ক্লাসের সময় পরিবর্তন',
///   'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
///   'body_bn': 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
///   'published_at': '09:45:00',
///   'is_read': false,
///   'attachment_url': 'https://example.com/notes.pdf',
/// });
///
/// final Notice notice = model.toEntity();
/// final Map<String, dynamic> json = model.toJson();
/// ```
@freezed
abstract class NoticeModel with _$NoticeModel {
  const NoticeModel._();

  const factory NoticeModel({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required String publishedAt,
    @JsonKey(name: 'is_read') @Default(false) bool isRead,
    @JsonKey(name: 'attachment_url') String? attachmentUrl,
  }) = _NoticeModel;

  factory NoticeModel.fromJson(Map<String, dynamic> json) =>
      _$NoticeModelFromJson(json);

  /// Builds a data model from a domain entity (used when writing data).
  factory NoticeModel.fromEntity(Notice notice) => NoticeModel(
    id: notice.id,
    category: notice.category.name,
    titleEn: notice.titleEn,
    titleBn: notice.titleBn,
    bodyEn: notice.bodyEn,
    bodyBn: notice.bodyBn,
    publishedAt: notice.publishedAt,
    isRead: notice.isRead,
    attachmentUrl: notice.attachmentUrl,
  );

  /// Converts this wire model into the JSON-free domain entity.
  Notice toEntity() => Notice(
    id: id,
    category: NoticeCategory.fromValue(category),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isRead,
    attachmentUrl: attachmentUrl,
  );
}
