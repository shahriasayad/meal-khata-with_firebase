import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/screen_util.dart';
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
            padding: EdgeInsets.all(24.w),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420.w),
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
                    24.vSpace,
                    TextFormField(
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autocorrect: false,
                      onFieldSubmitted: (_) => controller.submitResetRequest(),
                      validator: controller.validateEmail,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    20.vSpace,
                    Obx(() {
                      final loading = controller.isLoading.value;
                      return SizedBox(
                        height: 48.h,
                        child: ElevatedButton(
                          onPressed: loading
                              ? null
                              : controller.submitResetRequest,
                          child: Text(
                            'Send Reset Link',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }),
                    12.vSpace,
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
