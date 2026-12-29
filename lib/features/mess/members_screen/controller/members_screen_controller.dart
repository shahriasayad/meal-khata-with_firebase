import 'package:get/get.dart';

import '../../../../core/permissions/role_permissions.dart';
import '../../../../data/models/mess_models.dart';
import '../../../../features/auth/view_models/auth_view_model.dart';
import '../../../../features/mess/view_models/mess_view_model.dart';

class MembersScreenController extends GetxController {
  MembersScreenController()
    : _viewModel = Get.find<MessViewModel>(),
      _authViewModel = Get.find<AuthViewModel>();

  final MessViewModel _viewModel;
  final AuthViewModel _authViewModel;

  static MembersScreenController get instance =>
      Get.isRegistered<MembersScreenController>()
      ? Get.find<MembersScreenController>()
      : Get.put(MembersScreenController());

  bool get canManageMembers =>
      _authViewModel.hasPermission(AppPermission.manageMembers);

  List<Member> get members => _viewModel.members.toList();

  void addMember(String name) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    _viewModel.addMember(name);
  }

  void updateMember(String id, String name) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    _viewModel.updateMember(id, name);
  }

  void deleteMember(String id) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    _viewModel.deleteMember(id);
  }

  void reorderMembers(int oldIndex, int newIndex) {
    if (!_authViewModel.guardPermission(AppPermission.manageMembers)) return;
    _viewModel.reorderMembers(oldIndex, newIndex);
  }
}
