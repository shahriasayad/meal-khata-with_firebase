import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';

class AuthBrandHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const AuthBrandHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.restaurant_menu,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.accent],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(
            icon,
            color: colorScheme.onPrimary,
            size: 34,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
