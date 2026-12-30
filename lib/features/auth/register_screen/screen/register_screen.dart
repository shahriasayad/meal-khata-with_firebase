import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/screen_util.dart';
import '../../../../data/models/membership_model.dart';
import '../../widgets/auth_widgets.dart';
import '../controller/register_screen_controller.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = RegisterScreenController.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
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
                    Obx(
                      () => AuthBrandHeader(
                        title: controller.isManagerSelected
                            ? 'Create Mess Group'
                            : 'Join Meal Khata',
                        subtitle: controller.isManagerSelected
                            ? 'Register as Manager to create a new Mess Group'
                            : 'Register as Member with your group invitation code',
                        icon: controller.isManagerSelected
                            ? Icons.admin_panel_settings_outlined
                            : Icons.person_add_alt_1,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Obx(
                      () => SegmentedButton<MemberRole>(
                        segments: const <ButtonSegment<MemberRole>>[
                          ButtonSegment<MemberRole>(
                            value: MemberRole.member,
                            label: Text('Member'),
                            icon: Icon(Icons.person_outline),
                          ),
                          ButtonSegment<MemberRole>(
                            value: MemberRole.manager,
                            label: Text('Manager'),
                            icon: Icon(Icons.admin_panel_settings_outlined),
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
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: controller.nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: controller.validateName,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      validator: controller.validateEmail,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Obx(
                      () => TextFormField(
                        controller: controller.passwordController,
                        obscureText: controller.isPasswordHidden.value,
                        textInputAction: TextInputAction.next,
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
                    const SizedBox(height: 14),
                    Obx(
                      () => TextFormField(
                        controller: controller.confirmPasswordController,
                        obscureText: controller.isConfirmPasswordHidden.value,
                        textInputAction: TextInputAction.next,
                        validator: controller.validateConfirmPassword,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          prefixIcon: const Icon(Icons.lock_reset_outlined),
                          suffixIcon: IconButton(
                            onPressed:
                                controller.toggleConfirmPasswordVisibility,
                            tooltip: controller.isConfirmPasswordHidden.value
                                ? 'Show password'
                                : 'Hide password',
                            icon: Icon(
                              controller.isConfirmPasswordHidden.value
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Obx(
                      () => controller.isManagerSelected
                          ? TextFormField(
                              controller: controller.groupNameController,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) =>
                                  controller.submitRegistration(),
                              validator: controller.validateGroupName,
                              decoration: const InputDecoration(
                                labelText: 'Mess Group Name',
                                hintText: 'e.g. North Mess',
                                prefixIcon: Icon(Icons.groups_outlined),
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
                              decoration: const InputDecoration(
                                labelText: 'Invitation Code',
                                hintText: '4-digit code (e.g. 1234)',
                                prefixIcon: Icon(Icons.vpn_key_outlined),
                              ),
                            ),
                    ),
                    22.vSpace,
                    Obx(() {
                      final loading = controller.isLoading.value;
                      return SizedBox(
                        height: 48.h,
                        child: ElevatedButton(
                          onPressed: loading
                              ? null
                              : controller.submitRegistration,
                          child: Text(
                            controller.isManagerSelected
                                ? 'Create Manager Account'
                                : 'Create Account',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      );
                    }),
                    16.vSpace,
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Already have an account?',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                        TextButton(
                          onPressed: controller.goBackToLogin,
                          child: const Text('Sign In'),
                        ),
                      ],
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
