import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../mess/home_screen/screen/home_screen.dart';
import '../../login_screen/screen/login_screen.dart';
import '../../member_onboarding_screen/screen/member_onboarding_screen.dart';
import '../controller/auth_gate_controller.dart';

class AuthGateScreen extends StatelessWidget {
  const AuthGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AuthGateController.instance;

    return Obx(() {
      if (controller.isInitializing) {
        return const Scaffold(
          body: Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
        );
      }

      if (!controller.isAuthenticated) {
        return const LoginScreen();
      }

      if (!controller.canEnterProtectedApp) {
        return const MemberOnboardingScreen();
      }

      return const HomeScreen();
    });
  }
}
