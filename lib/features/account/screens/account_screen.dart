import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/common/services/app_bootstrapper.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_nav_bar.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_confirm_dialog.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_loader.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_notification_settings_dialog.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_screen_title.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/features/account/cubit/account_cubit.dart';
import 'package:flutter_bloc_project_starter/features/account/cubit/account_state.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_menu_card.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_menu_item.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_profile_header.dart';
import 'package:flutter_bloc_project_starter/features/deep_links/services/water_deep_link_service.dart';
import 'package:flutter_bloc_project_starter/features/home/cubit/home_cubit.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/storage_service.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AccountCubit(
        authService: InjectorModule.locator<AuthService>(),
        firestoreService: InjectorModule.locator<FirestoreService>(),
        storageService: InjectorModule.locator<StorageService>(),
        reminderScheduler: InjectorModule.locator<ReminderSchedulerService>(),
        messagingService: InjectorModule.locator<MessagingService>(),
      ),
      child: const _AccountScreenContent(),
    );
  }
}

class _AccountScreenContent extends StatefulWidget {
  const _AccountScreenContent();

  @override
  State<_AccountScreenContent> createState() => _AccountScreenContentState();
}

class _AccountScreenContentState extends State<_AccountScreenContent> with WidgetsBindingObserver {
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AccountCubit>().refreshOsNotificationSync();
      });
    }
  }

  Future<void> _onNotificationsToggle(BuildContext context, bool wantOn) async {
    final cubit = context.read<AccountCubit>();
    final blocked = await cubit.setAppNotificationsEnabled(wantOn);
    if (!context.mounted) return;
    if (blocked) {
      await showNotificationSettingsDialog(context: context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = context.watch<ThemeBloc>().state.themeMode == ThemeMode.dark;

    return BlocListener<AccountCubit, AccountState>(
      listenWhen: (prev, next) {
        if (next is AccountSuccess || next is AccountError) return true;
        final p = prev is AccountLoaded ? prev : null;
        final n = next is AccountLoaded ? next : null;
        if (n == null) return false;
        if (n.isPhotoBusy != (p?.isPhotoBusy ?? false)) return true;
        return false;
      },
      listener: (context, state) {
        if (_signingOut) return;

        if (state is AccountLoaded && state.isPhotoBusy) {
          AppLoader.show(context, message: 'Updating profile photo…');
          return;
        }

        if (AppLoader.isShowing) AppLoader.hide();

        if (state is AccountSuccess) {
          AppSnackBar.showInfo(context, title: 'Success', message: state.message);
        } else if (state is AccountError) {
          AppSnackBar.showError(context, state.error);
        }
      },
      child: Scaffold(
        backgroundColor: appBackground,
        body: SafeArea(
          bottom: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                    child: SizedBox(
                      height: 44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const AppScreenTitle(title: 'Account', centered: true),
                          Positioned(
                            right: 0,
                            child: flutterFlavor.isDev
                                ? IconButton(
                                    tooltip: 'Debug',
                                    onPressed: () => context.push(debugRoute),
                                    icon: const Icon(Icons.bug_report_outlined),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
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
                            final authService = InjectorModule.locator<AuthService>();
                            final authUser = authService.currentUser;
                            if (authUser == null) {
                              return const SizedBox.shrink();
                            }
                            final profile = snapshot.data;

                            final email = (profile?.email ?? authUser.email ?? '').trim();
                            final displayName = (profile?.userName ?? _displayNameFromUser(authUser)).trim();
                            final avatarUrl = ((profile?.photoUrl ?? authUser.photoURL) ?? '').trim();
                            final hasAnyPhoto = avatarUrl.isNotEmpty;
                            final hasCustomPhoto = (profile?.photoId ?? '').trim().isNotEmpty;
                            final isEditable = !hasAnyPhoto || hasCustomPhoto;

                            return Builder(
                              builder: (context) {
                                context.watch<AccountCubit>();
                                final isPhotoLoading = context.read<AccountCubit>().displayAccount.isPhotoBusy;
                                return AccountProfileHeader(
                                  displayName: displayName.isEmpty ? 'User' : displayName,
                                  email: email.isEmpty ? '-' : email,
                                  photoUrl: avatarUrl.isEmpty ? null : avatarUrl,
                                  isPhotoLoading: isPhotoLoading,
                                  isEditable: isEditable,
                                  onChooseFromGallery: () {
                                    context.read<AccountCubit>().pickAndUploadPhoto(source: ImageSource.gallery);
                                  },
                                  onTakePhoto: () {
                                    context.read<AccountCubit>().pickAndUploadPhoto(source: ImageSource.camera);
                                  },
                                  onRemovePhoto: hasCustomPhoto
                                      ? () {
                                          context.read<AccountCubit>().removePhoto();
                                        }
                                      : null,
                                );
                              }
                            );
                          },
                        ),
                      const SizedBox(height: 16),
                      AccountMenuCard(
                        children: [
                          AccountMenuItem(
                            leadingAsset: icUserProfile,
                            title: 'My Profile',
                            onTap: () => context.push(profileRoute),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icUserPreferences,
                            title: 'Daily goal / preferences',
                            onTap: () => context.push(preferencesRoute),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icUserHistory,
                            title: 'History',
                            onTap: () => context.push(historyRoute, extra: context.read<HomeCubit>()),
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icAccountNotifications,
                            title: 'Notifications',
                            showChevron: false,
                            enabled: !context.watch<AccountCubit>().displayAccount.isNotificationPermissionBusy,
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
                                          : (v) {
                                              _onNotificationsToggle(context, v);
                                            },
                                    ),
                                  ],
                                );
                              },
                            ),
                            onTap: () {
                              final acc = context.read<AccountCubit>().displayAccount;
                              if (acc.isNotificationPermissionBusy) return;
                              _onNotificationsToggle(context, !acc.isNotificationsEnabled);
                            },
                          ),
                          _divider(context),
                          AccountMenuItem(
                            leadingAsset: icShareMyProgress,
                            title: 'Share today’s progress',
                            onTap: () => _shareTodayProgress(context),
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
                              activeTrackColor: brandBlue,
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
                              onPressed: () => _logOut(context),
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
    )
    );
  }

  Future<void> _logOut(BuildContext context) async {
    if (_signingOut) return;
    _signingOut = true;
    try {
      AppLoader.show(context, message: 'Signing out…');
      await InjectorModule.locator<AuthService>().signOut();
      await AppLoader.hideWithMinimumVisibleDuration();
      if (!context.mounted) return;
      context.go(loginRoute);
    } catch (e, st) {
      if (AppLoader.isShowing) AppLoader.hide();
      if (!context.mounted) return;
      await recordCrashlyticsError(e, StackTrace.current, st, reason: 'account sign out');
      if (!context.mounted) return;
      AppSnackBar.showError(
        context,
        'Could not sign out. Please try again.',
      );
    } finally {
      _signingOut = false;
    }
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

  static Future<void> _shareTodayProgress(BuildContext context) async {
    final firestore = InjectorModule.locator<FirestoreService>();
    final deepLinks = InjectorModule.locator<WaterDeepLinkService>();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    try {
      AppLoader.show(context, message: 'Preparing share link…');
      final records = await firestore.watchDayRecords(today).first;
      final totalMl = records.fold<int>(0, (sum, r) => sum + r.volumeMl);

      if (!context.mounted) return;
      AppLoader.hide();

      if (totalMl <= 0) {
        AppSnackBar.showInfo(
          context,
          title: 'Nothing to share',
          message: 'No drinks logged for today yet.',
        );
        return;
      }

      final uri = deepLinks.buildShareProgressUri(ml: totalMl);
      await SharePlus.instance.share(
        ShareParams(
          text: uri.toString(),
        ),
      );
    } catch (e) {
      if (AppLoader.isShowing) AppLoader.hide();
      if (context.mounted) {
        AppSnackBar.showError(context, 'Unable to share progress. Try again.');
      }
    }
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
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Delete account?',
      message:
          'This will permanently remove your data from this device flow when implemented. '
          'For now this is a placeholder — nothing is deleted yet.',
      confirmText: 'Delete account',
      icon: Icons.person_off_outlined,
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
