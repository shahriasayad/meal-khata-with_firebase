import 'package:get/get.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';

class CategoriesScreenController extends GetxController {
  CategoriesScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;

  static CategoriesScreenController get instance =>
      Get.isRegistered<CategoriesScreenController>()
      ? Get.find<CategoriesScreenController>()
      : Get.put(CategoriesScreenController());

  bool get canManageCategories =>
      _authViewModel.hasPermission(AppPermission.manageCategories);

  List<String> get categories => _viewModel.categories.toList();

  void addCategory(String name) {
    if (!_authViewModel.guardPermission(AppPermission.manageCategories)) return;
    _viewModel.addCategory(name);
  }

  void deleteCategory(int index) {
    if (!_authViewModel.guardPermission(AppPermission.manageCategories)) return;
    _viewModel.deleteCategory(index);
  }
}
