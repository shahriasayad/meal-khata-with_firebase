import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';
import '../../../notes/controller/notes_controller.dart';

class DashboardScreenController extends GetxController {
  DashboardScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;
  final scaffoldKey = GlobalKey<ScaffoldState>();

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

  bool get isSyncLoading => _viewModel.isFinancialSyncLoading;
  String? get syncError => _viewModel.financialSyncError;

  void retrySync() => _viewModel.retryAllFinancialSync();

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
