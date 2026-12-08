import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'expanded_notice.g.dart';

/// Id of the notice currently expanded in place, or `null` when collapsed.
///
/// Only one notice can be expanded at a time, matching the single-screen
/// "open in place" interaction.
@Riverpod(keepAlive: true)
class ExpandedNoticeController extends _$ExpandedNoticeController {
  @override
  String? build() => null;

  void toggle(String id) {
    state = state == id ? null : id;
  }

  void collapse() {
    state = null;
  }
}
