import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/widgets/khata_ledger.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';
import '../../../notes/controller/notes_controller.dart';

enum DashboardMemberFilter { all, due, advance, settled }

class DashboardScreenController extends GetxController {
  DashboardScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  final memberFilter = DashboardMemberFilter.all.obs;

  static DashboardScreenController get instance =>
      Get.isRegistered<DashboardScreenController>()
      ? Get.find<DashboardScreenController>()
      : Get.put(DashboardScreenController());

  List<Member> get members => _viewModel.members;
  double get totalMeals => _viewModel.totalMeals;
  double get totalExpenses => _viewModel.totalExpenses;
  double get mealRate => _viewModel.mealRate;
  double get totalPaid => _viewModel.totalPaid;
  double get remainingBalance => _viewModel.remainingBalance;
  String get monthLabel => _viewModel.monthLabel;
  String? get activeGroupName => _authViewModel.activeGroup.value?.name;

  bool get canManageMeals =>
      _authViewModel.hasPermission(AppPermission.manageMeals);
  bool get canManageDeposits =>
      _authViewModel.hasPermission(AppPermission.manageDeposits);

  bool get isSyncLoading => _viewModel.isFinancialSyncLoading;
  String? get syncError => _viewModel.financialSyncError;

  void retrySync() => _viewModel.retryAllFinancialSync();

  void setMemberFilter(DashboardMemberFilter filter) {
    memberFilter.value = filter;
  }

  double get todayMealsTotal {
    final todayKey = DateFormat('yyyy-MM-dd').format(DateTime.now());
    return _viewModel.mealEntries
        .where((e) => e.date == todayKey)
        .fold(0.0, (sum, e) => sum + e.meals);
  }

  List<MapEntry<String, double>> get topExpenseCategories {
    final entries = _viewModel.monthExpenseCategoryBreakdown.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  int countByStatus(KhataBalanceStatus status) {
    int count = 0;
    for (final member in _viewModel.members) {
      if (KhataBalanceStatus.fromBalance(memberBalance(member.id)) == status) {
        count++;
      }
    }
    return count;
  }

  List<Member> get filteredMembers {
    final filter = memberFilter.value;
    final list = _viewModel.members.toList();
    if (filter == DashboardMemberFilter.all) return list;
    return list.where((member) {
      final status = KhataBalanceStatus.fromBalance(memberBalance(member.id));
      return switch (filter) {
        DashboardMemberFilter.all => true,
        DashboardMemberFilter.due => status == KhataBalanceStatus.due,
        DashboardMemberFilter.advance => status == KhataBalanceStatus.advance,
        DashboardMemberFilter.settled => status == KhataBalanceStatus.settled,
      };
    }).toList();
  }

  double memberMeals(String memberId) => _viewModel.memberMeals(memberId);
  double memberGrossCost(String memberId) =>
      _viewModel.memberGrossCost(memberId);
  double memberPaid(String memberId) => _viewModel.memberPaid(memberId);
  double memberBalance(String memberId) => _viewModel.memberBalance(memberId);

  void prevMonth() => _viewModel.prevMonth();
  void nextMonth() => _viewModel.nextMonth();
  void openDrawer() => scaffoldKey.currentState?.openDrawer();
  void wipeAllData() {
    if (!_authViewModel.guardPermission(AppPermission.restoreOrWipeData)) {
      return;
    }
    _viewModel.wipeAllData();
    NotesController.reloadIfRegistered();
  }
}
