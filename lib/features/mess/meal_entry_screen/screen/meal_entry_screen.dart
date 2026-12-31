import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../controller/meal_entry_screen_controller.dart';

class MealEntryScreen extends StatelessWidget {
  const MealEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MealEntryScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return Scaffold(
      body: Obx(() {
        final canManage = controller.canManageMeals;
        final isLoading = controller.isLoadingMeals;
        final syncError = controller.mealsError;
        final memberList = controller.members;
        final dailyTotal = controller.dailyTotalMeals;
        final activeDiners = controller.activeDinersCount;
        final estCost = controller.estimatedDayCost;
        final selectedDate = controller.selectedDate.value;
        final ribbonDays = controller.ribbonDays;
        final isToday = controller.isTodaySelected;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Warm Saffron Kitchen Header & Interactive 7-Day Date Ribbon
            _KitchenDateRibbonHeader(
              monthYearLabel: controller.shortMonthYearLabel(),
              fullDateLabel: controller.formattedDateLabel(),
              selectedDate: selectedDate,
              ribbonDays: ribbonDays,
              isToday: isToday,
              canManage: canManage,
              dailyTotal: dailyTotal,
              activeDiners: activeDiners,
              memberCount: memberList.length,
              savedTotalForDate: controller.savedTotalForDate,
              onSelectDate: controller.selectDate,
              onJumpToday: controller.jumpToToday,
              onPickDate: () => controller.pickDate(context),
              onCopyPrev: () => controller.copyPreviousDay(),
              onAddAllOne: () => controller.addToAllMembers(1),
            ),

            // 2. Continuous Hairline Roster Sheet
            Expanded(
              child: KhataConstrainedBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: gutter),
                      child: KhataSyncBanner(
                        isLoading: isLoading,
                        errorMessage: syncError,
                        onRetry: controller.retrySync,
                        margin: const EdgeInsets.only(top: KhataSpace.md),
                      ),
                    ),
                    Expanded(
                      child: memberList.isEmpty
                          ? KhataEmptyState(
                              icon: Icons.restaurant_outlined,
                              title: l10n.noMembersYet,
                              message: l10n.noMembersMealsMessage,
                            )
                          : ListView(
                              padding: EdgeInsets.fromLTRB(
                                gutter,
                                KhataSpace.md,
                                gutter,
                                KhataSpace.xl,
                              ),
                              children: [
                                KhataLedgerSheet(
                                  dividerIndent: 0,
                                  dividerEndIndent: 0,
                                  children: [
                                    for (final member in memberList)
                                      _KitchenRosterRow(
                                        key: ValueKey(member.id),
                                        member: member,
                                        monthlyMeals: controller
                                            .memberMonthlyMeals(member.id),
                                        currentMeals: controller.valueFor(
                                          member.id,
                                        ),
                                        canManage: canManage,
                                        textController: controller
                                            .controllerFor(member.id),
                                        onDecrement: () =>
                                            controller.decrement(member.id, 1),
                                        onIncrement: () =>
                                            controller.increment(member.id, 1),
                                        onHalfStep: () => controller.increment(
                                          member.id,
                                          0.5,
                                        ),
                                        onPreset: (val) => controller
                                            .setMemberMeal(member.id, val),
                                        onChanged: (_) =>
                                            controller.notifyInputChanged(),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Sticky Bottom Kitchen Summary & Save Bar (Manager-only)
            if (canManage && memberList.isNotEmpty)
              KhataDockedActionBar(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.mealsCountLabel(
                              KhataFormatters.formatFixed(
                                dailyTotal,
                                locale,
                                fractionDigits: 1,
                              ),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.khataAmountStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: khata.meal,
                            ),
                          ),
                          Text(
                            estCost > 0
                                ? l10n.estCostAndActiveDiners(
                                    controller.currencySymbol,
                                    KhataFormatters.formatFixed(
                                      estCost,
                                      locale,
                                    ),
                                    KhataFormatters.formatInt(
                                      activeDiners,
                                      locale,
                                    ),
                                    KhataFormatters.formatInt(
                                      memberList.length,
                                      locale,
                                    ),
                                  )
                                : l10n.activeDinersMeta(
                                    KhataFormatters.formatInt(
                                      activeDiners,
                                      locale,
                                    ),
                                    KhataFormatters.formatInt(
                                      memberList.length,
                                      locale,
                                    ),
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.khataText.labelSmall?.copyWith(
                              color: khata.mutedForeground,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: KhataSpace.md),
                    Obx(
                      () => KhataButton.primary(
                        label: l10n.saveMeals,
                        icon: Icons.check_rounded,
                        fullWidth: false,
                        isLoading: controller.isSaving.value,
                        onPressed: controller.isSaving.value
                            ? null
                            : controller.saveMeals,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _KitchenDateRibbonHeader extends StatelessWidget {
  final String monthYearLabel;
  final String fullDateLabel;
  final DateTime selectedDate;
  final List<DateTime> ribbonDays;
  final bool isToday;
  final bool canManage;
  final double dailyTotal;
  final int activeDiners;
  final int memberCount;
  final double Function(DateTime) savedTotalForDate;
  final ValueChanged<DateTime> onSelectDate;
  final VoidCallback onJumpToday;
  final VoidCallback onPickDate;
  final VoidCallback onCopyPrev;
  final VoidCallback onAddAllOne;

  const _KitchenDateRibbonHeader({
    required this.monthYearLabel,
    required this.fullDateLabel,
    required this.selectedDate,
    required this.ribbonDays,
    required this.isToday,
    required this.canManage,
    required this.dailyTotal,
    required this.activeDiners,
    required this.memberCount,
    required this.savedTotalForDate,
    required this.onSelectDate,
    required this.onJumpToday,
    required this.onPickDate,
    required this.onCopyPrev,
    required this.onAddAllOne,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: khata.card,
        border: Border(bottom: BorderSide(color: khata.border)),
      ),
      child: SafeArea(
        bottom: false,
        child: KhataConstrainedBody(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              KhataSpace.md,
              gutter,
              KhataSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top row: Title + Kitchen badge + Calendar & Copy Prev
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: khata.mealBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: ExcludeSemantics(
                        child: Icon(
                          Icons.restaurant_menu_rounded,
                          size: 18,
                          color: khata.meal,
                        ),
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.mealEntryTitle,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            monthYearLabel,
                            style: textTheme.labelSmall?.copyWith(
                              color: khata.meal,
                              letterSpacing: context.isBangla ? 0 : 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!isToday)
                      TextButton(
                        onPressed: onJumpToday,
                        style: TextButton.styleFrom(
                          foregroundColor: khata.meal,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: Text(l10n.today),
                      ),
                    KhataIconButton(
                      icon: Icons.calendar_month_outlined,
                      tooltip: l10n.pickDateTooltip,
                      color: khata.foreground,
                      onPressed: onPickDate,
                    ),
                  ],
                ),

                const SizedBox(height: KhataSpace.md),

                // 7-Day Interactive Calendar Ribbon
                Row(
                  children: [
                    for (int i = 0; i < ribbonDays.length; i++) ...[
                      Expanded(
                        child: _RibbonDayCell(
                          date: ribbonDays[i],
                          isSelected:
                              ribbonDays[i].year == selectedDate.year &&
                              ribbonDays[i].month == selectedDate.month &&
                              ribbonDays[i].day == selectedDate.day,
                          savedTotal: savedTotalForDate(ribbonDays[i]),
                          onTap: () => onSelectDate(ribbonDays[i]),
                        ),
                      ),
                      if (i < ribbonDays.length - 1) const SizedBox(width: 4),
                    ],
                  ],
                ),

                const SizedBox(height: KhataSpace.md),

                // Selected date context + Manager quick toolbar
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        fullDateLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: khata.mutedForeground,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (canManage && memberCount > 0) ...[
                      const SizedBox(width: KhataSpace.sm),
                      _KitchenMiniAction(
                        icon: Icons.exposure_plus_1_rounded,
                        label: l10n.allPlusOne,
                        onTap: onAddAllOne,
                      ),
                      const SizedBox(width: 6),
                      _KitchenMiniAction(
                        icon: Icons.copy_all_outlined,
                        label: l10n.copyPrev,
                        onTap: onCopyPrev,
                      ),
                    ] else ...[
                      const SizedBox(width: KhataSpace.sm),
                      KhataBadge(
                        label: l10n.mealsCountLabel(
                          KhataFormatters.formatFixed(
                            dailyTotal,
                            locale,
                            fractionDigits: 1,
                          ),
                        ),
                        tone: KhataBadgeTone.meal,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonDayCell extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final double savedTotal;
  final VoidCallback onTap;

  const _RibbonDayCell({
    required this.date,
    required this.isSelected,
    required this.savedTotal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final dayName = KhataFormatters.formatWeekdayRibbon(date, locale);
    final hasData = savedTotal > 0;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final Color bg = isSelected
        ? khata.meal
        : hasData
        ? khata.mealBg.withValues(alpha: khata.isDark ? 0.55 : 0.65)
        : khata.muted;
    final Color fg = isSelected
        ? (khata.isDark ? AppColors.backgroundDark : Colors.white)
        : khata.foreground;
    final Color subFg = isSelected
        ? fg.withValues(alpha: 0.85)
        : khata.mutedForeground;

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${KhataFormatters.formatWeekdayDayMonth(date, locale)}, ${l10n.mealsCountLabel(KhataFormatters.formatFixed(savedTotal, locale, fractionDigits: 1))}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: reduceMotion ? Duration.zero : KhataMotion.fast,
            curve: KhataMotion.ease,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? null
                  : Border.all(
                      color: hasData
                          ? khata.meal.withValues(alpha: 0.3)
                          : khata.border,
                    ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  dayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.khataText.labelSmall?.copyWith(
                    fontSize: 10.5,
                    letterSpacing: 0,
                    color: subFg,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  KhataFormatters.formatInt(date.day, locale),
                  style: context.khataAmountStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: hasData
                        ? (isSelected ? fg : khata.meal)
                        : Colors.transparent,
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

class _KitchenMiniAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _KitchenMiniAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    return Material(
      color: khata.mealBg,
      shape: StadiumBorder(
        side: BorderSide(color: khata.meal.withValues(alpha: 0.25)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(child: Icon(icon, size: 14, color: khata.meal)),
              const SizedBox(width: 4),
              Text(
                label,
                style: context.khataText.labelSmall?.copyWith(
                  color: khata.meal,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KitchenRosterRow extends StatelessWidget {
  final Member member;
  final double monthlyMeals;
  final double currentMeals;
  final bool canManage;
  final TextEditingController textController;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onHalfStep;
  final ValueChanged<double> onPreset;
  final ValueChanged<String> onChanged;

  const _KitchenRosterRow({
    super.key,
    required this.member,
    required this.monthlyMeals,
    required this.currentMeals,
    required this.canManage,
    required this.textController,
    required this.onDecrement,
    required this.onIncrement,
    required this.onHalfStep,
    required this.onPreset,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final bool hasMeals = currentMeals > 0;

    return Container(
      decoration: BoxDecoration(
        color: hasMeals
            ? khata.mealBg.withValues(alpha: khata.isDark ? 0.22 : 0.25)
            : khata.card,
        border: Border(
          left: BorderSide(
            color: hasMeals ? khata.meal : Colors.transparent,
            width: 3,
          ),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        KhataSpace.md,
        KhataSpace.md,
        KhataSpace.md,
        KhataSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              KhataAvatar(
                name: member.name,
                radius: 18,
                tone: hasMeals ? KhataBadgeTone.meal : KhataBadgeTone.neutral,
              ),
              const SizedBox(width: KhataSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium,
                    ),
                    Text(
                      l10n.monthMealsMeta(
                        KhataFormatters.formatFixed(
                          monthlyMeals,
                          locale,
                          fractionDigits: 1,
                        ),
                      ),
                      style: textTheme.labelSmall?.copyWith(
                        color: khata.mutedForeground,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: KhataSpace.sm),
              if (canManage) ...[
                _StepperActionButton(
                  icon: Icons.remove_rounded,
                  tooltip: l10n.decreaseMealsTooltip(member.name),
                  onPressed: onDecrement,
                  isPrimary: false,
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 56,
                  child: TextField(
                    controller: textController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d*\.?\d{0,2}$'),
                      ),
                    ],
                    textAlign: TextAlign.center,
                    style: context.khataAmountStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: hasMeals ? khata.meal : khata.foreground,
                    ),
                    decoration: InputDecoration(
                      hintText: '0',
                      filled: true,
                      fillColor: khata.card,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 4,
                      ),
                    ),
                    onChanged: onChanged,
                  ),
                ),
                const SizedBox(width: 6),
                _StepperActionButton(
                  icon: Icons.add_rounded,
                  tooltip: l10n.increaseMealsTooltip(member.name),
                  onPressed: onIncrement,
                  isPrimary: true,
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: hasMeals ? khata.mealBg : khata.muted,
                    borderRadius: BorderRadius.circular(KhataRadius.pill),
                  ),
                  child: Text(
                    hasMeals
                        ? l10n.mealsCountLabel(
                            KhataFormatters.formatFixed(
                              currentMeals,
                              locale,
                              fractionDigits: 1,
                            ),
                          )
                        : l10n.zeroMeals,
                    style: context.khataAmountStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: hasMeals ? khata.meal : khata.mutedForeground,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (canManage) ...[
            const SizedBox(height: KhataSpace.sm),
            Padding(
              padding: const EdgeInsets.only(left: 48),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final preset in const [0.0, 1.0, 1.5, 2.0, 3.0])
                    _QuickPresetChip(
                      label: KhataFormatters.localizeDigits(
                        preset == preset.truncateToDouble()
                            ? preset.toInt().toString()
                            : preset.toString(),
                        locale,
                      ),
                      active: (currentMeals - preset).abs() < 0.001,
                      onTap: () => onPreset(preset),
                    ),
                  _QuickPresetChip(
                    label: KhataFormatters.isBangla(locale) ? '+০.৫' : '+½',
                    active: false,
                    accent: true,
                    onTap: onHalfStep,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickPresetChip extends StatelessWidget {
  final String label;
  final bool active;
  final bool accent;
  final VoidCallback onTap;

  const _QuickPresetChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.accent = false,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final Color bg = active
        ? khata.meal
        : accent
        ? khata.mealBg
        : khata.muted;
    final Color fg = active
        ? (khata.isDark ? AppColors.backgroundDark : Colors.white)
        : accent
        ? khata.meal
        : khata.mutedForeground;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Text(
            label,
            style: context.khataAmountStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepperActionButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool isPrimary;

  const _StepperActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isPrimary ? khata.mealBg : khata.muted,
        borderRadius: BorderRadius.circular(KhataRadius.control),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: isPrimary ? khata.meal : khata.foreground,
            ),
          ),
        ),
      ),
    );
  }
}
