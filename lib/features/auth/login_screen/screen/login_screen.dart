import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/l10n_extensions.dart';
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
    final l10n = context.l10n;

    return AuthPageShell(
      header: AuthBrandHeader(
        title: l10n.welcomeTitle,
        subtitle: l10n.welcomeSubtitle,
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
                decoration: InputDecoration(
                  labelText: l10n.emailLabel,
                  hintText: l10n.emailHint,
                  prefixIcon: const Icon(Icons.email_outlined),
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
                    labelText: l10n.passwordLabel,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: controller.togglePasswordVisibility,
                      tooltip: controller.isPasswordHidden.value
                          ? l10n.showPasswordTooltip
                          : l10n.hidePasswordTooltip,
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
                  child: Text(l10n.forgotPasswordQuestion),
                ),
              ),
              const SizedBox(height: KhataSpace.sm),
              Obx(() {
                final loading = controller.isLoading.value;
                return KhataButton.primary(
                  label: l10n.signIn,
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
            l10n.dontHaveAccount,
            style: context.khataText.bodyMedium?.copyWith(
              color: khata.mutedForeground,
            ),
          ),
          TextButton(
            onPressed: controller.openRegister,
            child: Text(l10n.createAccount),
          ),
        ],
      ),
    );
  }
}
