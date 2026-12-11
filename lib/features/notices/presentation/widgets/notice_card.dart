import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/relative_time_formatter.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import '../utils/notice_localization.dart';

/// A single notice on the board. Tapping it expands/collapses it in place;
/// the screen decides whether that also marks it as read.
class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.onTap,
  });

  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isUnread = !notice.isRead;
    final categoryLabel = 'notices.category.${notice.category.name}'.tr();
    final publishedLabel = RelativeTimeFormatter.format(
      notice.publishedAt,
      locale: context.locale,
    );
    final borderColor = isUnread
        ? scheme.outlineVariant
        : scheme.outlineVariant.withValues(alpha: 0.55);

    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: onTap,
        child: AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CategoryIcon(category: notice.category, isUnread: isUnread),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              notice.localizedTitle(context),
                              maxLines: isExpanded ? null : 2,
                              overflow: isExpanded
                                  ? null
                                  : TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 16,
                                height: 1.3,
                                fontWeight: isUnread
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isUnread
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant.withValues(
                                        alpha: 0.72,
                                      ),
                              ),
                            ),
                          ),
                          if (isUnread) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                'notices.new'.tr(),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '$publishedLabel · $categoryLabel',
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.4,
                          color: scheme.onSurfaceVariant.withValues(
                            alpha: isUnread ? 1 : 0.8,
                          ),
                        ),
                      ),
                      if (isExpanded) ...[
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          notice.localizedBody(context),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                        if (notice.attachmentUrl != null) ...[
                          const SizedBox(height: AppSpacing.md),
                          _AttachmentChip(
                            url: notice.attachmentUrl!,
                            fileName: notice.attachmentFileName,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon({required this.category, required this.isUnread});

  final NoticeCategory category;
  final bool isUnread;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final tileColor = isDark
        ? scheme.primary.withValues(alpha: isUnread ? 0.18 : 0.10)
        : AppColors.primarySoft.withValues(alpha: isUnread ? 1 : 0.55);
    final iconColor = isUnread
        ? switch (category) {
            NoticeCategory.exams => AppColors.primaryStrong,
            NoticeCategory.classes => scheme.onSurface,
            NoticeCategory.general => scheme.onSurfaceVariant,
          }
        : scheme.onSurfaceVariant.withValues(alpha: 0.65);

    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(
        switch (category) {
          NoticeCategory.exams => Icons.campaign_rounded,
          NoticeCategory.classes => Icons.groups_rounded,
          NoticeCategory.general => Icons.description_outlined,
        },
        size: 24,
        color: iconColor,
      ),
    );
  }
}

class _AttachmentChip extends StatelessWidget {
  const _AttachmentChip({required this.url, required this.fileName});

  final String url;
  final String fileName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openAttachment(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.attach_file_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  '${'notices.attachment'.tr()} · $fileName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAttachment(BuildContext context) async {
    final uri = Uri.tryParse(url);
    var launched = false;

    if (uri != null) {
      try {
        launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        launched = false;
      }
    }

    if (launched || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text('notices.attachmentOpenFailed'.tr())),
    );
  }
}
