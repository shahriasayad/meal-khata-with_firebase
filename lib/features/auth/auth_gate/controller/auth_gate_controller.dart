import 'package:get/get.dart';

import '../../view_models/auth_view_model.dart';

class AuthGateController extends GetxController {
  AuthGateController() : _authViewModel = Get.find<AuthViewModel>();

  final AuthViewModel _authViewModel;

  static AuthGateController get instance =>
      Get.isRegistered<AuthGateController>()
      ? Get.find<AuthGateController>()
      : Get.put(AuthGateController());

  bool get isInitializing =>
      _authViewModel.isInitializing.value ||
      _authViewModel.isResolvingSession.value;
  bool get isAuthenticated => _authViewModel.isAuthenticated;
  bool get canEnterProtectedApp => _authViewModel.canEnterProtectedApp;
}
