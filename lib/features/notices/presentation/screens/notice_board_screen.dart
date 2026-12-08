import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/theme_mode_provider.dart';
import '../../domain/entities/notice.dart';
import '../providers/expanded_notice.dart';
import '../providers/notice_controller.dart';
import '../providers/notice_filter.dart';
import '../providers/notice_selectors.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_filter_bar.dart';
import '../widgets/notice_states.dart';
import '../widgets/unread_badge.dart';

enum _AppMenuAction { toggleLanguage, themeSystem, themeLight, themeDark }

/// The single notice-board screen: filters, list, and all read interactions.
class NoticeBoardScreen extends ConsumerWidget {
  const NoticeBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visible = ref.watch(visibleNoticesProvider);
    final unread = ref.watch(unreadCountProvider);
    final filter = ref.watch(noticeFilterControllerProvider);
    final expandedId = ref.watch(expandedNoticeControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('notices.title'.tr()),
            if (unread > 0) ...[
              const SizedBox(width: AppSpacing.sm),
              UnreadBadge(count: unread),
            ],
          ],
        ),
        actions: [
          IconButton(
            onPressed: unread > 0 ? () => _markAllRead(context, ref) : null,
            tooltip: 'notices.markAllRead'.tr(),
            icon: const Icon(Icons.done_all_rounded),
          ),
          PopupMenuButton<_AppMenuAction>(
            tooltip: 'settings.theme'.tr(),
            onSelected: (action) => _onMenuAction(context, ref, action),
            itemBuilder: (context) {
              final isBn = context.locale.languageCode == 'bn';
              return <PopupMenuEntry<_AppMenuAction>>[
                PopupMenuItem<_AppMenuAction>(
                  value: _AppMenuAction.toggleLanguage,
                  child: Row(
                    children: [
                      const Icon(Icons.translate_rounded, size: 20),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(child: Text('settings.language'.tr())),
                      Text(
                        isBn
                            ? 'settings.english'.tr()
                            : 'settings.bengali'.tr(),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                CheckedPopupMenuItem<_AppMenuAction>(
                  value: _AppMenuAction.themeSystem,
                  checked: themeMode == ThemeMode.system,
                  child: Text('settings.system'.tr()),
                ),
                CheckedPopupMenuItem<_AppMenuAction>(
                  value: _AppMenuAction.themeLight,
                  checked: themeMode == ThemeMode.light,
                  child: Text('settings.light'.tr()),
                ),
                CheckedPopupMenuItem<_AppMenuAction>(
                  value: _AppMenuAction.themeDark,
                  checked: themeMode == ThemeMode.dark,
                  child: Text('settings.dark'.tr()),
                ),
              ];
            },
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const NoticeFilterBar(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _refresh(context, ref),
                child: visible.when(
                  data: (notices) {
                    if (notices.isEmpty) {
                      return NoticeEmptyState(
                        isUnreadFilter: filter == NoticeFilter.unread,
                      );
                    }
                    return ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.xxl,
                      ),
                      itemCount: notices.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final notice = notices[index];
                        return NoticeCard(
                          notice: notice,
                          isExpanded: expandedId == notice.id,
                          onTap: () => _onNoticeTap(context, ref, notice),
                        );
                      },
                    );
                  },
                  loading: () => const NoticeSkeletonList(),
                  error: (error, _) => NoticeErrorState(
                    error: error,
                    onRetry: () => _refresh(context, ref),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(noticeControllerProvider.notifier).refresh();
    } catch (error) {
      if (!context.mounted) return;
      _showFailure(context, error, onRetry: () => _refresh(context, ref));
    }
  }

  Future<void> _onNoticeTap(
    BuildContext context,
    WidgetRef ref,
    Notice notice,
  ) async {
    final expanded = ref.read(expandedNoticeControllerProvider.notifier);
    if (ref.read(expandedNoticeControllerProvider) == notice.id) {
      expanded.collapse();
      return;
    }

    expanded.toggle(notice.id);
    if (notice.isRead) return;

    try {
      await ref.read(noticeControllerProvider.notifier).markAsRead(notice.id);
    } catch (error) {
      if (!context.mounted) return;
      _showFailure(
        context,
        error,
        onRetry: () => _retryMarkRead(context, ref, notice.id),
      );
    }
  }

  Future<void> _retryMarkRead(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    try {
      await ref.read(noticeControllerProvider.notifier).markAsRead(id);
    } catch (error) {
      if (!context.mounted) return;
      _showFailure(
        context,
        error,
        onRetry: () => _retryMarkRead(context, ref, id),
      );
    }
  }

  Future<void> _markAllRead(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(noticeControllerProvider.notifier).markAllAsRead();
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('notices.markAllReadDone'.tr()),
          duration: AppConstants.feedbackDuration,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      _showFailure(context, error, onRetry: () => _markAllRead(context, ref));
    }
  }

  void _showFailure(
    BuildContext context,
    Object error, {
    required VoidCallback onRetry,
  }) {
    final failure = Failure.fromException(error);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(failure.messageKey.tr()),
        duration: AppConstants.feedbackDuration,
        action: SnackBarAction(label: 'common.retry'.tr(), onPressed: onRetry),
      ),
    );
  }

  void _onMenuAction(
    BuildContext context,
    WidgetRef ref,
    _AppMenuAction action,
  ) {
    switch (action) {
      case _AppMenuAction.toggleLanguage:
        final isBn = context.locale.languageCode == 'bn';
        context.setLocale(Locale(isBn ? 'en' : 'bn'));
        break;
      case _AppMenuAction.themeSystem:
        ref
            .read(themeModeControllerProvider.notifier)
            .setMode(ThemeMode.system);
        break;
      case _AppMenuAction.themeLight:
        ref.read(themeModeControllerProvider.notifier).setMode(ThemeMode.light);
        break;
      case _AppMenuAction.themeDark:
        ref.read(themeModeControllerProvider.notifier).setMode(ThemeMode.dark);
        break;
    }
  }
}
