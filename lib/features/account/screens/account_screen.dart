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
import 'package:flutter_bloc_project_starter/features/main_nav/cubit/main_nav_cubit.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';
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

class _AccountScreenContentState extends State<_AccountScreenContent>
    with WidgetsBindingObserver {
  bool _signingOut = false;
  _AccountLogoutUiFreeze? _logoutUiFreeze;

  static const Duration _logoutLoaderMinDisplay = Duration(seconds: 1);
  static const Duration _logoutProfileCaptureTimeout = Duration(
    milliseconds: 450,
  );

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
          AppSnackBar.showInfo(
            context,
            title: 'Success',
            message: state.message,
          );
        } else if (state is AccountError) {
          AppSnackBar.showError(context, state.error);
        }
      },
      child: Scaffold(
        backgroundColor: appBackground,
        body: SafeArea(
          bottom: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Align(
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
                              const AppScreenTitle(
                                title: 'Account',
                                centered: true,
                              ),
                              Positioned(
                                right: 0,
                                child: flutterFlavor.isDev
                                    ? IconButton(
                                        tooltip: 'Debug',
                                        onPressed: () =>
                                            context.push(debugRoute),
                                        icon: const Icon(
                                          Icons.bug_report_outlined,
                                        ),
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: IgnorePointer(
                          ignoring: _signingOut,
                          child: ListView(
                            physics: _signingOut
                                ? const NeverScrollableScrollPhysics()
                                : const BouncingScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              20,
                              0,
                              20,
                              AppBottomNavBar.reservedHeight(context),
                            ),
                            children: [
                              StreamBuilder(
                                stream:
                                    InjectorModule.locator<FirestoreService>()
                                        .watchUserProfile(),
                                builder: (context, snapshot) {
                                  final freeze = _logoutUiFreeze;
                                  if (_signingOut && freeze != null) {
                                    return _frozenProfileHeader(freeze);
                                  }

                                  final authService =
                                      InjectorModule.locator<AuthService>();
                                  final authUser = authService.currentUser;
                                  if (authUser == null) {
                                    return const SizedBox.shrink();
                                  }
                                  final profile = snapshot.data;

                                  final email =
                                      (profile?.email ?? authUser.email ?? '')
                                          .trim();
                                  final displayName =
                                      (profile?.userName ??
                                              _displayNameFromUser(authUser))
                                          .trim();
                                  final avatarUrl =
                                      ((profile?.photoUrl ??
                                                  authUser.photoURL) ??
                                              '')
                                          .trim();
                                  final hasAnyPhoto = avatarUrl.isNotEmpty;
                                  final hasCustomPhoto =
                                      (profile?.photoId ?? '')
                                          .trim()
                                          .isNotEmpty;
                                  final isEditable =
                                      !hasAnyPhoto || hasCustomPhoto;

                                  return Builder(
                                    builder: (context) {
                                      context.watch<AccountCubit>();
                                      final isPhotoLoading = context
                                          .read<AccountCubit>()
                                          .displayAccount
                                          .isPhotoBusy;
                                      return AccountProfileHeader(
                                        displayName: displayName.isEmpty
                                            ? 'User'
                                            : displayName,
                                        email: email.isEmpty ? '-' : email,
                                        photoUrl: avatarUrl.isEmpty
                                            ? null
                                            : avatarUrl,
                                        isPhotoLoading: isPhotoLoading,
                                        isEditable: isEditable,
                                        onChooseFromGallery: () {
                                          context
                                              .read<AccountCubit>()
                                              .pickAndUploadPhoto(
                                                source: ImageSource.gallery,
                                              );
                                        },
                                        onTakePhoto: () {
                                          context
                                              .read<AccountCubit>()
                                              .pickAndUploadPhoto(
                                                source: ImageSource.camera,
                                              );
                                        },
                                        onRemovePhoto: hasCustomPhoto
                                            ? () {
                                                context
                                                    .read<AccountCubit>()
                                                    .removePhoto();
                                              }
                                            : null,
                                      );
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
                                    onTap: () => context.push(
                                      historyRoute,
                                      extra: context.read<HomeCubit>(),
                                    ),
                                  ),
                                  _divider(context),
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
                                        final acc = context
                                            .read<AccountCubit>()
                                            .displayAccount;
                                        final busy =
                                            acc.isNotificationPermissionBusy;
                                        return Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (busy)
                                              const Padding(
                                                padding: EdgeInsets.only(
                                                  right: 8,
                                                ),
                                                child: SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child:
                                                      CupertinoActivityIndicator(),
                                                ),
                                              ),
                                            CupertinoSwitch(
                                              value: acc.isNotificationsEnabled,
                                              activeTrackColor: brandBlue,
                                              onChanged: busy
                                                  ? null
                                                  : (v) {
                                                      _onNotificationsToggle(
                                                        context,
                                                        v,
                                                      );
                                                    },
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                    onTap: () {
                                      final acc = context
                                          .read<AccountCubit>()
                                          .displayAccount;
                                      if (acc.isNotificationPermissionBusy) {
                                        return;
                                      }
                                      _onNotificationsToggle(
                                        context,
                                        !acc.isNotificationsEnabled,
                                      );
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
                                    onTap: () => _comingSoon(
                                      context,
                                      'Login & security',
                                    ),
                                  ),
                                  _divider(context),
                                  AccountMenuItem(
                                    leadingAsset: icPrivacyPolicy,
                                    title: 'Privacy policy',
                                    onTap: () =>
                                        _comingSoon(context, 'Privacy policy'),
                                  ),
                                  _divider(context),
                                  AccountMenuItem(
                                    leadingIcon: Icons.dark_mode_outlined,
                                    title: 'Use dark theme',
                                    showChevron: false,
                                    trailing: CupertinoSwitch(
                                      value: isDark,
                                      activeTrackColor: brandBlue,
                                      onChanged: (_) => context
                                          .read<ThemeBloc>()
                                          .switchTheme(),
                                    ),
                                    onTap: () =>
                                        context.read<ThemeBloc>().switchTheme(),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _confirmDeleteAccount(context),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: scheme.error,
                                        side: BorderSide(
                                          color: scheme.error.withValues(
                                            alpha: 0.45,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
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
                                      onPressed: () => _logOut(context),
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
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
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _frozenProfileHeader(_AccountLogoutUiFreeze freeze) {
    return IgnorePointer(
      child: AccountProfileHeader(
        displayName: freeze.displayName.isEmpty ? 'User' : freeze.displayName,
        email: freeze.email.isEmpty ? '-' : freeze.email,
        photoUrl: freeze.photoUrl,
        isPhotoLoading: false,
        isEditable: freeze.isEditable,
        onChooseFromGallery: () {},
        onTakePhoto: () {},
        onRemovePhoto: freeze.hasCustomPhoto ? () {} : null,
      ),
    );
  }

  Future<void> _logOut(BuildContext context) async {
    if (_signingOut) return;

    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Log out?',
      message:
          'You will need to sign in again to use your account on this device.',
      confirmText: 'Log out',
      intent: AppConfirmIntent.affirmative,
      icon: Icons.logout_rounded,
    );
    if (confirmed != true || !context.mounted || _signingOut) return;

    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return;

    final authService = InjectorModule.locator<AuthService>();
    final user = authService.currentUser;
    if (user == null) return;

    final firestore = InjectorModule.locator<FirestoreService>();
    UserModel? profile;
    try {
      profile = await firestore.getUserProfile().timeout(
        _logoutProfileCaptureTimeout,
        onTimeout: () => null,
      );
    } catch (_) {
      profile = null;
    }

    if (!context.mounted) return;

    final email = (profile?.email ?? user.email ?? '').trim();
    final displayName = (profile?.userName ?? _displayNameFromUser(user))
        .trim();
    final avatarUrl = ((profile?.photoUrl ?? user.photoURL) ?? '').trim();
    final hasCustomPhoto = (profile?.photoId ?? '').trim().isNotEmpty;
    final photoUrl = avatarUrl.isEmpty ? null : avatarUrl;

    context.read<MainNavCubit>().setAccountSigningOutMask(true);
    setState(() {
      _signingOut = true;
      _logoutUiFreeze = _AccountLogoutUiFreeze(
        displayName: displayName,
        email: email,
        photoUrl: photoUrl,
        hasCustomPhoto: hasCustomPhoto,
      );
    });
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return;

    try {
      await Future.wait<void>([
        authService.signOut(),
        Future<void>.delayed(_logoutLoaderMinDisplay),
      ]);
      if (!context.mounted) return;
      goRouter.go(loginRoute);
    } catch (e, st) {
      await recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'account sign out',
      );
      if (mounted) {
        setState(() {
          _signingOut = false;
          _logoutUiFreeze = null;
        });
      }
      if (context.mounted) {
        context.read<MainNavCubit>().setAccountSigningOutMask(false);
      }
      final root = rootNavigatorKey.currentContext;
      if (root != null && root.mounted) {
        AppSnackBar.showError(
          root,
          'Could not sign out. Please try again.',
        );
      }
    }
  }

  static Widget _divider(BuildContext context) {
    // Use a 1px physical line for consistent rendering across device pixel ratios.
    final color = Theme.of(
      context,
    ).colorScheme.outlineVariant.withValues(alpha: 0.16);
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

// Snapshot of profile row while signing out (shell blur lives on [HomeScreen]).
class _AccountLogoutUiFreeze {
  const _AccountLogoutUiFreeze({
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.hasCustomPhoto,
  });

  final String displayName;
  final String email;
  final String? photoUrl;
  final bool hasCustomPhoto;

  bool get hasAnyPhoto => (photoUrl ?? '').trim().isNotEmpty;
  bool get isEditable => !hasAnyPhoto || hasCustomPhoto;
}
