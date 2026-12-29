import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../widgets/auth_widgets.dart';
import '../controller/forgot_password_screen_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ForgotPasswordScreenController.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthBrandHeader(
                      title: 'Forgot Password?',
                      subtitle:
                          'Enter your email address and we will send you a password reset link.',
                      icon: Icons.mark_email_read_outlined,
                    ),
                    const SizedBox(height: 24),
                    Obx(() {
                      final error = controller.errorMessage.value;
                      if (error != null && error.isNotEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: AuthFeedbackBanner(message: error),
                        );
                      }
                      final success = controller.successMessage.value;
                      if (success != null && success.isNotEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: AuthFeedbackBanner(
                            message: success,
                            isError: false,
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    TextFormField(
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      onChanged: (_) => controller.clearMessages(),
                      onFieldSubmitted: (_) => controller.submitResetRequest(),
                      validator: controller.validateEmail,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Obx(() {
                      final loading = controller.isLoading.value;
                      return SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: loading
                              ? null
                              : controller.submitResetRequest,
                          child: loading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                  ),
                                )
                              : const Text(
                                  'Send Reset Link',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      );
                    }),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: controller.goBackToLogin,
                      child: const Text('Back to Sign In'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
