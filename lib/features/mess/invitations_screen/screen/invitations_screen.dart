import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/mess_widgets.dart';
import '../../../../data/models/invitation_model.dart';
import '../../../../data/models/membership_model.dart';
import '../controller/invitations_screen_controller.dart';

class InvitationsScreen extends StatelessWidget {
  const InvitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = InvitationsScreenController.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invitations & Approvals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: controller.loadData,
          ),
        ],
      ),
      floatingActionButton: Obx(
        () => controller.canManageInvitations
            ? FloatingActionButton.extended(
                onPressed: controller.isActionBusy.value
                    ? null
                    : () => _showGenerateDialog(context, controller),
                icon: const Icon(Icons.vpn_key_outlined),
                label: const Text('New Invite'),
              )
            : const SizedBox.shrink(),
      ),
      body: Obx(() {
        if (!controller.canManageInvitations) {
          return const AppEmptyHint(
            message: 'Only Managers can manage invitations and approvals.',
          );
        }

        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          );
        }

        final pending = controller.pendingRequests;
        final invites = controller.invitations;

        return RefreshIndicator(
          onRefresh: controller.loadData,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              SectionHeader(
                title: 'Pending Approvals',
                subtitle: '${pending.length} waiting',
              ),
              const SizedBox(height: 10),
              if (pending.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No pending membership requests.'),
                  ),
                )
              else
                ...pending.map(
                  (member) => _PendingApprovalCard(
                    member: member,
                    busy: controller.isActionBusy.value,
                    onApprove: () => controller.approveRequest(member.userId),
                    onReject: () => controller.rejectRequest(member.userId),
                  ),
                ),
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Invitation Codes',
                subtitle: '${invites.length} total',
              ),
              const SizedBox(height: 10),
              if (invites.isEmpty)
                const AppEmptyHint(
                  message:
                      'No invitations generated yet.\nTap "New Invite" to create one.',
                )
              else
                ...invites.map(
                  (invitation) => _InvitationCard(
                    invitation: invitation,
                    busy: controller.isActionBusy.value,
                    onRevoke: () => controller.revokeInvitation(invitation.id),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _showGenerateDialog(
    BuildContext context,
    InvitationsScreenController controller,
  ) async {
    final emailController = TextEditingController();
    GeneratedInvitationResult? generatedResult;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Generate Invitation Code'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(
                () => DropdownButtonFormField<int>(
                  initialValue: controller.selectedValidityHours.value,
                  decoration: const InputDecoration(labelText: 'Expires In'),
                  items: const [
                    DropdownMenuItem<int>(value: 24, child: Text('24 Hours')),
                    DropdownMenuItem<int>(value: 168, child: Text('7 Days')),
                    DropdownMenuItem<int>(value: 720, child: Text('30 Days')),
                  ],
                  onChanged: controller.setValidityHours,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Restrict to Email (optional)',
                  hintText: 'member@example.com',
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Require Manager Approval',
                    style: TextStyle(fontSize: 14),
                  ),
                  subtitle: const Text(
                    'New member stays pending until approved.',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: controller.requireApproval.value,
                  onChanged: controller.setRequireApproval,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              FocusScope.of(dialogContext).unfocus();
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              FocusScope.of(dialogContext).unfocus();
              final result = await controller.generateInvitation(
                inviteeEmail: emailController.text,
              );
              if (result != null && dialogContext.mounted) {
                generatedResult = result;
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Generate'),
          ),
        ],
      ),
    );

    if (generatedResult != null && context.mounted) {
      await _showGeneratedCodeDialog(context, controller, generatedResult!);
    }
  }

  Future<void> _showGeneratedCodeDialog(
    BuildContext context,
    InvitationsScreenController controller,
    GeneratedInvitationResult result,
  ) async {
    final expiryText = DateFormat(
      'dd MMM yyyy, hh:mm a',
    ).format(result.invitation.expiresAt);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Invitation Code Ready'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Share this one-time code with your new member. For security, only its SHA-256 hash is stored in Firestore.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary),
              ),
              child: SelectableText(
                result.plainTextCode,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Expires: $expiryText',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () => controller.copyCode(result.plainTextCode),
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('Copy Code'),
          ),
        ],
      ),
    );
  }
}

class _PendingApprovalCard extends StatelessWidget {
  final MembershipModel member;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingApprovalCard({
    required this.member,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final initial = member.displayName.isNotEmpty
        ? member.displayName[0].toUpperCase()
        : '?';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  child: Text(initial),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.displayName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      if (member.email != null && member.email!.isNotEmpty)
                        Text(
                          member.email!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : onReject,
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: busy ? null : onApprove,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Approve'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InvitationCard extends StatelessWidget {
  final InvitationModel invitation;
  final bool busy;
  final VoidCallback onRevoke;

  const _InvitationCard({
    required this.invitation,
    required this.busy,
    required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final status = invitation.effectiveStatus();
    final isActive = status.isActive;
    final expiresLabel = DateFormat(
      'dd MMM yyyy, hh:mm a',
    ).format(invitation.expiresAt);

    final Color badgeColor;
    switch (status) {
      case InvitationStatus.active:
        badgeColor = AppColors.primary;
      case InvitationStatus.redeemed:
        badgeColor = colorScheme.tertiary;
      case InvitationStatus.expired:
        badgeColor = colorScheme.outline;
      case InvitationStatus.revoked:
        badgeColor = colorScheme.error;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    invitation.codeHint,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Expires: $expiresLabel  •  ${invitation.requiresApproval ? 'Approval Required' : 'Direct Join'}',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (invitation.inviteeEmail != null &&
                invitation.inviteeEmail!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                'Restricted to: ${invitation.inviteeEmail}',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (invitation.redeemedByUid != null) ...[
              const SizedBox(height: 4),
              Text(
                'Redeemed by: ${invitation.redeemedByName?.isNotEmpty == true ? invitation.redeemedByName : invitation.redeemedByUid}',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (isActive) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: busy ? null : onRevoke,
                  icon: Icon(
                    Icons.block_outlined,
                    size: 18,
                    color: colorScheme.error,
                  ),
                  label: Text(
                    'Revoke',
                    style: TextStyle(color: colorScheme.error),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
