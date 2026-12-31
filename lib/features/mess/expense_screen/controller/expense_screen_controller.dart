import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../data/repositories/expense_repository.dart';
import '../../../../data/repositories/role_repository.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';

class ExpenseScreenController extends GetxController {
  ExpenseScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;
  final isSaving = false.obs;

  /// 0 = Spending (Expenses), 1 = Deposits (Payments)
  final activeSegment = 0.obs;
  final selectedCategoryFilter = RxnString();

  static ExpenseScreenController get instance =>
      Get.isRegistered<ExpenseScreenController>()
      ? Get.find<ExpenseScreenController>()
      : Get.put(ExpenseScreenController());

  bool get canManageExpenses =>
      _authViewModel.hasPermission(AppPermission.manageExpenses);

  bool get isLoadingExpenses => _viewModel.isExpensesLoading.value;
  String? get expensesError => _viewModel.expensesError.value;

  List<Expense> get monthExpenses => _viewModel.monthExpenses;

  List<Expense> get sortedMonthExpenses {
    final copy = List<Expense>.from(_viewModel.monthExpenses);
    copy.sort((a, b) => b.date.compareTo(a.date));
    return copy;
  }

  List<Expense> get filteredExpenses {
    final filter = selectedCategoryFilter.value;
    final list = sortedMonthExpenses;
    if (filter == null || filter.isEmpty) return list;
    return list.where((e) => e.category == filter).toList();
  }

  double get filteredExpensesTotal =>
      filteredExpenses.fold(0.0, (sum, e) => sum + e.amount);

  Map<String, double> get categoryTotals =>
      _viewModel.monthExpenseCategoryBreakdown;

  List<MapEntry<String, List<Expense>>> get expensesGroupedByDate {
    final grouped = <String, List<Expense>>{};
    for (final expense in filteredExpenses) {
      grouped.putIfAbsent(expense.date, () => <Expense>[]).add(expense);
    }
    return grouped.entries.toList();
  }

  double get totalExpenses => _viewModel.totalExpenses;
  double get totalPaid => _viewModel.totalPaid;
  double get remainingBalance => _viewModel.remainingBalance;
  String get monthLabel => _viewModel.monthLabel;
  String get selectedMonth => _viewModel.selectedMonth.value;
  String get currencySymbol => _viewModel.currencySymbol.value;
  bool get isUsingFirestoreExpenses => _viewModel.isUsingFirestoreExpenses;
  List<String> get categories => _viewModel.categories.toList();
  List<Member> get members => _viewModel.members.toList();

  void setSegment(int index) {
    activeSegment.value = index;
  }

  void setCategoryFilter(String? category) {
    if (selectedCategoryFilter.value == category) {
      selectedCategoryFilter.value = null;
    } else {
      selectedCategoryFilter.value = category;
    }
  }

  void prevMonth() {
    selectedCategoryFilter.value = null;
    _viewModel.prevMonth();
  }

  void nextMonth() {
    selectedCategoryFilter.value = null;
    _viewModel.nextMonth();
  }

  void retrySync() => _viewModel.retryExpensesSync();

  String getMemberName(String id) {
    final match = _viewModel.members.firstWhereOrNull((m) => m.id == id);
    return match?.name ?? LocaleController.currentL10n.formerMember;
  }

  Future<bool> saveExpense(Expense expense, {required bool isUpdate}) async {
    if (!_authViewModel.guardPermission(AppPermission.manageExpenses)) {
      return false;
    }
    if (isSaving.value) return false;
    final l10n = LocaleController.currentL10n;
    final locale = LocaleController.currentLocale;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreExpenses) {
      unawaited(
        AppEasyLoading.showLoading(
          isUpdate ? l10n.updatingExpense : l10n.savingExpense,
        ),
      );
    }
    try {
      if (isUpdate) {
        await _viewModel.updateExpenseAsync(expense);
        unawaited(AppEasyLoading.showSuccess(l10n.expenseUpdated));
      } else {
        await _viewModel.addExpenseAsync(expense);
        final savedMonth = expense.monthKey;
        if (savedMonth != _viewModel.selectedMonth.value) {
          unawaited(
            AppEasyLoading.showSuccess(
              l10n.expenseAddedToMonth(
                KhataFormatters.formatMonthKey(savedMonth, locale, l10n),
              ),
            ),
          );
        } else {
          unawaited(AppEasyLoading.showSuccess(l10n.expenseAdded));
        }
      }
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
      return false;
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToSaveExpense));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteExpense(String id) async {
    if (!_authViewModel.guardPermission(AppPermission.manageExpenses)) return;
    if (isSaving.value) return;
    final l10n = LocaleController.currentL10n;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreExpenses) {
      unawaited(AppEasyLoading.showLoading(l10n.deletingExpense));
    }
    try {
      await _viewModel.deleteExpenseAsync(id);
      if (_viewModel.isUsingFirestoreExpenses) {
        unawaited(AppEasyLoading.showSuccess(l10n.expenseDeleted));
      }
    } on RoleAuthorizationException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } on AppAuthException catch (error) {
      unawaited(
        AppEasyLoading.showError(KhataL10nMapper.errorMessage(error, l10n)),
      );
    } catch (_) {
      unawaited(AppEasyLoading.showError(l10n.unableToDeleteExpense));
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> showExpenseDialog(
    BuildContext context, {
    Expense? existing,
  }) async {
    if (!_authViewModel.guardPermission(AppPermission.manageExpenses)) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _ExpenseFormSheet(
        controller: this,
        viewModel: _viewModel,
        existing: existing,
      ),
    );
  }
}

class _ExpenseFormSheet extends StatefulWidget {
  final ExpenseScreenController controller;
  final MessViewModel viewModel;
  final Expense? existing;

  const _ExpenseFormSheet({
    required this.controller,
    required this.viewModel,
    this.existing,
  });

  @override
  State<_ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<_ExpenseFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late String _category;
  late String _memberId;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final categories = widget.controller.categories;
    final members = widget.controller.members;
    _amountController = TextEditingController(
      text: existing?.amount.toString() ?? '',
    );
    _noteController = TextEditingController(text: existing?.note ?? '');
    _category =
        existing?.category ?? (categories.isNotEmpty ? categories.first : '');
    _memberId =
        existing?.memberId ?? (members.isNotEmpty ? members.first.id : '');
    _selectedDate = existing != null
        ? (DateTime.tryParse(existing.date) ?? _defaultDateForSelectedMonth())
        : _defaultDateForSelectedMonth();
  }

  DateTime _defaultDateForSelectedMonth() {
    final now = DateTime.now();
    final currentMonthKey = DateFormat('yyyy-MM').format(now);
    final selectedMonth = widget.controller.selectedMonth;
    if (selectedMonth == currentMonthKey || selectedMonth.length != 7) {
      return now;
    }
    final parts = selectedMonth.split('-');
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null || month < 1 || month > 12) {
      return now;
    }
    final lastDayOfMonth = DateTime(year, month + 1, 0);
    return now.isAfter(lastDayOfMonth) ? lastDayOfMonth : DateTime(year, month, 1);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final l10n = context.l10n;
    final locale = context.khataLocale;
    final existing = widget.existing;
    final members = widget.controller.members;
    final symbol = widget.controller.currencySymbol;
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 4,
          bottom: MediaQuery.viewInsetsOf(context).bottom + KhataSpace.lg,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                KhataSheetHeader(
                  title: existing == null
                      ? l10n.logExpenseTitle
                      : l10n.editExpenseTitle,
                  subtitle: l10n.expenseSheetSubtitle,
                ),
                const SizedBox(height: KhataSpace.lg),

                // Big Amount Field
                TextFormField(
                  controller: _amountController,
                  autofocus: existing == null,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: context.khataAmountStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: khata.expense,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.amountWithCurrency(symbol),
                    prefixText: '$symbol ',
                    prefixStyle: context.khataAmountStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: khata.expense,
                    ),
                  ),
                  validator: (val) {
                    final parsed = double.tryParse(val?.trim() ?? '');
                    if (parsed == null ||
                        !parsed.isFinite ||
                        parsed <= 0 ||
                        parsed > ExpenseRepository.maxAllowedAmount) {
                      return l10n.validationValidAmount;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: KhataSpace.lg),

                // Quick Date Row
                Text(
                  l10n.dateLabelUpper,
                  style: textTheme.labelSmall?.copyWith(
                    color: khata.mutedForeground,
                    letterSpacing: context.isBangla ? 0 : 0.8,
                  ),
                ),
                const SizedBox(height: KhataSpace.sm),
                Wrap(
                  spacing: KhataSpace.sm,
                  runSpacing: KhataSpace.sm,
                  children: [
                    KhataFilterPill(
                      label: l10n.today,
                      selected: _isSameDay(_selectedDate, today),
                      activeColor: khata.expense,
                      activeBg: khata.expenseBg,
                      onTap: () => setState(() => _selectedDate = today),
                    ),
                    KhataFilterPill(
                      label: l10n.yesterday,
                      selected: _isSameDay(_selectedDate, yesterday),
                      activeColor: khata.expense,
                      activeBg: khata.expenseBg,
                      onTap: () => setState(() => _selectedDate = yesterday),
                    ),
                    KhataFilterPill(
                      label: KhataFormatters.formatDateShort(
                        _selectedDate,
                        locale,
                      ),
                      selected:
                          !_isSameDay(_selectedDate, today) &&
                          !_isSameDay(_selectedDate, yesterday),
                      activeColor: khata.expense,
                      activeBg: khata.expenseBg,
                      onTap: () async {
                        final DateTime? picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2030),
                        );
                        if (picked != null && mounted) {
                          setState(() => _selectedDate = picked);
                        }
                      },
                    ),
                  ],
                ),

                const SizedBox(height: KhataSpace.lg),

                // 1-Tap Category Chips
                Text(
                  l10n.categoryLabelUpper,
                  style: textTheme.labelSmall?.copyWith(
                    color: khata.mutedForeground,
                    letterSpacing: context.isBangla ? 0 : 0.8,
                  ),
                ),
                const SizedBox(height: KhataSpace.sm),
                Obx(() {
                  final cats = <String>[
                    ...widget.viewModel.categories,
                    if (_category.isNotEmpty &&
                        !widget.viewModel.categories.contains(_category))
                      _category,
                  ];
                  return Wrap(
                    spacing: KhataSpace.sm,
                    runSpacing: KhataSpace.sm,
                    children: [
                      for (final item in cats)
                        KhataFilterPill(
                          label: KhataL10nMapper.categoryLabel(item, l10n),
                          selected: _category == item,
                          activeColor: khata.expense,
                          activeBg: khata.expenseBg,
                          onTap: () => setState(() => _category = item),
                        ),
                    ],
                  );
                }),

                if (members.isNotEmpty) ...[
                  const SizedBox(height: KhataSpace.lg),
                  Text(
                    l10n.shopperMemberLabelUpper,
                    style: textTheme.labelSmall?.copyWith(
                      color: khata.mutedForeground,
                      letterSpacing: context.isBangla ? 0 : 0.8,
                    ),
                  ),
                  const SizedBox(height: KhataSpace.sm),
                  if (members.length <= 8)
                    Wrap(
                      spacing: KhataSpace.sm,
                      runSpacing: KhataSpace.sm,
                      children: [
                        for (final m in members)
                          KhataFilterPill(
                            label: m.name,
                            selected: _memberId == m.id,
                            activeColor: khata.primaryInk,
                            activeBg: khata.primarySoft,
                            onTap: () => setState(() => _memberId = m.id),
                          ),
                      ],
                    )
                  else
                    DropdownButtonFormField<String>(
                      initialValue: members.any((m) => m.id == _memberId)
                          ? _memberId
                          : null,
                      items: members
                          .map(
                            (m) => DropdownMenuItem<String>(
                              value: m.id,
                              child: Text(m.name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _memberId = value ?? ''),
                      decoration: InputDecoration(labelText: l10n.memberLabel),
                    ),
                ],

                const SizedBox(height: KhataSpace.md),

                TextFormField(
                  controller: _noteController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l10n.noteOptionalLabel,
                    hintText: l10n.expenseNoteHint,
                  ),
                ),

                const SizedBox(height: KhataSpace.xl),

                Obx(() {
                  final saving = widget.controller.isSaving.value;
                  return Row(
                    children: [
                      Expanded(
                        child: KhataButton.secondary(
                          label: l10n.cancel,
                          onPressed: saving
                              ? null
                              : () => Navigator.pop(context),
                        ),
                      ),
                      const SizedBox(width: KhataSpace.md),
                      Expanded(
                        flex: 2,
                        child: KhataButton.primary(
                          label: existing == null
                              ? l10n.saveExpense
                              : l10n.updateExpense,
                          icon: Icons.check_rounded,
                          fullWidth: false,
                          isLoading: saving,
                          onPressed: saving
                              ? null
                              : () async {
                                  if (!(_formKey.currentState?.validate() ??
                                      false)) {
                                    return;
                                  }
                                  final double amount = double.parse(
                                    _amountController.text.trim(),
                                  );
                                  if (_category.isEmpty) {
                                    AppEasyLoading.showError(
                                      l10n.validationSelectCategory,
                                    );
                                    return;
                                  }
                                  if (members.isEmpty) {
                                    AppEasyLoading.showError(
                                      l10n.validationAddMembersInMenuFirst,
                                    );
                                    return;
                                  }
                                  if (_memberId.isEmpty) {
                                    AppEasyLoading.showError(
                                      l10n.validationSelectMember,
                                    );
                                    return;
                                  }
                                  final expense = Expense(
                                    id:
                                        existing?.id ??
                                        (widget
                                                .controller
                                                .isUsingFirestoreExpenses
                                            ? ''
                                            : DateTime.now()
                                                  .microsecondsSinceEpoch
                                                  .toString()),
                                    date: DateFormat(
                                      'yyyy-MM-dd',
                                    ).format(_selectedDate),
                                    amount: amount,
                                    category: _category,
                                    memberId: _memberId,
                                    note: _noteController.text.trim(),
                                    createdAt: existing?.createdAt,
                                  );
                                  final saved = await widget.controller
                                      .saveExpense(
                                        expense,
                                        isUpdate: existing != null,
                                      );
                                  if (saved && context.mounted) {
                                    Navigator.pop(context);
                                  }
                                },
                        ),
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
