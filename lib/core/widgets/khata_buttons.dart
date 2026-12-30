import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../theme/khata_colors.dart';

enum KhataButtonVariant { primary, secondary, tertiary, destructive }

/// Role-based shared button built on real Material button primitives
/// ([ElevatedButton], [OutlinedButton], [TextButton]) for native semantics,
/// focus rings, ink feedback, and predictable widget testing.
class KhataButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final KhataButtonVariant variant;
  final bool fullWidth;
  final bool isLoading;

  const KhataButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = KhataButtonVariant.primary,
    this.fullWidth = false,
    this.isLoading = false,
  });

  const KhataButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
    this.isLoading = false,
  }) : variant = KhataButtonVariant.primary;

  const KhataButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = false,
    this.isLoading = false,
  }) : variant = KhataButtonVariant.secondary;

  const KhataButton.tertiary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = false,
    this.isLoading = false,
  }) : variant = KhataButtonVariant.tertiary;

  const KhataButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = false,
    this.isLoading = false,
  }) : variant = KhataButtonVariant.destructive;

  @override
  Widget build(BuildContext context) {
    final khata = context.khata;
    final VoidCallback? effectiveOnPressed = isLoading ? null : onPressed;

    final Widget child = isLoading
        ? Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color:
                      variant == KhataButtonVariant.primary ||
                          variant == KhataButtonVariant.destructive
                      ? Colors.white
                      : khata.primaryInk,
                ),
              ),
              const SizedBox(width: KhataSpace.sm),
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          )
        : icon == null
        ? Text(label, overflow: TextOverflow.ellipsis)
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(child: Icon(icon, size: 19)),
              const SizedBox(width: KhataSpace.sm),
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final Widget button;
    switch (variant) {
      case KhataButtonVariant.primary:
        button = ElevatedButton(
          onPressed: effectiveOnPressed,
          child: child,
        );
      case KhataButtonVariant.destructive:
        button = ElevatedButton(
          onPressed: effectiveOnPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: khata.destructive,
            foregroundColor: Colors.white,
          ),
          child: child,
        );
      case KhataButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: effectiveOnPressed,
          child: child,
        );
      case KhataButtonVariant.tertiary:
        button = TextButton(
          onPressed: effectiveOnPressed,
          child: child,
        );
    }

    if (!fullWidth) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

/// Accessible icon-only button enforcing >=48x48dp hit target and tooltip.
class KhataIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final double iconSize;

  const KhataIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    this.iconSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      color: color ?? context.khata.mutedForeground,
      iconSize: iconSize,
      constraints: const BoxConstraints(
        minWidth: KhataSpace.minTouchTarget,
        minHeight: KhataSpace.minTouchTarget,
      ),
      icon: Icon(icon),
    );
  }
}
