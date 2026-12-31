import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';
import '../../../../data/models/invitation_model.dart';
import '../../../../data/models/membership_model.dart';
import '../controller/invitations_screen_controller.dart';

class InvitationsScreen extends StatelessWidget {
  const InvitationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = InvitationsScreenController.instance;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Invitations & Approvals'),
        actions: [
          KhataIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Refresh',
            color: context.khata.foreground,
            onPressed: controller.loadData,
          ),
        ],
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          if (!controller.canManageInvitations) {
            return const KhataEmptyState(
              icon: Icons.lock_outline,
              title: 'Manager access required',
              message: 'Only Managers can manage invitations and approvals.',
            );
          }

          if (controller.isLoading.value) {
            return Center(
              child: CircularProgressIndicator(color: context.khata.primaryInk),
            );
          }

          final pending = controller.pendingRequests;
          final invites = controller.invitations;
          final busy = controller.isActionBusy.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: RefreshIndicator(
                  color: context.khata.primaryInk,
                  onRefresh: controller.loadData,
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      gutter,
                      KhataSpace.sm,
                      gutter,
                      KhataSpace.xl,
                    ),
                    children: [
                      KhataSectionHeader(
                        title: 'Pending Approvals',
                        subtitle: '${pending.length} waiting',
                      ),
                      const SizedBox(height: KhataSpace.md),
                      if (pending.isEmpty)
                        KhataCard(
                          color: context.khata.muted,
                          elevated: false,
                          padding: const EdgeInsets.all(KhataSpace.lg),
                          child: Text(
                            'No pending membership requests.',
                            style: context.khataText.bodySmall?.copyWith(
                              color: context.khata.mutedForeground,
                            ),
                          ),
                        )
                      else
                        for (int i = 0; i < pending.length; i++) ...[
                          _PendingApprovalCard(
                            key: ValueKey(pending[i].userId),
                            member: pending[i],
                            busy: busy,
                            onApprove: () =>
                                controller.approveRequest(pending[i].userId),
                            onReject: () =>
                                controller.rejectRequest(pending[i].userId),
                          ),
                          if (i < pending.length - 1)
                            const SizedBox(height: KhataSpace.sm),
                        ],
                      const SizedBox(height: KhataSpace.xl),
                      KhataSectionHeader(
                        title: 'Invitation Codes',
                        subtitle: '${invites.length} total',
                      ),
                      const SizedBox(height: KhataSpace.md),
                      if (invites.isEmpty)
                        const KhataEmptyState(
                          icon: Icons.vpn_key_outlined,
                          title: 'No invitations yet',
                          message:
                              'Generate a 4-digit code below to invite new members to your group.',
                        )
                      else ...[
                        for (int i = 0; i < invites.length; i++) ...[
                          _InvitationCard(
                            key: ValueKey(invites[i].id),
                            invitation: invites[i],
                            busy: busy,
                            onRevoke: () =>
                                controller.revokeInvitation(invites[i].id),
                          ),
                          if (i < invites.length - 1)
                            const SizedBox(height: KhataSpace.sm),
                        ],
                        if (controller.hasMoreInvitations.value) ...[
                          const SizedBox(height: KhataSpace.md),
                          KhataButton.secondary(
                            label: 'Load Older Invitations',
                            icon: Icons.expand_more_rounded,
                            fullWidth: true,
                            isLoading: controller.isLoadingMore.value,
                            onPressed: controller.isLoadingMore.value
                                ? null
                                : controller.loadMoreInvitations,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
              KhataDockedActionBar(
                child: KhataButton.primary(
                  label: 'New Invite',
                  icon: Icons.vpn_key_outlined,
                  isLoading: busy,
                  onPressed: busy
                      ? null
                      : () => _showGenerateDialog(context, controller),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _showGenerateDialog(
    BuildContext context,
    InvitationsScreenController controller,
  ) async {
    final generatedResult = await showDialog<GeneratedInvitationResult?>(
      context: context,
      builder: (_) => _GenerateInviteDialog(controller: controller),
    );

    if (generatedResult != null && context.mounted) {
      await _showGeneratedCodeDialog(context, controller, generatedResult);
    }
  }

  Future<void> _showGeneratedCodeDialog(
    BuildContext context,
    InvitationsScreenController controller,
    GeneratedInvitationResult result,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final khata = dialogContext.khata;
        return AlertDialog(
          title: const Text('Invitation Code Ready'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Share this 4-digit code with members to join your mess group. It stays active until you revoke it.',
                style: dialogContext.khataText.bodySmall,
              ),
              const SizedBox(height: KhataSpace.lg),
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 12,
                ),
                decoration: BoxDecoration(
                  color: khata.primarySoft,
                  borderRadius: BorderRadius.circular(KhataRadius.control),
                  border: Border.all(color: khata.primaryInk),
                ),
                child: SelectableText(
                  result.plainTextCode,
                  textAlign: TextAlign.center,
                  style: dialogContext.khataAmountStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: khata.primaryInk,
                  ),
                ),
              ),
              const SizedBox(height: KhataSpace.sm),
              Text(
                'Active until you revoke or change it.',
                textAlign: TextAlign.center,
                style: dialogContext.khataText.labelSmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
            KhataButton(
              label: 'Copy Code',
              icon: Icons.copy_outlined,
              onPressed: () => controller.copyCode(result.plainTextCode),
            ),
          ],
        );
      },
    );
  }
}

class _PendingApprovalCard extends StatelessWidget {
  final MembershipModel member;
  final bool busy;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _PendingApprovalCard({
    super.key,
    required this.member,
    required this.busy,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return KhataCard(
      padding: const EdgeInsets.all(KhataSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              KhataAvatar(name: member.displayName, radius: 20),
              const SizedBox(width: KhataSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.displayName,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (member.email != null && member.email!.isNotEmpty)
                      Text(
                        member.email!,
                        style: textTheme.bodySmall?.copyWith(
                          color: khata.mutedForeground,
                        ),
                      ),
                  ],
                ),
              ),
              const KhataBadge(label: 'Pending', tone: KhataBadgeTone.due),
            ],
          ),
          const SizedBox(height: KhataSpace.md),
          Row(
            children: [
              Expanded(
                child: KhataButton.secondary(
                  label: 'Reject',
                  icon: Icons.close_rounded,
                  onPressed: busy ? null : onReject,
                ),
              ),
              const SizedBox(width: KhataSpace.md),
              Expanded(
                child: KhataButton.primary(
                  label: 'Approve',
                  icon: Icons.check_rounded,
                  fullWidth: false,
                  onPressed: busy ? null : onApprove,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InvitationCard extends StatelessWidget {
  final InvitationModel invitation;
  final bool busy;
  final VoidCallback onRevoke;

  const _InvitationCard({
    super.key,
    required this.invitation,
    required this.busy,
    required this.onRevoke,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;
    final status = invitation.effectiveStatus();
    final isActive = status.isActive;

    final KhataBadgeTone tone;
    switch (status) {
      case InvitationStatus.active:
        tone = KhataBadgeTone.advance;
      case InvitationStatus.redeemed:
        tone = KhataBadgeTone.primary;
      case InvitationStatus.expired:
        tone = KhataBadgeTone.neutral;
      case InvitationStatus.revoked:
        tone = KhataBadgeTone.destructive;
    }

    return KhataCard(
      padding: const EdgeInsets.all(KhataSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  invitation.code ?? invitation.codeHint,
                  style: context.khataAmountStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              KhataBadge(label: status.label, tone: tone),
            ],
          ),
          const SizedBox(height: KhataSpace.xs),
          Text(
            invitation.requiresApproval ? 'Approval Required' : 'Direct Join',
            style: textTheme.bodySmall?.copyWith(color: khata.mutedForeground),
          ),
          if (invitation.inviteeEmail != null &&
              invitation.inviteeEmail!.isNotEmpty) ...[
            const SizedBox(height: KhataSpace.xs),
            Text(
              'Restricted to: ${invitation.inviteeEmail}',
              style: textTheme.bodySmall?.copyWith(
                color: khata.mutedForeground,
              ),
            ),
          ],
          if (invitation.redeemedByUid != null) ...[
            const SizedBox(height: KhataSpace.xs),
            Text(
              'Redeemed by: ${invitation.redeemedByName?.isNotEmpty == true ? invitation.redeemedByName : invitation.redeemedByUid}',
              style: textTheme.bodySmall?.copyWith(
                color: khata.mutedForeground,
              ),
            ),
          ],
          if (isActive) ...[
            const SizedBox(height: KhataSpace.sm),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: busy ? null : onRevoke,
                style: TextButton.styleFrom(
                  foregroundColor: khata.destructiveInk,
                ),
                icon: const Icon(Icons.block_outlined, size: 18),
                label: const Text('Revoke'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GenerateInviteDialog extends StatefulWidget {
  final InvitationsScreenController controller;

  const _GenerateInviteDialog({required this.controller});

  @override
  State<_GenerateInviteDialog> createState() => _GenerateInviteDialogState();
}

class _GenerateInviteDialogState extends State<_GenerateInviteDialog> {
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Generate Invitation Code'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Restrict to Email (optional)',
                hintText: 'member@example.com',
              ),
            ),
            const SizedBox(height: KhataSpace.sm),
            Obx(
              () => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Require Manager Approval',
                  style: context.khataText.titleSmall,
                ),
                subtitle: Text(
                  'New member stays pending until approved.',
                  style: context.khataText.bodySmall,
                ),
                value: widget.controller.requireApproval.value,
                onChanged: widget.controller.setRequireApproval,
              ),
            ),
          ],
        ),
      ),
      actions: [
        Obx(
          () => TextButton(
            onPressed: widget.controller.isActionBusy.value
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    Navigator.pop(context);
                  },
            child: const Text('Cancel'),
          ),
        ),
        Obx(
          () => KhataButton(
            label: 'Generate',
            isLoading: widget.controller.isActionBusy.value,
            onPressed: widget.controller.isActionBusy.value
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
                    final result = await widget.controller.generateInvitation(
                      inviteeEmail: _emailController.text,
                    );
                    if (result != null && context.mounted) {
                      Navigator.pop(context, result);
                    }
                  },
          ),
        ),
      ],
    );
  }
}
