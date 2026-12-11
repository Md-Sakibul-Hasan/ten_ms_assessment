import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';

/// Formats notice timestamps into human-readable, locale-aware relative time.
///
/// Accepted timestamp shapes:
/// * ISO-8601 / date-time strings, e.g. `2026-12-11T09:45:00Z`
/// * Time-only strings, e.g. `09:45:00` (combined with today's local date)
///
/// Time-only values more than an hour ahead of the current time are treated as
/// the previous day's occurrence. Without that fallback, a mock list containing
/// only times can look entirely "just now" when the app is opened early in the
/// day.
///
/// All calculations use the device's local time and timezone. The localized
/// labels come from the `notices.time.*` keys in the translation files.
abstract final class RelativeTimeFormatter {
  static const Duration _minute = Duration(minutes: 1);
  static const Duration _hour = Duration(hours: 1);
  static const Duration _futureTimeOnlyTolerance = Duration(hours: 1);

  static final RegExp _timeOnly = RegExp(
    r'^(\d{1,2}):(\d{2})(?::(\d{2}))?(?:\.\d+)?$',
  );

  static String format(
    String timestamp, {
    required Locale locale,
    DateTime? now,
  }) {
    final reference = (now ?? DateTime.now()).toLocal();
    final parsed = _parse(timestamp, reference);

    if (parsed == null) return timestamp;

    final publishedAt = parsed.toLocal();
    final elapsed = reference.difference(publishedAt);

    if (publishedAt.isAfter(reference) || elapsed < _minute) {
      return 'notices.time.justNow'.tr();
    }

    if (_isSameCalendarDay(publishedAt, reference)) {
      if (elapsed < _hour) {
        return 'notices.time.minutesAgo'.tr(
          namedArgs: {'count': _localizeNumber(elapsed.inMinutes, locale)},
        );
      }

      return 'notices.time.hoursAgo'.tr(
        namedArgs: {'count': _localizeNumber(elapsed.inHours, locale)},
      );
    }

    final dayDifference = _calendarDaysBetween(publishedAt, reference);

    if (dayDifference == 1) {
      return 'notices.time.yesterday'.tr();
    }

    if (dayDifference < 7) {
      return 'notices.time.daysAgo'.tr(
        namedArgs: {'count': _localizeNumber(dayDifference, locale)},
      );
    }

    return DateFormat('d MMM yyyy', locale.toLanguageTag()).format(publishedAt);
  }

  static DateTime? _parse(String timestamp, DateTime reference) {
    final raw = timestamp.trim();
    if (raw.isEmpty) return null;

    final parsed = DateTime.tryParse(raw);
    if (parsed != null) return parsed;

    final match = _timeOnly.firstMatch(raw);
    if (match == null) return null;

    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final second = int.tryParse(match.group(3) ?? '') ?? 0;

    if (hour > 23 || minute > 59 || second > 59) return null;

    final timeOnly = DateTime(
      reference.year,
      reference.month,
      reference.day,
      hour,
      minute,
      second,
    );

    if (timeOnly.difference(reference) > _futureTimeOnlyTolerance) {
      return DateTime(
        reference.year,
        reference.month,
        reference.day - 1,
        hour,
        minute,
        second,
      );
    }

    return timeOnly;
  }

  static bool _isSameCalendarDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static int _calendarDaysBetween(DateTime from, DateTime to) {
    final fromDate = DateTime.utc(from.year, from.month, from.day);
    final toDate = DateTime.utc(to.year, to.month, to.day);
    return toDate.difference(fromDate).inDays;
  }

  static String _localizeNumber(int value, Locale locale) {
    final digits = value.toString();
    if (locale.languageCode != 'bn') return digits;

    const banglaDigits = <String>[
      '০',
      '১',
      '২',
      '৩',
      '৪',
      '৫',
      '৬',
      '৭',
      '৮',
      '৯',
    ];
    return digits.replaceAllMapped(
      RegExp(r'\d'),
      (match) => banglaDigits[int.parse(match.group(0)!)],
    );
  }
}
