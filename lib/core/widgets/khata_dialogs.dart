import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../localization/l10n_extensions.dart';
import '../theme/khata_colors.dart';
import 'khata_buttons.dart';

/// Shows a themed confirmation dialog (standard or destructive) with consistent
/// Kitchen Ledger actions and real Material button primitives.
Future<bool> showKhataConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  String? cancelLabel,
  required String confirmLabel,
  bool isDestructive = false,
}) async {
  final effectiveCancel = cancelLabel ?? context.l10n.cancel;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(effectiveCancel),
        ),
        KhataButton(
          label: confirmLabel,
          variant: isDestructive
              ? KhataButtonVariant.destructive
              : KhataButtonVariant.primary,
          onPressed: () => Navigator.pop(dialogContext, true),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Consistent header for modal bottom sheets.
class KhataSheetHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const KhataSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: textTheme.titleLarge),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: KhataSpace.xs),
          Text(
            subtitle!,
            style: textTheme.bodySmall?.copyWith(color: khata.mutedForeground),
          ),
        ],
      ],
    );
  }
}
