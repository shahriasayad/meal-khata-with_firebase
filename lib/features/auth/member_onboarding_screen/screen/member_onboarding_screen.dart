import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../widgets/auth_widgets.dart';
import '../controller/member_onboarding_screen_controller.dart';

class MemberOnboardingScreen extends StatelessWidget {
  const MemberOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MemberOnboardingScreenController.instance;
    final l10n = context.l10n;

    return Obx(() {
      final busy = controller.isBusy.value;
      final isPending = controller.isPendingApproval;

      return AuthPageShell(
        appBar: AppBar(
          title: Text(l10n.groupAccessTitle),
          actions: [
            KhataIconButton(
              icon: Icons.logout_outlined,
              tooltip: l10n.signOut,
              onPressed: busy ? null : controller.signOut,
            ),
          ],
        ),
        header: isPending
            ? AuthBrandHeader(
                title: l10n.awaitingApprovalTitle,
                subtitle: l10n.awaitingApprovalSubtitle,
                icon: Icons.hourglass_top_rounded,
                badgeLabel: l10n.pendingApprovalBadge,
                badgeTone: KhataBadgeTone.due,
              )
            : AuthBrandHeader(
                title: l10n.joinMessGroupTitle,
                subtitle: l10n.joinMessGroupSubtitle,
                icon: Icons.vpn_key_outlined,
              ),
        cardContent: isPending
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KhataButton.primary(
                    label: l10n.checkApprovalStatus,
                    icon: Icons.refresh_outlined,
                    isLoading: busy,
                    onPressed: busy ? null : controller.refreshApprovalStatus,
                  ),
                  const SizedBox(height: KhataSpace.md),
                  KhataButton.secondary(
                    label: l10n.signOut,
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
                      decoration: InputDecoration(
                        labelText: l10n.invitationCodeLabel,
                        hintText: l10n.invitationCodeHint,
                        prefixIcon: const Icon(Icons.key_outlined),
                      ),
                    ),
                    const SizedBox(height: KhataSpace.xl),
                    KhataButton.primary(
                      label: l10n.joinGroup,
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
                  child: Text(l10n.signOut),
                ),
              ),
      );
    });
  }
}
