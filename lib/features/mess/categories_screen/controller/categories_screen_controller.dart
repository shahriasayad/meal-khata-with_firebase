import 'dart:async';

import 'package:get/get.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../core/utils/app_easy_loading.dart';
import '../../../../data/remote/firebase/firebase_auth_error_mapper.dart';
import '../../../../data/repositories/role_repository.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';

class CategoriesScreenController extends GetxController {
  CategoriesScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;
  final isBusy = false.obs;

  static CategoriesScreenController get instance =>
      Get.isRegistered<CategoriesScreenController>()
      ? Get.find<CategoriesScreenController>()
      : Get.put(CategoriesScreenController());

  bool get canManageCategories =>
      _authViewModel.hasPermission(AppPermission.manageCategories);

  List<String> get categories => _viewModel.categories.toList();

  Future<bool> addCategoryAsync(String name) async {
    if (!_authViewModel.guardPermission(AppPermission.manageCategories)) {
      return false;
    }
    if (isBusy.value) return false;
    isBusy.value = true;
    try {
      await _viewModel.addCategoryAsync(name);
      unawaited(AppEasyLoading.showSuccess('Category added.'));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to add category right now.'),
      );
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  void addCategory(String name) {
    if (!_authViewModel.guardPermission(AppPermission.manageCategories)) return;
    _viewModel.addCategory(name);
  }

  Future<bool> deleteCategoryAsync(int index) async {
    if (!_authViewModel.guardPermission(AppPermission.manageCategories)) {
      return false;
    }
    if (isBusy.value) return false;
    isBusy.value = true;
    try {
      await _viewModel.deleteCategoryAsync(index);
      unawaited(AppEasyLoading.showSuccess('Category removed.'));
      return true;
    } on RoleAuthorizationException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } on AppAuthException catch (error) {
      unawaited(AppEasyLoading.showError(error.message));
      return false;
    } catch (_) {
      unawaited(
        AppEasyLoading.showError('Unable to remove category right now.'),
      );
      return false;
    } finally {
      isBusy.value = false;
    }
  }

  void deleteCategory(int index) {
    if (!_authViewModel.guardPermission(AppPermission.manageCategories)) return;
    _viewModel.deleteCategory(index);
  }
}
