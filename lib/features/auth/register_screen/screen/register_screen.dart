import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/membership_model.dart';
import '../../widgets/auth_widgets.dart';
import '../controller/register_screen_controller.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = RegisterScreenController.instance;
    final khata = context.khata;
    final l10n = context.l10n;

    return AuthPageShell(
      appBar: AppBar(title: Text(l10n.createAccount)),
      header: Obx(
        () => AuthBrandHeader(
          title: controller.isManagerSelected
              ? l10n.createMessGroup
              : l10n.joinMealKhata,
          subtitle: controller.isManagerSelected
              ? l10n.registerManagerSubtitle
              : l10n.registerMemberSubtitle,
          icon: controller.isManagerSelected
              ? Icons.admin_panel_settings_outlined
              : Icons.person_add_outlined,
        ),
      ),
      cardContent: AutofillGroup(
        child: Form(
          key: controller.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(
                () => SegmentedButton<MemberRole>(
                  segments: <ButtonSegment<MemberRole>>[
                    ButtonSegment<MemberRole>(
                      value: MemberRole.member,
                      label: Text(
                        l10n.roleMember,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      icon: const Icon(Icons.person_outline),
                    ),
                    ButtonSegment<MemberRole>(
                      value: MemberRole.manager,
                      label: Text(
                        l10n.roleManager,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      icon: const Icon(Icons.admin_panel_settings_outlined),
                    ),
                  ],
                  selected: <MemberRole>{controller.selectedRole.value},
                  onSelectionChanged: (selection) {
                    if (selection.isNotEmpty) {
                      controller.selectRole(selection.first);
                    }
                  },
                ),
              ),
              const SizedBox(height: KhataSpace.lg),
              TextFormField(
                controller: controller.nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: controller.validateName,
                decoration: InputDecoration(
                  labelText: l10n.fullNameLabel,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: KhataSpace.md),
              TextFormField(
                controller: controller.emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                validator: controller.validateEmail,
                decoration: InputDecoration(
                  labelText: l10n.emailLabel,
                  prefixIcon: const Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: KhataSpace.md),
              Obx(
                () => TextFormField(
                  controller: controller.passwordController,
                  obscureText: controller.isPasswordHidden.value,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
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
              const SizedBox(height: KhataSpace.md),
              Obx(
                () => TextFormField(
                  controller: controller.confirmPasswordController,
                  obscureText: controller.isConfirmPasswordHidden.value,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: controller.validateConfirmPassword,
                  decoration: InputDecoration(
                    labelText: l10n.confirmPasswordLabel,
                    prefixIcon: const Icon(Icons.lock_reset_outlined),
                    suffixIcon: IconButton(
                      onPressed: controller.toggleConfirmPasswordVisibility,
                      tooltip: controller.isConfirmPasswordHidden.value
                          ? l10n.showPasswordTooltip
                          : l10n.hidePasswordTooltip,
                      icon: Icon(
                        controller.isConfirmPasswordHidden.value
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: KhataSpace.md),
              Obx(
                () => controller.isManagerSelected
                    ? TextFormField(
                        controller: controller.groupNameController,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) =>
                            controller.submitRegistration(),
                        validator: controller.validateGroupName,
                        decoration: InputDecoration(
                          labelText: l10n.messGroupNameLabel,
                          hintText: l10n.messGroupNameHint,
                          prefixIcon: const Icon(Icons.groups_outlined),
                        ),
                      )
                    : TextFormField(
                        controller: controller.invitationCodeController,
                        keyboardType: TextInputType.number,
                        autocorrect: false,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) =>
                            controller.submitRegistration(),
                        validator: controller.validateInvitationCode,
                        decoration: InputDecoration(
                          labelText: l10n.invitationCodeLabel,
                          hintText: l10n.invitationCodeHint,
                          prefixIcon: const Icon(Icons.vpn_key_outlined),
                        ),
                      ),
              ),
              const SizedBox(height: KhataSpace.xl),
              Obx(() {
                final loading = controller.isLoading.value;
                return KhataButton.primary(
                  label: controller.isManagerSelected
                      ? l10n.createManagerAccount
                      : l10n.createAccount,
                  isLoading: loading,
                  onPressed: loading ? null : controller.submitRegistration,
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
            l10n.alreadyHaveAccount,
            style: context.khataText.bodyMedium?.copyWith(
              color: khata.mutedForeground,
            ),
          ),
          TextButton(
            onPressed: controller.goBackToLogin,
            child: Text(l10n.signIn),
          ),
        ],
      ),
    );
  }
}
