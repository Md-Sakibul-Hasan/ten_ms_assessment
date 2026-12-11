import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../providers/notice_filter.dart';
import '../providers/notice_selectors.dart';

/// Horizontally scrollable All/Unread/Category filter chips.
///
/// Filtering is local and never triggers a request. The Unread chip carries a
/// numeric badge backed by the optimistic [unreadCountProvider], so it counts
/// down as soon as a notice is opened.
class NoticeFilterChips extends ConsumerWidget {
  const NoticeFilterChips({super.key});

  static const List<NoticeFilter> _filters = <NoticeFilter>[
    NoticeFilter.all,
    NoticeFilter.unread,
    NoticeFilter.exams,
    NoticeFilter.classes,
    NoticeFilter.general,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(noticeFilterControllerProvider);
    final unread = ref.watch(unreadCountProvider);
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
              padding: const EdgeInsets.only(left: AppSpacing.sm),
              child: _FilterChip(
                label: _labelFor(filter),
                selected: selected == filter,
                badgeCount: filter == NoticeFilter.unread && unread > 0
                    ? unread
                    : null,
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
      NoticeFilter.general => 'notices.category.general'.tr(),
    };
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  final String label;
  final bool selected;
  final int? badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final badgeColor = selected ? scheme.onPrimary : scheme.primary;
    final badgeTextColor = selected ? scheme.primary : scheme.onPrimary;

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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: selected
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (badgeCount != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Container(
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusPill,
                      ),
                    ),
                    child: Text(
                      _formatCount(context, badgeCount!),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: badgeTextColor,
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatCount(BuildContext context, int count) {
    final text = count > 99 ? '99+' : '$count';
    if (context.locale.languageCode != 'bn') return text;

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
    return text.replaceAllMapped(
      RegExp(r'\d'),
      (match) => banglaDigits[int.parse(match.group(0)!)],
    );
  }
}
