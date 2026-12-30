import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../widgets/auth_widgets.dart';
import '../controller/member_onboarding_screen_controller.dart';

class MemberOnboardingScreen extends StatelessWidget {
  const MemberOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MemberOnboardingScreenController.instance;

    return Obx(() {
      final busy = controller.isBusy.value;
      final isPending = controller.isPendingApproval;

      return AuthPageShell(
        appBar: AppBar(
          title: const Text('Group Access'),
          actions: [
            KhataIconButton(
              icon: Icons.logout_outlined,
              tooltip: 'Sign Out',
              onPressed: busy ? null : controller.signOut,
            ),
          ],
        ),
        header: isPending
            ? const AuthBrandHeader(
                title: 'Awaiting Manager Approval',
                subtitle:
                    'Your invitation was redeemed and your membership request is pending approval from your Mess Manager.',
                icon: Icons.hourglass_top_rounded,
                badgeLabel: 'Pending Approval',
                badgeTone: KhataBadgeTone.due,
              )
            : const AuthBrandHeader(
                title: 'Join a Mess Group',
                subtitle:
                    'Enter a valid 4-digit invitation code from your Mess Manager to join your group.',
                icon: Icons.vpn_key_outlined,
              ),
        cardContent: isPending
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KhataButton.primary(
                    label: 'Check Approval Status',
                    icon: Icons.refresh_outlined,
                    isLoading: busy,
                    onPressed: busy ? null : controller.refreshApprovalStatus,
                  ),
                  const SizedBox(height: KhataSpace.md),
                  KhataButton.secondary(
                    label: 'Sign Out',
                    icon: Icons.logout_outlined,
                    fullWidth: true,
                    onPressed: busy ? null : controller.signOut,
                  ),
                ],
              )
            : Form(
                key: controller.formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: controller.codeController,
                      keyboardType: TextInputType.number,
                      autocorrect: false,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => controller.redeemCode(),
                      validator: controller.validateInvitationCode,
                      decoration: const InputDecoration(
                        labelText: 'Invitation Code',
                        hintText: '4-digit code (e.g. 1234)',
                        prefixIcon: Icon(Icons.key_outlined),
                      ),
                    ),
                    const SizedBox(height: KhataSpace.xl),
                    KhataButton.primary(
                      label: 'Join Group',
                      isLoading: busy,
                      onPressed: busy ? null : controller.redeemCode,
                    ),
                  ],
                ),
              ),
        footer: isPending
            ? null
            : Center(
                child: TextButton(
                  onPressed: busy ? null : controller.signOut,
                  child: const Text('Sign Out'),
                ),
              ),
      );
    });
  }
}
