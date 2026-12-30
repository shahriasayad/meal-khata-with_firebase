import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../widgets/auth_widgets.dart';
import '../controller/forgot_password_screen_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ForgotPasswordScreenController.instance;

    return AuthPageShell(
      appBar: AppBar(title: const Text('Reset Password')),
      header: const AuthBrandHeader(
        title: 'Forgot Password?',
        subtitle:
            'Enter your email address and we will send you a password reset link.',
        icon: Icons.mark_email_read_outlined,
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
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                onFieldSubmitted: (_) => controller.submitResetRequest(),
                validator: controller.validateEmail,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@example.com',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: KhataSpace.xl),
              Obx(() {
                final loading = controller.isLoading.value;
                return KhataButton.primary(
                  label: 'Send Reset Link',
                  isLoading: loading,
                  onPressed: loading ? null : controller.submitResetRequest,
                );
              }),
            ],
          ),
        ),
      ),
      footer: Center(
        child: TextButton(
          onPressed: controller.goBackToLogin,
          child: const Text('Back to Sign In'),
        ),
      ),
    );
  }
}
