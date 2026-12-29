import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';

class ExpenseScreenController extends GetxController {
  ExpenseScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;

  static ExpenseScreenController get instance =>
      Get.isRegistered<ExpenseScreenController>()
      ? Get.find<ExpenseScreenController>()
      : Get.put(ExpenseScreenController());

  bool get canManageExpenses =>
      _authViewModel.hasPermission(AppPermission.manageExpenses);

  List<Expense> get monthExpenses => _viewModel.monthExpenses;
  double get totalExpenses => _viewModel.totalExpenses;
  String get monthLabel => _viewModel.monthLabel;
  List<String> get categories => _viewModel.categories.toList();
  List<Member> get members => _viewModel.members.toList();

  String getMemberName(String id) {
    try {
      return _viewModel.members.firstWhere((m) => m.id == id).name;
    } catch (_) {
      return 'Unknown';
    }
  }

  void deleteExpense(String id) {
    if (!_authViewModel.guardPermission(AppPermission.manageExpenses)) return;
    _viewModel.deleteExpense(id);
  }

  Future<void> showExpenseDialog(
    BuildContext context, {
    Expense? existing,
  }) async {
    if (!_authViewModel.guardPermission(AppPermission.manageExpenses)) return;
    final amountController = TextEditingController(
      text: existing?.amount.toString() ?? '',
    );
    String category =
        existing?.category ?? (categories.isNotEmpty ? categories.first : '');
    String memberId = existing?.memberId ??
        (members.isNotEmpty ? members.first.id : '');
    DateTime selectedDate = existing != null
        ? DateFormat('yyyy-MM-dd').parse(existing.date)
        : DateTime.now();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Add Expense' : 'Edit Expense'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_today),
                  title: Text(DateFormat('dd MMM yyyy').format(selectedDate)),
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: ctx,
                      initialDate: selectedDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => selectedDate = picked);
                  },
                ),
                const Divider(height: 1),
                const SizedBox(height: 12),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount (৳)',
                    prefixText: '৳ ',
                  ),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => DropdownButtonFormField<String>(
                    initialValue: _viewModel.categories.contains(category)
                        ? category
                        : null,
                    items: _viewModel.categories
                        .map(
                          (item) => DropdownMenuItem<String>(
                            value: item,
                            child: Text(item),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => category = value ?? ''),
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),
                ),
                const SizedBox(height: 12),
                if (members.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: members.any((m) => m.id == memberId)
                        ? memberId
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
                        setState(() => memberId = value ?? ''),
                    decoration: const InputDecoration(labelText: 'Member'),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final double? amount = double.tryParse(
                  amountController.text.trim(),
                );
                if (amount == null || amount <= 0) {
                  AppEasyLoading.showError('Enter a valid amount.');
                  return;
                }
                if (category.isEmpty) {
                  AppEasyLoading.showError('Select a category.');
                  return;
                }
                if (members.isEmpty) {
                  AppEasyLoading.showError(
                    'Please add members in Settings first.',
                  );
                  return;
                }
                if (memberId.isEmpty) {
                  AppEasyLoading.showError('Select a member.');
                  return;
                }
                final expense = Expense(
                  id:
                      existing?.id ??
                      DateTime.now().millisecondsSinceEpoch.toString(),
                  date: DateFormat('yyyy-MM-dd').format(selectedDate),
                  amount: amount,
                  category: category,
                  memberId: memberId,
                );
                if (existing == null) {
                  _viewModel.addExpense(expense);
                  AppEasyLoading.showSuccess('Expense added.');
                } else {
                  _viewModel.updateExpense(expense);
                  AppEasyLoading.showSuccess('Expense updated.');
                }
                Navigator.pop(ctx);
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    amountController.dispose();
  }
}
