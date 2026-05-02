import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_nav_bar.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_screen_title.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_menu_card.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_menu_item.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_profile_header.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:go_router/go_router.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _notificationsEnabled = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = context.watch<ThemeBloc>().state.themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: appBackground,
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 10, 20, 6),
                  child: AppScreenTitle(title: 'Account', centered: true),
                ),
                Expanded(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      AppBottomNavBar.reservedHeight(context),
                    ),
                    children: [
                      StreamBuilder(
                        stream: InjectorModule.locator<FirestoreService>().watchUserProfile(),
                        builder: (context, snapshot) {
                          final authUser = FirebaseAuth.instance.currentUser;
                          if (authUser == null) {
                            return const SizedBox.shrink();
                          }
                          final profile = snapshot.data;

                          final email = (profile?.email ?? authUser.email ?? '').trim();
                          final displayName = (profile?.userName ?? _displayNameFromUser(authUser)).trim();
                          final avatarUrl = ((profile?.photoUrl ?? authUser.photoURL) ?? '').trim();

                          return AccountProfileHeader(
                            displayName: displayName.isEmpty ? 'User' : displayName,
                            email: email.isEmpty ? '-' : email,
                            photoUrl: avatarUrl.isEmpty ? null : avatarUrl,
                            isPhotoLoading: false,
                            onChooseFromGallery: () {
                              AppSnackBar.showInfo(
                                context,
                                title: 'Coming soon',
                                message: 'Choose photo from gallery',
                              );
                            },
                            onTakePhoto: () {
                              AppSnackBar.showInfo(
                                context,
                                title: 'Coming soon',
                                message: 'Take a photo',
                              );
                            },
                            onRemovePhoto: ((profile?.photoId ?? '').trim().isEmpty &&
                                    (profile?.photoUrl ?? '').trim().isEmpty &&
                                    (authUser.photoURL ?? '').trim().isEmpty)
                                ? null
                                : () async {
                                    await InjectorModule.locator<FirestoreService>().updateUserProfile(
                                      clearPhotoId: true,
                                      clearPhotoUrl: true,
                                    );
                                    if (context.mounted) {
                                      AppSnackBar.showInfo(
                                        context,
                                        title: 'Profile updated',
                                        message: 'Photo removed',
                                      );
                                    }
                                  },
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      AccountMenuCard(
                        children: [
                          AccountMenuItem(
                            leadingAsset: icUserProfile,
                            title: 'My Profile',
                            onTap: () => _comingSoon(context, 'My Profile'),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icUserPreferences,
                            title: 'Daily goal / preferences',
                            onTap: () => _comingSoon(context, 'Daily goal / preferences'),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icUserHistory,
                            title: 'History',
                            onTap: () => _comingSoon(context, 'History'),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icAccountNotifications,
                            title: 'Notifications',
                            showChevron: false,
                            trailing: CupertinoSwitch(
                              value: _notificationsEnabled,
                              activeColor: brandBlue,
                              onChanged: (v) => setState(() => _notificationsEnabled = v),
                            ),
                            onTap: () => setState(() => _notificationsEnabled = !_notificationsEnabled),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icShareMyProgress,
                            title: 'Share today’s progress',
                            onTap: () => _comingSoon(context, 'Share today’s progress'),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icProfileSecurity,
                            title: 'Login & security',
                            onTap: () => _comingSoon(context, 'Login & security'),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icPrivacyPolicy,
                            title: 'Privacy policy',
                            onTap: () => _comingSoon(context, 'Privacy policy'),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingIcon: Icons.dark_mode_outlined,
                            title: 'Use dark theme',
                            showChevron: false,
                            trailing: CupertinoSwitch(
                              value: isDark,
                              activeColor: brandBlue,
                              onChanged: (_) => context.read<ThemeBloc>().switchTheme(),
                            ),
                            onTap: () => context.read<ThemeBloc>().switchTheme(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _confirmDeleteAccount(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: scheme.error,
                                side: BorderSide(color: scheme.error.withValues(alpha: 0.45)),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
                              onPressed: () async {
                                await InjectorModule.locator<AuthService>().signOut();
                                if (context.mounted) context.go(loginRoute);
                              },
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              ),
                              icon: Image.asset(
                                icAccountLogOut,
                                width: 18,
                                height: 18,
                                filterQuality: FilterQuality.high,
                                color: Colors.white,
                              ),
                              label: const Text('Log out'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _divider(BuildContext context) {
    // Use a 1px physical line for consistent rendering across device pixel ratios.
    final color = Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.16);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        height: 1,
        color: color,
      ),
    );
  }

  void _comingSoon(BuildContext context, String feature) {
    AppSnackBar.showInfo(context, title: 'Coming soon', message: feature);
  }

  static String _displayNameFromUser(User? user) {
    final name = (user?.displayName ?? '').trim();
    if (name.isNotEmpty) return name;

    final email = (user?.email ?? '').trim();
    if (email.isEmpty) return 'User';

    final at = email.indexOf('@');
    if (at <= 0) return email;
    return email.substring(0, at);
  }

  static Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete account?'),
          content: const Text(
            'This action cannot be undone.\n\nFor now this is a placeholder and will be implemented later.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      AppSnackBar.showInfo(
        context,
        title: 'Coming soon',
        message: 'Delete account',
      );
    }
  }
}
