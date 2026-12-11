import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/di/notices_di.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/notice.dart';
import '../providers/expanded_notice.dart';
import '../providers/notice_controller.dart';
import '../providers/notice_filter.dart';
import '../providers/notice_selectors.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_empty_state.dart';
import '../widgets/notice_error_state.dart';
import '../widgets/notice_filter_chips.dart';
import '../widgets/notice_skeleton.dart';

/// The single notice-board screen: filters, list, and all read interactions.
class NoticeBoardScreen extends ConsumerStatefulWidget {
  const NoticeBoardScreen({super.key});

  @override
  ConsumerState<NoticeBoardScreen> createState() => _NoticeBoardScreenState();
}

class _NoticeBoardScreenState extends ConsumerState<NoticeBoardScreen> {
  bool _markAllInFlight = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final visible = ref.watch(visibleNoticesProvider);
    final unread = ref.watch(unreadCountProvider);
    final filter = ref.watch(noticeFilterControllerProvider);
    final expandedId = ref.watch(expandedNoticeControllerProvider);

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: scheme.surface,
        title: Text(
          'notices.title'.tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        actions: [
          //if (kDebugMode) _buildDebugMenu(),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 168),
              child: TextButton(
                onPressed: unread == 0 || _markAllInFlight
                    ? null
                    : _markAllRead,
                style: TextButton.styleFrom(
                  foregroundColor: scheme.primary,
                  disabledForegroundColor: scheme.onSurfaceVariant.withValues(
                    alpha: 0.45,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Text(
                  'notices.markAllRead'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const NoticeFilterChips(),
            Expanded(
              child: RefreshIndicator(
                color: scheme.primary,
                onRefresh: _refresh,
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
                        AppSpacing.xs,
                        AppSpacing.lg,
                        AppSpacing.xxl,
                      ),
                      itemCount: notices.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final notice = notices[index];
                        return NoticeCard(
                          key: ValueKey(notice.id),
                          notice: notice,
                          isExpanded: expandedId == notice.id,
                          onTap: () => _onNoticeTap(notice),
                        );
                      },
                    );
                  },
                  loading: () => const NoticeSkeletonList(),
                  error: (_, _) => NoticeErrorState(onRetry: _refresh),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDebugMenu() {
    return PopupMenuButton<_DebugAction>(
      tooltip: 'debug.menuTooltip'.tr(),
      icon: const Icon(Icons.bug_report_outlined),
      onSelected: (action) {
        if (action == _DebugAction.failNextLoad) {
          _debugFailNextLoad();
        } else {
          _debugFailNextSave();
        }
      },
      itemBuilder: (context) => <PopupMenuEntry<_DebugAction>>[
        PopupMenuItem<_DebugAction>(
          value: _DebugAction.failNextLoad,
          child: Text('debug.failNextLoad'.tr()),
        ),
        PopupMenuItem<_DebugAction>(
          value: _DebugAction.failNextSave,
          child: Text('debug.failNextSave'.tr()),
        ),
      ],
    );
  }

  Future<void> _debugFailNextLoad() async {
    final adapter = await ref.read(mockNoticeApiAdapterProvider.future);
    adapter.debugFailNextLoad();
    if (!mounted) return;
    _showInfoSnackBar('debug.failNextLoadScheduled'.tr());
    ref.invalidate(noticeControllerProvider);
  }

  Future<void> _debugFailNextSave() async {
    final adapter = await ref.read(mockNoticeApiAdapterProvider.future);
    adapter.debugFailNextSave();
    if (!mounted) return;
    _showInfoSnackBar('debug.failNextSaveScheduled'.tr());
  }

  Future<void> _refresh() async {
    try {
      await ref.read(noticeControllerProvider.notifier).refresh();
    } catch (error) {
      if (!mounted) return;
      _showFailureSnackBar(
        message: Failure.fromException(error).messageKey.tr(),
        onRetry: _refresh,
      );
    }
  }

  Future<void> _onNoticeTap(Notice notice) async {
    final expanded = ref.read(expandedNoticeControllerProvider.notifier);
    if (ref.read(expandedNoticeControllerProvider) == notice.id) {
      expanded.collapse();
      return;
    }

    expanded.toggle(notice.id);
    if (notice.isRead) return;

    try {
      await ref.read(noticeControllerProvider.notifier).markAsRead(notice.id);
    } catch (_) {
      if (!mounted) return;
      _showFailureSnackBar(
        message: 'notices.markReadFailed'.tr(),
        onRetry: () => _retryMarkRead(notice.id),
      );
    }
  }

  Future<void> _retryMarkRead(String id) async {
    try {
      await ref.read(noticeControllerProvider.notifier).markAsRead(id);
    } catch (_) {
      if (!mounted) return;
      _showFailureSnackBar(
        message: 'notices.markReadFailed'.tr(),
        onRetry: () => _retryMarkRead(id),
      );
    }
  }

  Future<void> _markAllRead() async {
    if (_markAllInFlight) return;

    setState(() => _markAllInFlight = true);
    try {
      await ref.read(noticeControllerProvider.notifier).markAllAsRead();
    } catch (_) {
      if (!mounted) return;
      _showFailureSnackBar(
        message: 'notices.markAllFailed'.tr(),
        onRetry: _markAllRead,
      );
    } finally {
      if (mounted) setState(() => _markAllInFlight = false);
    }
  }

  void _showInfoSnackBar(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  void _showFailureSnackBar({
    required String message,
    required VoidCallback onRetry,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        duration: AppConstants.feedbackDuration,
        margin: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        content: Text(
          message,
          style: const TextStyle(
            color: AppColors.onPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
        action: SnackBarAction(
          label: 'notices.retryAction'.tr(),
          textColor: AppColors.retryAction,
          onPressed: onRetry,
        ),
      ),
    );
  }
}

enum _DebugAction { failNextLoad, failNextSave }
