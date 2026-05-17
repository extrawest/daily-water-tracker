import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';

class AccountLogoutFooter extends StatelessWidget {
  const AccountLogoutFooter({
    super.key,
    required this.onDeletePressed,
    required this.onLogOutPressed,
  });

  final VoidCallback onDeletePressed;
  final VoidCallback onLogOutPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onDeletePressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.error,
              side: BorderSide(
                color: scheme.error.withValues(alpha: 0.45),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: Image.asset(
              icDeleteAccountRed,
              width: 18,
              height: 18,
              filterQuality: FilterQuality.high,
            ),
            label: const Text('Delete'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: onLogOutPressed,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            icon: Image.asset(
              icAccountLogOut,
              width: 18,
              height: 18,
              filterQuality: FilterQuality.high,
              color: white,
            ),
            label: const Text('Log out'),
          ),
        ),
      ],
    );
  }
}
