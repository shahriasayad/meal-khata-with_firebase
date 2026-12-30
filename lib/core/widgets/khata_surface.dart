import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/khata_colors.dart';

/// Responsive horizontal padding & centered column constraint (720dp max on
/// wide screens, 16dp gutter on phones, 24dp gutter on >=600dp).
class KhataConstrainedBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const KhataConstrainedBody({
    super.key,
    required this.child,
    this.maxWidth = KhataSpace.maxContentWidth,
  });

  static double horizontalGutter(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= KhataSpace.wideBreakpoint ? KhataSpace.xl : KhataSpace.lg;
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Soft UI Evolution surface card: subtle warm elevation in light mode,
/// crisp 1px border in dark mode, zero layout shift on tap.
class KhataCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final bool elevated;

  const KhataCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(KhataSpace.lg),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = KhataRadius.card,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final BorderRadius borderRadius = BorderRadius.circular(radius);
    final Color surfaceColor = color ?? khata.card;
    final Color strokeColor = borderColor ?? khata.border;

    final Widget content = Padding(padding: padding, child: child);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: borderRadius,
        border: Border.all(color: strokeColor, width: 1),
        boxShadow: elevated ? khata.cardShadow : const [],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: borderRadius,
                splashColor: khata.primary.withValues(alpha: 0.08),
                highlightColor: khata.primary.withValues(alpha: 0.04),
                child: content,
              ),
      ),
    );
  }
}

/// Section header with title, optional meta subtitle or trailing action.
class KhataSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const KhataSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: textTheme.titleLarge,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailing != null)
          trailing!
        else if (subtitle != null) ...[
          const SizedBox(width: KhataSpace.sm),
          Text(
            subtitle!,
            style: textTheme.bodySmall?.copyWith(color: khata.mutedForeground),
          ),
        ],
      ],
    );
  }
}

/// Unified sync loading & error banner with Retry action.
class KhataSyncBanner extends StatelessWidget {
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final EdgeInsetsGeometry? margin;

  const KhataSyncBanner({
    super.key,
    this.isLoading = false,
    this.errorMessage,
    required this.onRetry,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final bool hasError = errorMessage != null && errorMessage!.isNotEmpty;

    if (!isLoading && !hasError) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isLoading)
            ClipRRect(
              borderRadius: BorderRadius.circular(KhataRadius.pill),
              child: const LinearProgressIndicator(minHeight: 3),
            ),
          if (isLoading && hasError) const SizedBox(height: KhataSpace.sm),
          if (hasError)
            Semantics(
              liveRegion: true,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: KhataSpace.md,
                  vertical: KhataSpace.sm,
                ),
                decoration: BoxDecoration(
                  color: khata.destructiveBg,
                  borderRadius: BorderRadius.circular(KhataRadius.control),
                  border: Border.all(
                    color: khata.destructiveInk.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        Icons.cloud_off_outlined,
                        size: 20,
                        color: khata.destructiveInk,
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: textTheme.bodySmall?.copyWith(
                          color: khata.destructiveInk,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    TextButton(
                      onPressed: onRetry,
                      style: TextButton.styleFrom(
                        foregroundColor: khata.destructiveInk,
                        minimumSize: const Size(48, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Clean empty state: outline icon inside warm well, one concise message,
/// and an optional primary action button when role permissions allow.
class KhataEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  const KhataEmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.title,
    this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: KhataSpace.xl,
          vertical: KhataSpace.xxl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: khata.muted,
                  shape: BoxShape.circle,
                  border: Border.all(color: khata.border),
                ),
                child: ExcludeSemantics(
                  child: Icon(icon, size: 26, color: khata.mutedForeground),
                ),
              ),
              const SizedBox(height: KhataSpace.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              if (message != null && message!.isNotEmpty) ...[
                const SizedBox(height: KhataSpace.xs),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall?.copyWith(
                    color: khata.mutedForeground,
                  ),
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: KhataSpace.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact month switcher with >=48dp touch targets for previous / next month.
class KhataMonthSwitcher extends StatelessWidget {
  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool compact;

  const KhataMonthSwitcher({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: khata.card,
        borderRadius: BorderRadius.circular(KhataRadius.control),
        border: Border.all(color: khata.border),
        boxShadow: khata.cardShadow,
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: [
          IconButton(
            onPressed: onPrevious,
            tooltip: 'Previous month',
            icon: const Icon(Icons.chevron_left_rounded),
            color: khata.foreground,
          ),
          if (compact)
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 108),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          IconButton(
            onPressed: onNext,
            tooltip: 'Next month',
            icon: const Icon(Icons.chevron_right_rounded),
            color: khata.foreground,
          ),
        ],
      ),
    );
  }
}

/// Safe-area-aware docked bottom action bar that keeps primary actions clear
/// of lists and OS gesture indicators.
class KhataDockedActionBar extends StatelessWidget {
  final Widget child;

  const KhataDockedActionBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: khata.canvas,
        border: Border(top: BorderSide(color: khata.border)),
      ),
      child: SafeArea(
        top: false,
        child: KhataConstrainedBody(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              KhataSpace.md,
              gutter,
              KhataSpace.md,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
