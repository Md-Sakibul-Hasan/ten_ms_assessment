import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

import '../../domain/entities/notice.dart';

/// Locale-aware accessors for the bilingual [Notice] entity.
extension NoticeLocalization on Notice {
  String localizedTitle(BuildContext context) =>
      context.locale.languageCode == 'bn' ? titleBn : titleEn;

  String localizedBody(BuildContext context) =>
      context.locale.languageCode == 'bn' ? bodyBn : bodyEn;

  /// `09:45:00` -> `09:45`; leaves unexpected values untouched.
  String get displayTime {
    final parts = publishedAt.split(':');
    if (parts.length >= 2) return '${parts[0]}:${parts[1]}';
    return publishedAt;
  }

  /// File name from [attachmentUrl], used for the attachment chip.
  String get attachmentFileName {
    final url = attachmentUrl;
    if (url == null) return '';
    final segments = Uri.tryParse(url)?.pathSegments ?? const <String>[];
    return segments.isEmpty ? url : segments.last;
  }
}
