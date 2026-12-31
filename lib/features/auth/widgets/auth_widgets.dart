import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/khata_colors.dart';
import '../../../../core/widgets/khata_widgets.dart';

/// Editorial Ink brand header rendered inside the dark-ink top band of the
/// split-tone auth shell.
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
    this.icon = Icons.menu_book_rounded,
    this.badgeLabel,
    this.badgeTone = KhataBadgeTone.primary,
  });

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final textTheme = context.khataText;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: khata.mastheadSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: khata.mastheadBorder),
              ),
              child: ExcludeSemantics(
                child: Icon(icon, color: khata.mastheadForeground, size: 24),
              ),
            ),
            const SizedBox(width: KhataSpace.md),
            Expanded(
              child: Text(
                'MEAL KHATA',
                style: textTheme.labelMedium?.copyWith(
                  color: khata.mastheadMuted,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (badgeLabel != null)
              KhataBadge(label: badgeLabel!, tone: badgeTone),
          ],
        ),
        const SizedBox(height: KhataSpace.lg),
        Text(
          title,
          style: textTheme.headlineMedium?.copyWith(
            fontSize: 26,
            color: khata.mastheadForeground,
          ),
        ),
        const SizedBox(height: KhataSpace.xs),
        Text(
          subtitle,
          style: textTheme.bodyMedium?.copyWith(color: khata.mastheadMuted),
        ),
      ],
    );
  }
}

/// Editorial Split-Tone Auth Canvas: deep-ink brand band on top, crisp
/// structured form sheet below — distinct from generic centered floating cards.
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
    final khata = context.khata;
    final gutter = KhataConstrainedBody.horizontalGutter(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: khata.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: khata.canvas,
        appBar: appBar,
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: khata.masthead,
                  border: Border(
                    bottom: BorderSide(color: khata.mastheadBorder),
                  ),
                ),
                child: SafeArea(
                  top: appBar == null,
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: KhataSpace.maxAuthWidth,
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          gutter,
                          KhataSpace.xl,
                          gutter,
                          KhataSpace.xl,
                        ),
                        child: header,
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: KhataSpace.maxAuthWidth,
                    ),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        gutter,
                        KhataSpace.xl,
                        gutter,
                        KhataSpace.xxl,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          cardContent,
                          if (footer != null) ...[
                            const SizedBox(height: KhataSpace.xl),
                            Divider(color: khata.border, height: 1),
                            const SizedBox(height: KhataSpace.md),
                            footer!,
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
