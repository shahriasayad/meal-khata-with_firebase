import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../localization/khata_formatters.dart';
import '../localization/l10n_extensions.dart';
import '../theme/khata_colors.dart';
import 'khata_surface.dart';

enum KhataBalanceStatus {
  due,
  advance,
  settled;

  static KhataBalanceStatus fromBalance(double balance) {
    if (balance > 0.01) return KhataBalanceStatus.due;
    if (balance < -0.01) return KhataBalanceStatus.advance;
    return KhataBalanceStatus.settled;
  }
}

enum KhataBadgeTone {
  primary,
  meal,
  expense,
  advance,
  due,
  neutral,
  destructive,
}

/// Monogram avatar with configurable tone so different screens and member states
/// carry clear semantic differentiation rather than a single flat color.
class KhataAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final bool soft;
  final KhataBadgeTone tone;

  const KhataAvatar({
    super.key,
    required this.name,
    this.radius = 20,
    this.soft = true,
    this.tone = KhataBadgeTone.primary,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final String initial = name.trim().isNotEmpty
        ? name.trim()[0].toUpperCase()
        : '?';

    final (Color bg, Color fg) = _resolveColors(khata);

    return ExcludeSemantics(
      child: Container(
        width: radius * 2,
        height: radius * 2,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius * 0.62),
          border: soft
              ? Border.all(color: fg.withValues(alpha: 0.14), width: 1)
              : null,
        ),
        child: Text(
          initial,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontWeight: FontWeight.w800,
            fontSize: radius * 0.78,
            color: fg,
          ),
        ),
      ),
    );
  }

  (Color, Color) _resolveColors(KhataColors khata) {
    if (!soft) {
      return (khata.primary, khata.onPrimary);
    }
    switch (tone) {
      case KhataBadgeTone.primary:
        return (khata.primarySoft, khata.primaryInk);
      case KhataBadgeTone.meal:
        return (khata.mealBg, khata.meal);
      case KhataBadgeTone.expense:
        return (khata.expenseBg, khata.expense);
      case KhataBadgeTone.advance:
        return (khata.advanceBg, khata.advance);
      case KhataBadgeTone.due:
        return (khata.dueBg, khata.due);
      case KhataBadgeTone.destructive:
        return (khata.destructiveBg, khata.destructiveInk);
      case KhataBadgeTone.neutral:
        return (khata.muted, khata.mutedForeground);
    }
  }
}

/// Pill chip that pairs semantic color with explicit status wording
/// (Due / Advance / Settled) so color is never the sole indicator.
class KhataStatusChip extends StatelessWidget {
  final double balance;
  final bool showAmount;
  final String currencySymbol;

  const KhataStatusChip({
    super.key,
    required this.balance,
    this.showAmount = true,
    this.currencySymbol = '৳',
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final status = KhataBalanceStatus.fromBalance(balance);

    final Color textColor;
    final Color bgColor;
    final String label;

    switch (status) {
      case KhataBalanceStatus.due:
        textColor = khata.due;
        bgColor = khata.dueBg;
        label = showAmount
            ? l10n.dueWithAmount(
                currencySymbol,
                KhataFormatters.formatFixed(balance, locale, fractionDigits: 2),
              )
            : l10n.due;
      case KhataBalanceStatus.advance:
        textColor = khata.advance;
        bgColor = khata.advanceBg;
        label = showAmount
            ? l10n.advanceWithAmount(
                currencySymbol,
                KhataFormatters.formatFixed(
                  balance.abs(),
                  locale,
                  fractionDigits: 2,
                ),
              )
            : l10n.advance;
      case KhataBalanceStatus.settled:
        textColor = khata.settled;
        bgColor = khata.settledBg;
        label = l10n.settled;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(KhataRadius.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.khataAmountStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
          height: 1.2,
        ),
      ),
    );
  }
}

/// General-purpose semantic badge pill (e.g. Manager, Member, Active, Revoked).
class KhataBadge extends StatelessWidget {
  final String label;
  final KhataBadgeTone tone;

  const KhataBadge({
    super.key,
    required this.label,
    this.tone = KhataBadgeTone.neutral,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final Color fg;
    final Color bg;

    switch (tone) {
      case KhataBadgeTone.primary:
        fg = khata.primaryInk;
        bg = khata.primarySoft;
      case KhataBadgeTone.meal:
        fg = khata.meal;
        bg = khata.mealBg;
      case KhataBadgeTone.expense:
        fg = khata.expense;
        bg = khata.expenseBg;
      case KhataBadgeTone.advance:
        fg = khata.advance;
        bg = khata.advanceBg;
      case KhataBadgeTone.due:
        fg = khata.due;
        bg = khata.dueBg;
      case KhataBadgeTone.destructive:
        fg = khata.destructiveInk;
        bg = khata.destructiveBg;
      case KhataBadgeTone.neutral:
        fg = khata.mutedForeground;
        bg = khata.muted;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(KhataRadius.pill),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.khataText.labelMedium?.copyWith(
          color: fg,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

/// Accessible horizontal proportion bar for visual cashflow coverage, category
/// spend share, and member payment progress. Respects reduced-motion settings.
class KhataProportionBar extends StatelessWidget {
  final double fraction;
  final Color fillColor;
  final Color? trackColor;
  final double height;

  const KhataProportionBar({
    super.key,
    required this.fraction,
    required this.fillColor,
    this.trackColor,
    this.height = 6,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final clamped = fraction.clamp(0.0, 1.0);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(KhataRadius.pill),
      child: Container(
        height: height,
        width: double.infinity,
        color: trackColor ?? khata.muted,
        child: Align(
          alignment: Alignment.centerLeft,
          child: AnimatedFractionallySizedBox(
            duration: reduceMotion ? Duration.zero : KhataMotion.standard,
            curve: KhataMotion.ease,
            widthFactor: clamped,
            child: Container(
              height: height,
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(KhataRadius.pill),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial Hero Ledger surface used in summary showcases and reusable tests.
class KhataHeroLedgerCard extends StatelessWidget {
  final String eyebrow;
  final String mealRateValue;
  final String totalMealsValue;
  final String messBalanceValue;
  final bool balanceIsNegative;

  const KhataHeroLedgerCard({
    super.key,
    required this.eyebrow,
    required this.mealRateValue,
    required this.totalMealsValue,
    required this.messBalanceValue,
    required this.balanceIsNegative,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: khata.masthead,
        borderRadius: BorderRadius.circular(KhataRadius.bento),
        border: Border.all(color: khata.mastheadBorder),
        boxShadow: khata.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: khata.mastheadSurface,
                    borderRadius: BorderRadius.circular(KhataRadius.pill),
                    border: Border.all(color: khata.mastheadBorder),
                  ),
                  child: Text(
                    eyebrow,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: khata.mastheadForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: KhataSpace.sm),
              Flexible(
                flex: 0,
                child: Text(
                  context.l10n.mealRateLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.labelMedium?.copyWith(
                    color: khata.mastheadMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: KhataSpace.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              mealRateValue,
              style: context.khataAmountStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                color: khata.mastheadForeground,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: KhataSpace.lg),
          Divider(color: khata.mastheadBorder, height: 1),
          const SizedBox(height: KhataSpace.md),
          Row(
            children: [
              Expanded(
                child: _HeroSupportingMetric(
                  label: context.l10n.totalMeals,
                  value: totalMealsValue,
                  onMasthead: true,
                ),
              ),
              Container(
                width: 1,
                height: 34,
                color: khata.mastheadBorder,
                margin: const EdgeInsets.symmetric(horizontal: KhataSpace.md),
              ),
              Expanded(
                child: _HeroSupportingMetric(
                  label: context.l10n.remainingBalanceLabel,
                  value: messBalanceValue,
                  valueColor: balanceIsNegative ? khata.due : khata.advance,
                  onMasthead: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroSupportingMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool onMasthead;

  const _HeroSupportingMetric({
    required this.label,
    required this.value,
    this.valueColor,
    this.onMasthead = false,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(
            color: onMasthead ? khata.mastheadMuted : khata.mutedForeground,
          ),
        ),
        const SizedBox(height: KhataSpace.xs),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.khataAmountStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color:
                valueColor ??
                (onMasthead ? khata.mastheadForeground : khata.foreground),
          ),
        ),
      ],
    );
  }
}

/// Compact KPI tile with configurable accent tone.
class KhataStatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;
  final Color? accentColor;
  final Color? accentBg;

  const KhataStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
    this.accentColor,
    this.accentBg,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      padding: const EdgeInsets.all(KhataSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accentBg ?? khata.primarySoft,
              borderRadius: BorderRadius.circular(KhataRadius.control),
            ),
            child: ExcludeSemantics(
              child: Icon(
                icon,
                size: 18,
                color: accentColor ?? khata.primaryInk,
              ),
            ),
          ),
          const SizedBox(height: KhataSpace.md),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.khataAmountStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: valueColor ?? khata.foreground,
            ),
          ),
          const SizedBox(height: KhataSpace.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(color: khata.mutedForeground),
          ),
        ],
      ),
    );
  }
}

/// Compact summary strip placed above focused lists.
class KhataSummaryStrip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final Color? iconColor;
  final Widget? trailing;

  const KhataSummaryStrip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.iconColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      color: khata.muted,
      elevated: false,
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.lg,
        vertical: KhataSpace.md,
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(icon, size: 20, color: iconColor ?? khata.primaryInk),
          ),
          const SizedBox(width: KhataSpace.sm),
          Expanded(
            child: Text(
              label,
              style: textTheme.titleSmall?.copyWith(
                color: khata.mutedForeground,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: KhataSpace.sm),
          Text(
            value,
            style: context.khataAmountStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: valueColor ?? khata.primaryInk,
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: KhataSpace.sm),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Member ledger row (flush or card-framed) showing monogram, name, breakdown,
/// optional inline meal share progress, and accessible status chip.
class KhataMemberRow extends StatelessWidget {
  final String name;
  final String subtitle;
  final double balance;
  final double? mealShare;
  final VoidCallback? onTap;
  final bool framed;
  final String currencySymbol;

  const KhataMemberRow({
    super.key,
    required this.name,
    required this.subtitle,
    required this.balance,
    this.mealShare,
    this.onTap,
    this.framed = true,
    this.currencySymbol = '৳',
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final bool isLargeText = MediaQuery.textScalerOf(context).scale(14) >= 18;
    final status = KhataBalanceStatus.fromBalance(balance);

    final KhataBadgeTone avatarTone = switch (status) {
      KhataBalanceStatus.due => KhataBadgeTone.due,
      KhataBalanceStatus.advance => KhataBadgeTone.advance,
      KhataBalanceStatus.settled => KhataBadgeTone.neutral,
    };

    final Widget inner = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.lg,
        vertical: KhataSpace.md,
      ),
      child: Row(
        crossAxisAlignment: isLargeText
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          KhataAvatar(name: name, radius: 19, tone: avatarTone),
          const SizedBox(width: KhataSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: khata.mutedForeground,
                  ),
                ),
                if (mealShare != null && mealShare! > 0) ...[
                  const SizedBox(height: 6),
                  KhataProportionBar(
                    fraction: mealShare!,
                    fillColor: khata.meal,
                    trackColor: khata.muted,
                    height: 4,
                  ),
                ],
                if (isLargeText) ...[
                  const SizedBox(height: KhataSpace.sm),
                  KhataStatusChip(
                    balance: balance,
                    currencySymbol: currencySymbol,
                  ),
                ],
              ],
            ),
          ),
          if (!isLargeText) ...[
            const SizedBox(width: KhataSpace.sm),
            Flexible(
              flex: 0,
              child: KhataStatusChip(
                balance: balance,
                currencySymbol: currencySymbol,
              ),
            ),
          ],
        ],
      ),
    );

    if (!framed) {
      return Material(
        color: Colors.transparent,
        child: onTap == null
            ? inner
            : InkWell(
                onTap: onTap,
                splashColor: khata.primaryInk.withValues(alpha: 0.06),
                child: inner,
              ),
      );
    }

    return KhataCard(onTap: onTap, padding: EdgeInsets.zero, child: inner);
  }
}

/// Ledger entry row for Expenses and Contributions/Deposits. Supports both
/// flush-inside-sheet mode and standalone card mode.
class KhataEntryRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String amount;
  final Color? amountColor;
  final Color? iconColor;
  final Color? iconBg;
  final Widget? trailingActions;
  final VoidCallback? onTap;
  final bool framed;

  const KhataEntryRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.amountColor,
    this.iconColor,
    this.iconBg,
    this.trailingActions,
    this.onTap,
    this.framed = true,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    final Widget inner = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.lg,
        vertical: KhataSpace.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: iconBg ?? khata.expenseBg,
              borderRadius: BorderRadius.circular(KhataRadius.control),
            ),
            child: ExcludeSemantics(
              child: Icon(icon, size: 19, color: iconColor ?? khata.expense),
            ),
          ),
          const SizedBox(width: KhataSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: textTheme.bodySmall?.copyWith(
                    color: khata.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: KhataSpace.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                amount,
                style: context.khataAmountStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: amountColor ?? khata.foreground,
                ),
              ),
              if (trailingActions != null) ...[
                const SizedBox(height: 2),
                trailingActions!,
              ],
            ],
          ),
        ],
      ),
    );

    if (!framed) {
      return Material(
        color: Colors.transparent,
        child: onTap == null
            ? inner
            : InkWell(
                onTap: onTap,
                splashColor: khata.primaryInk.withValues(alpha: 0.06),
                child: inner,
              ),
      );
    }

    return KhataCard(onTap: onTap, padding: EdgeInsets.zero, child: inner);
  }
}
