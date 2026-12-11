import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notice_filter.g.dart';

/// Local list filter. Switching filters never triggers a network request.
enum NoticeFilter { all, unread, exams, classes, general }

@Riverpod(keepAlive: true)
class NoticeFilterController extends _$NoticeFilterController {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) {
    if (state == filter) return;
    state = filter;
  }
}
