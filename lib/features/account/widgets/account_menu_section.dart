import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/features/account/cubit/account_cubit.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_menu_card.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_menu_divider.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_menu_item.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_cubit.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme.dart';
import 'package:go_router/go_router.dart';

class AccountMenuSection extends StatelessWidget {
  const AccountMenuSection({
    super.key,
    required this.onNotificationsToggle,
    required this.onShareProgress,
    required this.onComingSoon,
  });

  final void Function(BuildContext context, bool value) onNotificationsToggle;
  final Future<void> Function(BuildContext context) onShareProgress;
  final void Function(BuildContext context, String feature) onComingSoon;

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeBloc>().state.themeMode == ThemeMode.dark;

    return AccountMenuCard(
      children: [
        AccountMenuItem(
          leadingAsset: icUserProfile,
          title: 'My Profile',
          onTap: () => context.push(profileRoute),
        ),
        const AccountMenuDivider(),
        AccountMenuItem(
          leadingAsset: icUserPreferences,
          title: 'Daily goal / preferences',
          onTap: () => context.push(preferencesRoute),
        ),
        const AccountMenuDivider(),
        AccountMenuItem(
          leadingAsset: icUserHistory,
          title: 'History',
          onTap: () =>
              context.push(historyRoute, extra: context.read<HomeCubit>()),
        ),
        const AccountMenuDivider(),
        AccountMenuItem(
          leadingAsset: icAccountNotifications,
          title: 'Notifications',
          showChevron: false,
          enabled: !context
              .watch<AccountCubit>()
              .displayAccount
              .isNotificationPermissionBusy,
          trailing: Builder(
            builder: (context) {
              context.watch<AccountCubit>();
              final acc = context.read<AccountCubit>().displayAccount;
              final busy = acc.isNotificationPermissionBusy;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (busy)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CupertinoActivityIndicator(),
                      ),
                    ),
                  CupertinoSwitch(
                    value: acc.isNotificationsEnabled,
                    activeTrackColor: brandBlue,
                    onChanged: busy
                        ? null
                        : (v) => onNotificationsToggle(context, v),
                  ),
                ],
              );
            },
          ),
          onTap: () {
            final acc = context.read<AccountCubit>().displayAccount;
            if (acc.isNotificationPermissionBusy) return;
            onNotificationsToggle(context, !acc.isNotificationsEnabled);
          },
        ),
        const AccountMenuDivider(),
        AccountMenuItem(
          leadingAsset: icShareMyProgress,
          title: 'Share today’s progress',
          onTap: () => onShareProgress(context),
        ),
        const AccountMenuDivider(),
        AccountMenuItem(
          leadingAsset: icProfileSecurity,
          title: 'Login & security',
          onTap: () => onComingSoon(context, 'Login & security'),
        ),
        const AccountMenuDivider(),
        AccountMenuItem(
          leadingAsset: icPrivacyPolicy,
          title: 'Privacy policy',
          onTap: () => onComingSoon(context, 'Privacy policy'),
        ),
        const AccountMenuDivider(),
        AccountMenuItem(
          leadingIcon: Icons.dark_mode_outlined,
          title: 'Use dark theme',
          showChevron: false,
          trailing: CupertinoSwitch(
            value: isDark,
            activeTrackColor: brandBlue,
            onChanged: (_) => context.read<ThemeBloc>().switchTheme(),
          ),
          onTap: () => context.read<ThemeBloc>().switchTheme(),
        ),
      ],
    );
  }
}
