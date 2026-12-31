import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/localization/locale_controller.dart';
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
    final l10n = LocaleController.currentL10n;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreDeposits) {
      unawaited(AppEasyLoading.showLoading(l10n.savingPayment));
    }
    try {
      await _viewModel.addPaymentAsync(payment);
      unawaited(AppEasyLoading.showSuccess(l10n.paymentRecorded));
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
      unawaited(AppEasyLoading.showError(l10n.unableToSavePayment));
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
    final l10n = LocaleController.currentL10n;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreDeposits) {
      unawaited(AppEasyLoading.showLoading(l10n.updatingPayment));
    }
    try {
      await _viewModel.updatePaymentAsync(updated);
      unawaited(AppEasyLoading.showSuccess(l10n.paymentUpdated));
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
      unawaited(AppEasyLoading.showError(l10n.unableToUpdatePayment));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deletePayment(String id) async {
    if (!_authViewModel.guardPermission(AppPermission.manageDeposits)) return;
    if (isSaving.value) return;
    final l10n = LocaleController.currentL10n;

    isSaving.value = true;
    if (_viewModel.isUsingFirestoreDeposits) {
      unawaited(AppEasyLoading.showLoading(l10n.deletingPayment));
    }
    try {
      await _viewModel.deletePaymentAsync(id);
      if (_viewModel.isUsingFirestoreDeposits) {
        unawaited(AppEasyLoading.showSuccess(l10n.paymentDeleted));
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
      unawaited(AppEasyLoading.showError(l10n.unableToDeletePayment));
    } finally {
      isSaving.value = false;
    }
  }
}
