import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Entry'),
        actions: [
          Obx(() {
            if (!controller.canManageMeals) return const SizedBox.shrink();
            return TextButton.icon(
              onPressed: controller.copyPreviousDay,
              icon: const Icon(Icons.copy_all_outlined, size: 18),
              label: const Text('Copy Prev'),
            );
          }),
          const SizedBox(width: KhataSpace.xs),
        ],
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          final canManage = controller.canManageMeals;
          final isLoading = controller.isLoadingMeals;
          final syncError = controller.mealsError;
          final memberList = controller.members;

          if (memberList.isEmpty) {
            return const KhataEmptyState(
              icon: Icons.restaurant_outlined,
              title: 'No members yet',
              message: 'Add members from Menu before recording daily meals.',
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  KhataSpace.sm,
                  gutter,
                  KhataSpace.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MealDateBar(
                      dateLabel: controller.formattedDateLabel(),
                      dailyTotal: controller.dailyTotalMeals,
                      onPreviousDay: controller.previousDay,
                      onNextDay: controller.nextDay,
                      onPickDate: () => controller.pickDate(context),
                    ),
                    KhataSyncBanner(
                      isLoading: isLoading,
                      errorMessage: syncError,
                      onRetry: controller.retrySync,
                      margin: const EdgeInsets.only(top: KhataSpace.md),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    gutter,
                    KhataSpace.xs,
                    gutter,
                    KhataSpace.xl,
                  ),
                  itemCount: memberList.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: KhataSpace.sm),
                  itemBuilder: (_, int index) {
                    final member = memberList[index];
                    return _MealMemberStepperRow(
                      key: ValueKey(member.id),
                      member: member,
                      canManage: canManage,
                      textController: controller.controllerFor(member.id),
                      onDecrement: () => controller.decrement(member.id, 1),
                      onIncrement: () => controller.increment(member.id, 1),
                      onChanged: (_) => controller.notifyInputChanged(),
                    );
                  },
                ),
              ),
              if (canManage)
                KhataDockedActionBar(
                  child: Obx(
                    () => KhataButton.primary(
                      label: 'Save Meals',
                      icon: Icons.check_rounded,
                      isLoading: controller.isSaving.value,
                      onPressed: controller.isSaving.value
                          ? null
                          : controller.saveMeals,
                    ),
                  ),
                ),
            ],
          );
        }),
      ),
    );
  }
}

class _MealDateBar extends StatelessWidget {
  final String dateLabel;
  final double dailyTotal;
  final VoidCallback onPreviousDay;
  final VoidCallback onNextDay;
  final VoidCallback onPickDate;

  const _MealDateBar({
    required this.dateLabel,
    required this.dailyTotal,
    required this.onPreviousDay,
    required this.onNextDay,
    required this.onPickDate,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.xs,
        vertical: KhataSpace.xs,
      ),
      child: Row(
        children: [
          KhataIconButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Previous day',
            color: khata.foreground,
            onPressed: onPreviousDay,
          ),
          Expanded(
            child: InkWell(
              onTap: onPickDate,
              borderRadius: BorderRadius.circular(KhataRadius.control),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: KhataSpace.sm,
                  vertical: KhataSpace.sm,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.calendar_today_outlined,
                            size: 15,
                            color: khata.primaryInk,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            dateLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Day total: ${dailyTotal.toStringAsFixed(1)} meals',
                      style: context.khataAmountStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: khata.primaryInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          KhataIconButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Next day',
            color: khata.foreground,
            onPressed: onNextDay,
          ),
        ],
      ),
    );
  }
}

class _MealMemberStepperRow extends StatelessWidget {
  final Member member;
  final bool canManage;
  final TextEditingController textController;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final ValueChanged<String> onChanged;

  const _MealMemberStepperRow({
    super.key,
    required this.member,
    required this.canManage,
    required this.textController,
    required this.onDecrement,
    required this.onIncrement,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      padding: const EdgeInsets.symmetric(
        horizontal: KhataSpace.md,
        vertical: KhataSpace.sm,
      ),
      child: Row(
        children: [
          KhataAvatar(name: member.name, radius: 19),
          const SizedBox(width: KhataSpace.md),
          Expanded(
            child: Text(
              member.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium,
            ),
          ),
          const SizedBox(width: KhataSpace.sm),
          if (canManage)
            _StepperActionButton(
              icon: Icons.remove_rounded,
              tooltip: 'Decrease meals for ${member.name}',
              onPressed: onDecrement,
              isPrimary: false,
            ),
          const SizedBox(width: KhataSpace.xs),
          SizedBox(
            width: 60,
            child: TextField(
              controller: textController,
              readOnly: !canManage,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textAlign: TextAlign.center,
              style: context.khataAmountStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              decoration: InputDecoration(
                hintText: '0',
                filled: true,
                fillColor: canManage ? khata.canvas : khata.muted,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 6,
                ),
              ),
              onChanged: onChanged,
            ),
          ),
          const SizedBox(width: KhataSpace.xs),
          if (canManage)
            _StepperActionButton(
              icon: Icons.add_rounded,
              tooltip: 'Increase meals for ${member.name}',
              onPressed: onIncrement,
              isPrimary: true,
            ),
        ],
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
        color: isPrimary ? khata.primarySoft : khata.muted,
        borderRadius: BorderRadius.circular(KhataRadius.control),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: KhataSpace.minTouchTarget,
            height: KhataSpace.minTouchTarget,
            child: Icon(
              icon,
              size: 20,
              color: isPrimary ? khata.primaryInk : khata.foreground,
            ),
          ),
        ),
      ),
    );
  }
}
