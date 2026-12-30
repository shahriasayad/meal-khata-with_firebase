import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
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

enum KhataBadgeTone { primary, advance, due, neutral, destructive }

/// Terracotta initial avatar used consistently across member lists and settings.
class KhataAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final bool soft;

  const KhataAvatar({
    super.key,
    required this.name,
    this.radius = 20,
    this.soft = false,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final String initial = name.trim().isNotEmpty
        ? name.trim()[0].toUpperCase()
        : '?';

    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: soft ? khata.primarySoft : khata.primary,
        foregroundColor: soft ? khata.primaryInk : khata.onPrimary,
        child: Text(
          initial,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontWeight: FontWeight.w700,
            fontSize: radius * 0.8,
          ),
        ),
      ),
    );
  }
}

/// Pill chip that pairs semantic color with explicit status wording
/// (Due / Advance / Settled) so color is never the sole indicator.
class KhataStatusChip extends StatelessWidget {
  final double balance;
  final bool showAmount;

  const KhataStatusChip({
    super.key,
    required this.balance,
    this.showAmount = true,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final status = KhataBalanceStatus.fromBalance(balance);

    final Color textColor;
    final Color bgColor;
    final String label;

    switch (status) {
      case KhataBalanceStatus.due:
        textColor = khata.due;
        bgColor = khata.dueBg;
        label = showAmount ? 'Due ৳${balance.toStringAsFixed(2)}' : 'Due';
      case KhataBalanceStatus.advance:
        textColor = khata.advance;
        bgColor = khata.advanceBg;
        label = showAmount
            ? 'Advance ৳${balance.abs().toStringAsFixed(2)}'
            : 'Advance';
      case KhataBalanceStatus.settled:
        textColor = khata.settled;
        bgColor = khata.settledBg;
        label = 'Settled';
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

/// Hero Kitchen Ledger card on the Home/Dashboard screen highlighting
/// current Meal Rate alongside Total Meals and Mess Balance.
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

    return KhataCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: khata.primarySoft,
                  borderRadius: BorderRadius.circular(KhataRadius.control),
                ),
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.restaurant_menu_outlined,
                    size: 20,
                    color: khata.primaryInk,
                  ),
                ),
              ),
              const SizedBox(width: KhataSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      eyebrow,
                      style: textTheme.labelMedium?.copyWith(
                        color: khata.primaryInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Current Meal Rate',
                      style: textTheme.bodySmall?.copyWith(
                        color: khata.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: KhataSpace.lg),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              mealRateValue,
              style: context.khataAmountStyle(
                fontSize: 34,
                fontWeight: FontWeight.w800,
                height: 1.1,
              ),
            ),
          ),
          const SizedBox(height: KhataSpace.lg),
          Divider(color: khata.border, height: 1),
          const SizedBox(height: KhataSpace.md),
          Row(
            children: [
              Expanded(
                child: _HeroSupportingMetric(
                  label: 'Total Meals',
                  value: totalMealsValue,
                ),
              ),
              Container(
                width: 1,
                height: 34,
                color: khata.border,
                margin: const EdgeInsets.symmetric(horizontal: KhataSpace.md),
              ),
              Expanded(
                child: _HeroSupportingMetric(
                  label: 'Remaining Balance',
                  value: messBalanceValue,
                  valueColor: balanceIsNegative ? khata.due : khata.advance,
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

  const _HeroSupportingMetric({
    required this.label,
    required this.value,
    this.valueColor,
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
          style: textTheme.bodySmall?.copyWith(color: khata.mutedForeground),
        ),
        const SizedBox(height: KhataSpace.xs),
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
      ],
    );
  }
}

/// Consistent KPI stat tile: one outline terracotta icon, one value, one label.
/// Uses intrinsic height so system text scaling never clips.
class KhataStatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const KhataStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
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
              color: khata.primarySoft,
              borderRadius: BorderRadius.circular(KhataRadius.control),
            ),
            child: ExcludeSemantics(
              child: Icon(icon, size: 18, color: khata.primaryInk),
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

/// Compact summary strip placed above lists (Expenses, Deposits, Contributions).
class KhataSummaryStrip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailing;

  const KhataSummaryStrip({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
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
            child: Icon(icon, size: 20, color: khata.primaryInk),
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

/// Member ledger row showing avatar initial, name, meal/cost/paid breakdown,
/// and accessible status chip. Adapts cleanly under large system text scales.
class KhataMemberRow extends StatelessWidget {
  final String name;
  final String subtitle;
  final double balance;
  final VoidCallback? onTap;

  const KhataMemberRow({
    super.key,
    required this.name,
    required this.subtitle,
    required this.balance,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final bool isLargeText = MediaQuery.textScalerOf(context).scale(14) >= 18;

    return KhataCard(
      onTap: onTap,
      padding: const EdgeInsets.all(KhataSpace.md),
      child: Row(
        crossAxisAlignment: isLargeText
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          KhataAvatar(name: name, radius: 20),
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
                if (isLargeText) ...[
                  const SizedBox(height: KhataSpace.sm),
                  KhataStatusChip(balance: balance),
                ],
              ],
            ),
          ),
          if (!isLargeText) ...[
            const SizedBox(width: KhataSpace.sm),
            Flexible(
              flex: 0,
              child: KhataStatusChip(balance: balance),
            ),
          ],
        ],
      ),
    );
  }
}

/// Ledger entry row for Expenses and Contributions/Deposits.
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
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.md,
        vertical: KhataSpace.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg ?? khata.primarySoft,
              borderRadius: BorderRadius.circular(KhataRadius.control),
            ),
            child: ExcludeSemantics(
              child: Icon(icon, size: 20, color: iconColor ?? khata.primaryInk),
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
                  fontSize: 16,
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
  }
}
