import 'package:flutter_test/flutter_test.dart';
import 'package:ten_ms_assessment/features/notices/data/models/notice_model.dart';
import 'package:ten_ms_assessment/features/notices/domain/entities/notice_category.dart';

void main() {
  const json = <String, dynamic>{
    'id': 'n_001',
    'category': 'classes',
    'title_en': 'Class rescheduled',
    'title_bn': 'ক্লাসের সময় পরিবর্তন',
    'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
    'body_bn': 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
    'published_at': '09:45:00',
    'is_read': false,
    'attachment_url': 'https://example.com/notes.pdf',
  };

  test('deserializes JSON into camelCase fields', () {
    final model = NoticeModel.fromJson(json);

    expect(model.id, 'n_001');
    expect(model.titleEn, 'Class rescheduled');
    expect(model.attachmentUrl, 'https://example.com/notes.pdf');
    expect(model.isRead, isFalse);
  });

  test('serializes back to the API shape', () {
    final encoded = NoticeModel.fromJson(json).toJson();

    expect(encoded['title_en'], 'Class rescheduled');
    expect(encoded['published_at'], '09:45:00');
    expect(encoded['is_read'], isFalse);
    expect(encoded['attachment_url'], 'https://example.com/notes.pdf');
  });

  test('supports copyWith', () {
    final model = NoticeModel.fromJson(json);
    final read = model.copyWith(isRead: true);

    expect(read.isRead, isTrue);
    expect(model.isRead, isFalse);
  });

  test('maps to a JSON-free domain entity', () {
    final model = NoticeModel.fromJson(json);
    final entity = model.toEntity();

    expect(entity.category, NoticeCategory.classes);
    expect(entity.titleEn, model.titleEn);
    expect(entity.attachmentUrl, model.attachmentUrl);
  });

  test('handles a missing optional attachment URL', () {
    final withoutAttachment = Map<String, dynamic>.from(json)
      ..remove('attachment_url');
    final model = NoticeModel.fromJson(withoutAttachment);

    expect(model.attachmentUrl, isNull);
    expect(model.toEntity().attachmentUrl, isNull);
  });

  test('round-trips through the domain entity', () {
    final model = NoticeModel.fromJson(json);

    expect(NoticeModel.fromEntity(model.toEntity()), model);
  });
}
