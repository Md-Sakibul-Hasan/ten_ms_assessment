import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../providers/notice_filter.dart';

/// Horizontally scrollable All/Unread/Exams/Classes filter chips.
///
/// Filtering is local and never triggers a request.
class NoticeFilterChips extends ConsumerWidget {
  const NoticeFilterChips({super.key});

  static const List<NoticeFilter> _filters = <NoticeFilter>[
    NoticeFilter.all,
    NoticeFilter.unread,
    NoticeFilter.exams,
    NoticeFilter.classes,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(noticeFilterControllerProvider);
    final controller = ref.read(noticeFilterControllerProvider.notifier);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          for (final filter in _filters)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: _FilterChip(
                label: _labelFor(filter),
                selected: selected == filter,
                onTap: () => controller.select(filter),
              ),
            ),
        ],
      ),
    );
  }

  String _labelFor(NoticeFilter filter) {
    return switch (filter) {
      NoticeFilter.all => 'notices.filterAll'.tr(),
      NoticeFilter.unread => 'notices.filterUnread'.tr(),
      NoticeFilter.exams => 'notices.category.exams'.tr(),
      NoticeFilter.classes => 'notices.category.classes'.tr(),
    };
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: selected ? scheme.primary : scheme.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
              ),
            ),
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected ? scheme.onPrimary : scheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
