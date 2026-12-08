import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../providers/notice_filter.dart';
import '../providers/notice_selectors.dart';

/// All/Unread filter chips. Filtering is local and never triggers a request.
class NoticeFilterBar extends ConsumerWidget {
  const NoticeFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(noticeFilterControllerProvider);
    final unread = ref.watch(unreadCountProvider);
    final controller = ref.read(noticeFilterControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          _FilterChip(
            label: 'notices.filterAll'.tr(),
            selected: filter == NoticeFilter.all,
            onSelected: () => controller.select(NoticeFilter.all),
          ),
          const SizedBox(width: AppSpacing.sm),
          _FilterChip(
            label: unread > 0
                ? '${'notices.filterUnread'.tr()} ($unread)'
                : 'notices.filterUnread'.tr(),
            selected: filter == NoticeFilter.unread,
            onSelected: () => controller.select(NoticeFilter.unread),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: selected ? scheme.primary : scheme.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
    );
  }
}
