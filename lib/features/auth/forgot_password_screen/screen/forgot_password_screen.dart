import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../widgets/auth_widgets.dart';
import '../controller/forgot_password_screen_controller.dart';

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ForgotPasswordScreenController.instance;
    final l10n = context.l10n;

    return AuthPageShell(
      appBar: AppBar(title: Text(l10n.resetPasswordTitle)),
      header: AuthBrandHeader(
        title: l10n.forgotPasswordTitle,
        subtitle: l10n.forgotPasswordSubtitle,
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
                decoration: InputDecoration(
                  labelText: l10n.emailLabel,
                  hintText: l10n.emailHint,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: KhataSpace.xl),
              Obx(() {
                final loading = controller.isLoading.value;
                return KhataButton.primary(
                  label: l10n.sendResetLink,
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
          child: Text(l10n.backToSignIn),
        ),
      ),
    );
  }
}
