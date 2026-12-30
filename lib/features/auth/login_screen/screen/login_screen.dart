import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../widgets/auth_widgets.dart';
import '../controller/login_screen_controller.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LoginScreenController.instance;
    final khata = context.khata;

    return AuthPageShell(
      header: const AuthBrandHeader(
        title: 'Welcome to Meal Khata',
        subtitle: 'Sign in to manage your mess meals & expenses',
        icon: Icons.menu_book_outlined,
      ),
      cardContent: AutofillGroup(
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                validator: controller.validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: KhataSpace.lg),
              Obx(
                () => TextFormField(
                  controller: controller.passwordController,
                  obscureText: controller.isPasswordHidden.value,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => controller.submitLogin(),
                  validator: controller.validatePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: controller.togglePasswordVisibility,
                      tooltip: controller.isPasswordHidden.value
                          ? 'Show password'
                          : 'Hide password',
                      icon: Icon(
                        controller.isPasswordHidden.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: KhataSpace.xs),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: controller.openForgotPassword,
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: KhataSpace.sm),
              Obx(() {
                final loading = controller.isLoading.value;
                return KhataButton.primary(
                  label: 'Sign In',
                  isLoading: loading,
                  onPressed: loading ? null : controller.submitLogin,
                );
              }),
            ],
          ),
        ),
      ),
      footer: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            "Don't have an account?",
            style: context.khataText.bodyMedium?.copyWith(
              color: khata.mutedForeground,
            ),
          ),
          TextButton(
            onPressed: controller.openRegister,
            child: const Text('Create Account'),
          ),
        ],
      ),
    );
  }
}
