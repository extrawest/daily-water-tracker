import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:daily_water_tracker/generated/locale_keys.g.dart';

import 'package:daily_water_tracker/common/assets.dart';
import 'package:daily_water_tracker/features/theme/theme_info.dart';

class AccountLogoutFooter extends StatelessWidget {
  const AccountLogoutFooter({
    super.key,
    required this.onDeletePressed,
    required this.onLogOutPressed,
    this.actionsEnabled = true,
  });

  final VoidCallback onDeletePressed;
  final VoidCallback onLogOutPressed;
  final bool actionsEnabled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: actionsEnabled ? onDeletePressed : null,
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
            label: Text(LocaleKeys.account_button_delete.tr()),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: actionsEnabled ? onLogOutPressed : null,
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
            label: Text(LocaleKeys.account_button_log_out.tr()),
          ),
        ),
      ],
    );
  }
}
