import 'package:flutter/material.dart';

class AccountMenuDivider extends StatelessWidget {
  const AccountMenuDivider({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(
      context,
    ).colorScheme.outlineVariant.withValues(alpha: 0.16);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(height: 1, color: color),
    );
  }
}
