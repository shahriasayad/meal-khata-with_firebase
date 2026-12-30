import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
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

  double get totalExpenses => _viewModel.totalExpenses;
  String get monthLabel => _viewModel.monthLabel;
  List<String> get categories => _viewModel.categories.toList();
  List<Member> get members => _viewModel.members.toList();

  void setSegment(int index) {
    activeSegment.value = index;
  }

  void retrySync() => _viewModel.retryExpensesSync();

  String getMemberName(String id) {
    try {
      return _viewModel.members.firstWhere((m) => m.id == id).name;
    } catch (_) {
      return 'Unknown';
    }
  }

  Future<bool> saveExpense(
    Expense expense, {
    required bool isUpdate,
  }) async {
    if (!_authViewModel.guardPermission(AppPermission.manageExpenses)) {
      return false;
    }
    if (isSaving.value) return false;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreExpenses) {
      unawaited(
        AppEasyLoading.showLoading(
          isUpdate ? 'Updating expense...' : 'Saving expense...',
        ),
      );
    }
    try {
      if (isUpdate) {
        await _viewModel.updateExpenseAsync(expense);
        unawaited(AppEasyLoading.showSuccess('Expense updated.'));
      } else {
        await _viewModel.addExpenseAsync(expense);
        unawaited(AppEasyLoading.showSuccess('Expense added.'));
      }
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to save expense. Check your connection and try again.',
        ),
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteExpense(String id) async {
    if (!_authViewModel.guardPermission(AppPermission.manageExpenses)) return;
    if (isSaving.value) return;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreExpenses) {
      unawaited(AppEasyLoading.showLoading('Deleting expense...'));
    }
    try {
      await _viewModel.deleteExpenseAsync(id);
      if (_viewModel.isUsingFirestoreExpenses) {
        unawaited(AppEasyLoading.showSuccess('Expense deleted.'));
      }
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to delete expense. Check your connection and try again.',
        ),
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> showExpenseDialog(
    BuildContext context, {
    Expense? existing,
  }) async {
    if (!_authViewModel.guardPermission(AppPermission.manageExpenses)) return;
    await showDialog<void>(
      context: context,
      builder: (_) => _ExpenseFormDialog(
        controller: this,
        viewModel: _viewModel,
        existing: existing,
      ),
    );
  }
}

class _ExpenseFormDialog extends StatefulWidget {
  final ExpenseScreenController controller;
  final MessViewModel viewModel;
  final Expense? existing;

  const _ExpenseFormDialog({
    required this.controller,
    required this.viewModel,
    this.existing,
  });

  @override
  State<_ExpenseFormDialog> createState() => _ExpenseFormDialogState();
}

class _ExpenseFormDialogState extends State<_ExpenseFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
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
    _category =
        existing?.category ?? (categories.isNotEmpty ? categories.first : '');
    _memberId =
        existing?.memberId ?? (members.isNotEmpty ? members.first.id : '');
    _selectedDate = existing != null
        ? DateFormat('yyyy-MM-dd').parse(existing.date)
        : DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final existing = widget.existing;
    final members = widget.controller.members;

    return AlertDialog(
      title: Text(existing == null ? 'Add Expense' : 'Edit Expense'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              KhataCard(
                color: khata.muted,
                elevated: false,
                radius: KhataRadius.control,
                padding: const EdgeInsets.symmetric(
                  horizontal: KhataSpace.md,
                  vertical: KhataSpace.md,
                ),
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
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        Icons.calendar_today_outlined,
                        size: 18,
                        color: khata.primaryInk,
                      ),
                    ),
                    const SizedBox(width: KhataSpace.sm),
                    Expanded(
                      child: Text(
                        DateFormat('dd MMM yyyy').format(_selectedDate),
                        style: context.khataText.titleSmall,
                      ),
                    ),
                    ExcludeSemantics(
                      child: Icon(
                        Icons.edit_calendar_outlined,
                        size: 18,
                        color: khata.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: KhataSpace.md),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount (৳)',
                  prefixText: '৳ ',
                ),
                validator: (val) {
                  final parsed = double.tryParse(val?.trim() ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: KhataSpace.md),
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: widget.viewModel.categories.contains(_category)
                      ? _category
                      : null,
                  items: widget.viewModel.categories
                      .map(
                        (item) => DropdownMenuItem<String>(
                          value: item,
                          child: Text(item),
                        ),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _category = value ?? ''),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
              ),
              const SizedBox(height: KhataSpace.md),
              if (members.isNotEmpty)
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
                  decoration: const InputDecoration(labelText: 'Member'),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        KhataButton(
          label: 'Save',
          onPressed: () async {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final double amount = double.parse(_amountController.text.trim());
            if (_category.isEmpty) {
              AppEasyLoading.showError('Select a category.');
              return;
            }
            if (members.isEmpty) {
              AppEasyLoading.showError(
                'Please add members in Settings first.',
              );
              return;
            }
            if (_memberId.isEmpty) {
              AppEasyLoading.showError('Select a member.');
              return;
            }
            final expense = Expense(
              id:
                  existing?.id ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              date: DateFormat('yyyy-MM-dd').format(_selectedDate),
              amount: amount,
              category: _category,
              memberId: _memberId,
              note: existing?.note ?? '',
              createdAt: existing?.createdAt,
            );
            final saved = await widget.controller.saveExpense(
              expense,
              isUpdate: existing != null,
            );
            if (saved && context.mounted) {
              Navigator.pop(context);
            }
          },
        ),
      ],
    );
  }
}
