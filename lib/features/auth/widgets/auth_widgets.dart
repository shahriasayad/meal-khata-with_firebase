import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';

/// Kitchen Ledger brand header shared by login, registration, password reset,
/// and onboarding screens.
class AuthBrandHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? badgeLabel;
  final KhataBadgeTone badgeTone;

  const AuthBrandHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.menu_book_outlined,
    this.badgeLabel,
    this.badgeTone = KhataBadgeTone.primary,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: khata.primary,
            borderRadius: BorderRadius.circular(KhataRadius.card),
            boxShadow: khata.cardShadow,
          ),
          child: ExcludeSemantics(
            child: Icon(icon, color: khata.onPrimary, size: 30),
          ),
        ),
        if (badgeLabel != null) ...[
          const SizedBox(height: KhataSpace.md),
          KhataBadge(label: badgeLabel!, tone: badgeTone),
        ],
        const SizedBox(height: KhataSpace.lg),
        Text(
          title,
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(fontSize: 26),
        ),
        const SizedBox(height: KhataSpace.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(color: khata.mutedForeground),
          ),
        ),
      ],
    );
  }
}

/// Shared centered, scrollable, max-420px Kitchen Ledger auth canvas with an
/// elevated form card and optional footer below the card.
class AuthPageShell extends StatelessWidget {
  final Widget header;
  final Widget cardContent;
  final Widget? footer;
  final PreferredSizeWidget? appBar;

  const AuthPageShell({
    super.key,
    required this.header,
    required this.cardContent,
    this.footer,
    this.appBar,
  });

  @override
  Widget build(BuildContext context) {
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: gutter,
              vertical: KhataSpace.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: KhataSpace.maxAuthWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const SizedBox(height: KhataSpace.xl),
                  KhataCard(
                    padding: const EdgeInsets.all(20),
                    child: cardContent,
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: KhataSpace.lg),
                    footer!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
