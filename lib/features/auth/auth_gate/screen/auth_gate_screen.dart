import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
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
        return const _AuthLoadingScreen();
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

class _AuthLoadingScreen extends StatelessWidget {
  const _AuthLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: khata.primary,
                  borderRadius: BorderRadius.circular(KhataRadius.card),
                  boxShadow: khata.cardShadow,
                ),
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.menu_book_outlined,
                    color: khata.onPrimary,
                    size: 32,
                  ),
                ),
              ),
              const SizedBox(height: KhataSpace.lg),
              Text('Meal Khata', style: textTheme.headlineSmall),
              const SizedBox(height: KhataSpace.xl),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: khata.primaryInk,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
