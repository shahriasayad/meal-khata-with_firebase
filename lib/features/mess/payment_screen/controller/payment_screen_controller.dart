import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../core/widgets/khata_ledger.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../data/repositories/role_repository.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';

enum DepositMemberFilter { all, due, advance }

class PaymentScreenController extends GetxController {
  PaymentScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;
  final isSaving = false.obs;
  final memberFilter = DepositMemberFilter.all.obs;

  static PaymentScreenController get instance =>
      Get.isRegistered<PaymentScreenController>()
      ? Get.find<PaymentScreenController>()
      : Get.put(PaymentScreenController());

  bool get canManageDeposits =>
      _authViewModel.hasPermission(AppPermission.manageDeposits);

  bool get isLoadingDeposits => _viewModel.isDepositsLoading.value;
  String? get depositsError => _viewModel.depositsError.value;

  List<Member> get members => _viewModel.members.toList();
  double get totalPaid => _viewModel.totalPaid;
  double get totalExpenses => _viewModel.totalExpenses;
  String get monthLabel => _viewModel.monthLabel;
  String get selectedMonth => _viewModel.selectedMonth.value;
  String get currencySymbol => _viewModel.currencySymbol.value;
  bool get isUsingFirestoreDeposits => _viewModel.isUsingFirestoreDeposits;
  double netDue() => totalExpenses - totalPaid;

  void prevMonth() => _viewModel.prevMonth();
  void nextMonth() => _viewModel.nextMonth();

  void setMemberFilter(DepositMemberFilter filter) {
    memberFilter.value = filter;
  }

  int get dueCount => members
      .where(
        (m) =>
            KhataBalanceStatus.fromBalance(balance(m.id)) ==
            KhataBalanceStatus.due,
      )
      .length;

  int get advanceCount => members
      .where(
        (m) =>
            KhataBalanceStatus.fromBalance(balance(m.id)) ==
            KhataBalanceStatus.advance,
      )
      .length;

  List<Member> get filteredMembers {
    final filter = memberFilter.value;
    final list = members;
    if (filter == DepositMemberFilter.all) return list;
    return list.where((m) {
      final status = KhataBalanceStatus.fromBalance(balance(m.id));
      return switch (filter) {
        DepositMemberFilter.all => true,
        DepositMemberFilter.due => status == KhataBalanceStatus.due,
        DepositMemberFilter.advance => status == KhataBalanceStatus.advance,
      };
    }).toList();
  }

  double grossCost(String memberId) => _viewModel.memberGrossCost(memberId);
  double paid(String memberId) => _viewModel.memberPaid(memberId);
  double balance(String memberId) => _viewModel.memberBalance(memberId);
  List<Payment> paymentsFor(String memberId) =>
      _viewModel.memberMonthPayments(memberId);

  void retrySync() => _viewModel.retryDepositsSync();

  Future<bool> addPayment(Payment payment) async {
    if (!_authViewModel.guardPermission(AppPermission.manageDeposits)) {
      return false;
    }
    if (isSaving.value) return false;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreDeposits) {
      unawaited(AppEasyLoading.showLoading('Saving payment...'));
    }
    try {
      await _viewModel.addPaymentAsync(payment);
      unawaited(AppEasyLoading.showSuccess('Payment recorded.'));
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
          'Unable to save payment. Check your connection and try again.',
        ),
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> updatePayment(Payment updated) async {
    if (!_authViewModel.guardPermission(AppPermission.manageDeposits)) {
      return false;
    }
    if (isSaving.value) return false;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreDeposits) {
      unawaited(AppEasyLoading.showLoading('Updating payment...'));
    }
    try {
      await _viewModel.updatePaymentAsync(updated);
      unawaited(AppEasyLoading.showSuccess('Payment updated.'));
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
          'Unable to update payment. Check your connection and try again.',
        ),
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deletePayment(String id) async {
    if (!_authViewModel.guardPermission(AppPermission.manageDeposits)) return;
    if (isSaving.value) return;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreDeposits) {
      unawaited(AppEasyLoading.showLoading('Deleting payment...'));
    }
    try {
      await _viewModel.deletePaymentAsync(id);
      if (_viewModel.isUsingFirestoreDeposits) {
        unawaited(AppEasyLoading.showSuccess('Payment deleted.'));
      }
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
    } catch (_) {
      unawaited(
        AppEasyLoading.showError(
          'Unable to delete payment. Check your connection and try again.',
        ),
      );
    } finally {
      isSaving.value = false;
    }
  }
}
