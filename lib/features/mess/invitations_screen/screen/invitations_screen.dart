import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/khata_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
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
    final l10n = context.l10n;
    final locale = context.khataLocale;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.invitationsAndApprovalsTitle),
        actions: [
          KhataIconButton(
            icon: Icons.refresh_rounded,
            tooltip: l10n.refresh,
            color: context.khata.foreground,
            onPressed: controller.loadData,
          ),
        ],
      ),
      body: KhataConstrainedBody(
        child: Obx(() {
          if (!controller.canManageInvitations) {
            return KhataEmptyState(
              icon: Icons.lock_outline,
              title: l10n.managerAccessRequiredTitle,
              message: l10n.managerAccessRequiredMessage,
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
                        title: l10n.pendingApprovalsTitle,
                        subtitle: l10n.waitingCountSubtitle(
                          KhataFormatters.formatInt(pending.length, locale),
                        ),
                      ),
                      const SizedBox(height: KhataSpace.md),
                      if (pending.isEmpty)
                        KhataCard(
                          color: context.khata.muted,
                          elevated: false,
                          padding: const EdgeInsets.all(KhataSpace.lg),
                          child: Text(
                            l10n.noPendingRequests,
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
                        title: l10n.invitationCodesTitle,
                        subtitle: l10n.totalCountSubtitle(
                          KhataFormatters.formatInt(invites.length, locale),
                        ),
                      ),
                      const SizedBox(height: KhataSpace.md),
                      if (invites.isEmpty)
                        KhataEmptyState(
                          icon: Icons.vpn_key_outlined,
                          title: l10n.noInvitationsYetTitle,
                          message: l10n.noInvitationsYetMessage,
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
                            label: l10n.loadOlderInvitations,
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
                  label: l10n.newInvite,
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
        final l10n = dialogContext.l10n;
        return AlertDialog(
          title: Text(l10n.invitationCodeReadyTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.invitationCodeReadyMessage,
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
                l10n.invitationActiveUntilRevoked,
                textAlign: TextAlign.center,
                style: dialogContext.khataText.labelSmall,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.close),
            ),
            KhataButton(
              label: l10n.copyCode,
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
    final l10n = context.l10n;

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
              KhataBadge(label: l10n.statusPending, tone: KhataBadgeTone.due),
            ],
          ),
          const SizedBox(height: KhataSpace.md),
          Row(
            children: [
              Expanded(
                child: KhataButton.secondary(
                  label: l10n.reject,
                  icon: Icons.close_rounded,
                  onPressed: busy ? null : onReject,
                ),
              ),
              const SizedBox(width: KhataSpace.md),
              Expanded(
                child: KhataButton.primary(
                  label: l10n.approve,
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
    final l10n = context.l10n;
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
              KhataBadge(label: status.localizedLabel(l10n), tone: tone),
            ],
          ),
          const SizedBox(height: KhataSpace.xs),
          Text(
            invitation.requiresApproval
                ? l10n.approvalRequired
                : l10n.directJoin,
            style: textTheme.bodySmall?.copyWith(color: khata.mutedForeground),
          ),
          if (invitation.inviteeEmail != null &&
              invitation.inviteeEmail!.isNotEmpty) ...[
            const SizedBox(height: KhataSpace.xs),
            Text(
              l10n.restrictedToEmail(invitation.inviteeEmail!),
              style: textTheme.bodySmall?.copyWith(
                color: khata.mutedForeground,
              ),
            ),
          ],
          if (invitation.redeemedByUid != null) ...[
            const SizedBox(height: KhataSpace.xs),
            Text(
              l10n.redeemedByUser(
                invitation.redeemedByName?.isNotEmpty == true
                    ? invitation.redeemedByName!
                    : invitation.redeemedByUid!,
              ),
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
                label: Text(l10n.revoke),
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
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.generateInviteDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.restrictToEmailOptional,
                hintText: l10n.inviteeEmailHint,
              ),
            ),
            const SizedBox(height: KhataSpace.sm),
            Obx(
              () => SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.requireManagerApproval,
                  style: context.khataText.titleSmall,
                ),
                subtitle: Text(
                  l10n.requireManagerApprovalSubtitle,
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
            child: Text(l10n.cancel),
          ),
        ),
        Obx(
          () => KhataButton(
            label: l10n.generate,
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
