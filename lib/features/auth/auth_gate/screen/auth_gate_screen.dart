import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/l10n_extensions.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final logoAsset = isDark
        ? 'assets/logo/splash_dark.jpg'
        : 'assets/logo/splash_light.jpg';

    return Scaffold(
      backgroundColor: isDark ? khata.canvas : khata.card,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset(
                  logoAsset,
                  width: 112,
                  height: 112,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: KhataSpace.lg),
              Text(
                context.l10n.appTitle,
                style: textTheme.headlineSmall?.copyWith(
                  color: khata.foreground,
                ),
              ),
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
