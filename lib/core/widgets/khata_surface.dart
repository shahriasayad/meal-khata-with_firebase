import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../localization/l10n_extensions.dart';
import '../theme/khata_colors.dart';

/// Responsive horizontal padding & centered column constraint (760dp max on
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

/// Deliberate surface container for featured bento blocks and grouped panels.
/// Crisp 1px hairline border with whisper-light shadow in light mode.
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
                splashColor: khata.primaryInk.withValues(alpha: 0.08),
                highlightColor: khata.primaryInk.withValues(alpha: 0.04),
                child: content,
              ),
      ),
    );
  }
}

/// Editorial hairline-ruled sheet container that groups multiple ledger rows
/// inside a single continuous plane separated by crisp 1px rules instead of
/// repeating heavy floating cards for every item.
class KhataLedgerSheet extends StatelessWidget {
  final List<Widget> children;
  final double dividerIndent;
  final double dividerEndIndent;
  final Color? backgroundColor;
  final double radius;

  const KhataLedgerSheet({
    super.key,
    required this.children,
    this.dividerIndent = KhataSpace.lg,
    this.dividerEndIndent = KhataSpace.lg,
    this.backgroundColor,
    this.radius = KhataRadius.card,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final borderRadius = BorderRadius.circular(radius);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? khata.card,
        borderRadius: borderRadius,
        border: Border.all(color: khata.border, width: 1),
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1)
                Divider(
                  color: khata.border,
                  height: 1,
                  indent: dividerIndent,
                  endIndent: dividerEndIndent,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact, accessible interactive filter pill with optional count badge and
/// purpose-coded active colors.
class KhataFilterPill extends StatelessWidget {
  final String label;
  final String? count;
  final bool selected;
  final VoidCallback onTap;
  final Color? activeColor;
  final Color? activeBg;

  const KhataFilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.activeColor,
    this.activeBg,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final fg = selected
        ? (activeColor ?? khata.primaryInk)
        : khata.mutedForeground;
    final bg = selected ? (activeBg ?? khata.primarySoft) : khata.card;
    final border = selected
        ? (activeColor ?? khata.primaryInk).withValues(alpha: 0.35)
        : khata.border;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: bg,
        shape: StadiumBorder(side: BorderSide(color: border, width: 1)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.khataText.labelMedium?.copyWith(
                      color: fg,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: 6),
                    Text(
                      count!,
                      style: context.khataAmountStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: fg.withValues(alpha: selected ? 0.95 : 0.75),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial section header with title, optional micro-eyebrow, subtitle, or
/// trailing action widget.
class KhataSectionHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final Widget? trailing;

  const KhataSectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (eyebrow != null) ...[
                Text(
                  context.isBangla ? eyebrow! : eyebrow!.toUpperCase(),
                  style: textTheme.labelSmall?.copyWith(
                    color: khata.mutedForeground,
                    letterSpacing: context.isBangla ? 0 : 0.9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                title,
                style: textTheme.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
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
                      child: Text(context.l10n.retry),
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

/// Clean empty state: outline icon inside subtle geometric frame, one concise
/// message, and an optional primary action button when role permissions allow.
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
                  borderRadius: BorderRadius.circular(16),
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
/// Supports standard surface mode as well as `onMasthead` dark-header styling.
class KhataMonthSwitcher extends StatelessWidget {
  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final bool compact;
  final bool onMasthead;

  const KhataMonthSwitcher({
    super.key,
    required this.label,
    required this.onPrevious,
    required this.onNext,
    this.compact = false,
    this.onMasthead = false,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    final Color bg = onMasthead ? khata.mastheadSurface : khata.card;
    final Color border = onMasthead ? khata.mastheadBorder : khata.border;
    final Color fg = onMasthead ? khata.mastheadForeground : khata.foreground;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(
          compact ? KhataRadius.pill : KhataRadius.control,
        ),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        children: [
          IconButton(
            onPressed: onPrevious,
            tooltip: context.l10n.previousMonthTooltip,
            icon: const Icon(Icons.chevron_left_rounded),
            color: fg,
            constraints: const BoxConstraints(
              minWidth: KhataSpace.minTouchTarget,
              minHeight: KhataSpace.minTouchTarget,
            ),
          ),
          if (compact)
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 84, maxWidth: 140),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  color: fg,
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
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          IconButton(
            onPressed: onNext,
            tooltip: context.l10n.nextMonthTooltip,
            icon: const Icon(Icons.chevron_right_rounded),
            color: fg,
            constraints: const BoxConstraints(
              minWidth: KhataSpace.minTouchTarget,
              minHeight: KhataSpace.minTouchTarget,
            ),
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
  final Color? backgroundColor;

  const KhataDockedActionBar({
    super.key,
    required this.child,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor ?? khata.card,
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
