/// Categories a notice can belong to.
enum NoticeCategory {
  classes,
  general,
  exams;

  /// Parses an API value, falling back to [general] for unknown categories.
  static NoticeCategory fromValue(String value) {
    return NoticeCategory.values.firstWhere(
      (category) => category.name == value,
      orElse: () => NoticeCategory.general,
    );
  }
}
