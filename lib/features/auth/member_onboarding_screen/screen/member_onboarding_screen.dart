import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/utils/screen_util.dart';
import '../../widgets/auth_widgets.dart';
import '../controller/member_onboarding_screen_controller.dart';

class MemberOnboardingScreen extends StatelessWidget {
  const MemberOnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = MemberOnboardingScreenController.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Access'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Sign Out',
            onPressed: controller.signOut,
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(24.w),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 420.w),
              child: Obx(() {
                final busy = controller.isBusy.value;
                if (controller.isPendingApproval) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthBrandHeader(
                        title: 'Awaiting Manager Approval',
                        subtitle:
                            'Your invitation was redeemed and your membership request is pending approval from your Mess Manager.',
                        icon: Icons.hourglass_top_rounded,
                      ),
                      24.vSpace,
                      SizedBox(
                        height: 48.h,
                        child: ElevatedButton.icon(
                          onPressed: busy
                              ? null
                              : controller.refreshApprovalStatus,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Check Approval Status'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: busy ? null : controller.signOut,
                        icon: const Icon(Icons.logout_outlined),
                        label: const Text('Sign Out'),
                      ),
                    ],
                  );
                }

                return Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthBrandHeader(
                        title: 'Join a Mess Group',
                        subtitle:
                            'Enter a valid 4-digit invitation code from your Mess Manager to join your group.',
                        icon: Icons.vpn_key_outlined,
                      ),
                      const SizedBox(height: 24),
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
                      20.vSpace,
                      SizedBox(
                        height: 48.h,
                        child: ElevatedButton(
                          onPressed: busy ? null : controller.redeemCode,
                          child: Text(
                            'Join Group',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: busy ? null : controller.signOut,
                        child: const Text('Sign Out'),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
