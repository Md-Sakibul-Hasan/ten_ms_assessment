import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';

/// Animated placeholder cards shown while notices load for the first time.
///
/// The proportions mirror [NoticeCard] so the list does not jump when real
/// content arrives.
class NoticeSkeletonList extends StatefulWidget {
  const NoticeSkeletonList({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  State<NoticeSkeletonList> createState() => _NoticeSkeletonListState();
}

class _NoticeSkeletonListState extends State<NoticeSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xxl,
      ),
      itemCount: widget.itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (_, _) => _SkeletonCard(animation: _controller),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = Color.lerp(scheme.surface, scheme.onSurface, 0.08)!;
    final highlight = Color.lerp(scheme.surface, scheme.onSurface, 0.18)!;

    return Material(
      color: scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: _Shimmer(
          animation: animation,
          baseColor: base,
          highlightColor: highlight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Bar(
                width: 48,
                height: 48,
                radius: AppSpacing.radiusMd,
                color: base,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _Bar(
                            width: double.infinity,
                            height: 16,
                            color: base,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xl),
                        _Bar(width: 28, height: 12, color: base),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _Bar(width: 128, height: 12, color: base),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Shimmer extends StatelessWidget {
  const _Shimmer({
    required this.animation,
    required this.baseColor,
    required this.highlightColor,
    required this.child,
  });

  final Animation<double> animation;
  final Color baseColor;
  final Color highlightColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final center = -1.5 + (3 * animation.value);

        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(center - 0.5, 0),
            end: Alignment(center + 0.5, 0),
            colors: <Color>[baseColor, highlightColor, baseColor],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.width,
    required this.height,
    required this.color,
    this.radius = AppSpacing.radiusSm,
  });

  final double width;
  final double height;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
