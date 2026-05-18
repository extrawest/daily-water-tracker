import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/common/services/app_bootstrapper.dart';
import 'package:flutter_bloc_project_starter/common/utils/crashlytics.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_confirm_dialog.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_loader.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_logout_ui_freeze.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_user_display.dart';
import 'package:flutter_bloc_project_starter/features/deep_links/services/water_deep_link_service.dart';
import 'package:flutter_bloc_project_starter/features/main_nav/cubit/main_nav_cubit.dart';
import 'package:flutter_bloc_project_starter/firebase/models/user_model.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/user_account_deletion_service.dart';
import 'package:share_plus/share_plus.dart';

typedef AccountSigningStateSetter =
    void Function({
      required bool signingOut,
      AccountLogoutUiFreeze? freeze,
    });

class AccountScreenDelegate {
  AccountScreenDelegate({
    required this.isSigningOut,
    required this.setSigningState,
  });

  final bool Function() isSigningOut;
  final AccountSigningStateSetter setSigningState;

  static const Duration _logoutMinDisplay = Duration(seconds: 1);
  static const Duration _deleteMinDisplay = Duration(seconds: 1);
  static const Duration _logoutProfileTimeout = Duration(milliseconds: 450);

  Future<void> logOut(BuildContext context) async {
    if (isSigningOut()) return;

    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Log out?',
      message:
          'You will need to sign in again to use your account on this device.',
      confirmText: 'Log out',
      intent: AppConfirmIntent.affirmative,
      icon: Icons.logout_rounded,
    );
    if (confirmed != true || !context.mounted || isSigningOut()) return;

    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return;

    final authService = InjectorModule.locator<AuthService>();
    final user = authService.currentUser;
    if (user == null) return;

    final firestore = InjectorModule.locator<FirestoreService>();
    UserModel? profile;
    try {
      profile = await firestore.getUserProfile().timeout(
        _logoutProfileTimeout,
        onTimeout: () => null,
      );
    } catch (_) {
      profile = null;
    }

    if (!context.mounted) return;

    final email = (profile?.email ?? user.email ?? '').trim();
    final displayName = (profile?.userName ?? accountDisplayNameFromUser(user))
        .trim();
    final avatarUrl = ((profile?.photoUrl ?? user.photoURL) ?? '').trim();
    final hasCustomPhoto = (profile?.photoId ?? '').trim().isNotEmpty;
    final photoUrl = avatarUrl.isEmpty ? null : avatarUrl;

    context.read<MainNavCubit>().setAccountSigningOutMask(true);
    setSigningState(
      signingOut: true,
      freeze: AccountLogoutUiFreeze(
        displayName: displayName,
        email: email,
        photoUrl: photoUrl,
        hasCustomPhoto: hasCustomPhoto,
      ),
    );
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return;

    try {
      await Future.wait<void>([
        authService.signOut(),
        Future<void>.delayed(_logoutMinDisplay),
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
      setSigningState(signingOut: false, freeze: null);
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

  static Future<void> onShareProgressTap(BuildContext context) async {
    if (flutterFlavor.isProd) {
      comingSoon(context, 'Share today’s progress');
      return;
    }
    await shareTodayProgress(context);
  }

  static Future<void> shareTodayProgress(BuildContext context) async {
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
    } catch (_) {
      if (AppLoader.isShowing) AppLoader.hide();
      if (context.mounted) {
        AppSnackBar.showError(context, 'Unable to share progress. Try again.');
      }
    }
  }

  static void comingSoon(BuildContext context, String feature) {
    AppSnackBar.showInfo(context, title: 'Coming soon', message: feature);
  }

  Future<void> deleteAccount(BuildContext context) async {
    if (isSigningOut()) return;

    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Delete account?',
      message:
          'This permanently deletes your profile, hydration history, and reminders. '
          'This action cannot be undone.',
      confirmText: 'Delete account',
      intent: AppConfirmIntent.destructive,
      icon: Icons.person_off_outlined,
    );
    if (confirmed != true || !context.mounted || isSigningOut()) return;

    setSigningState(signingOut: true, freeze: null);
    await WidgetsBinding.instance.endOfFrame;
    if (!context.mounted) return;

    AppLoader.show(context, message: 'Deleting account…');

    try {
      final deletion = InjectorModule.locator<UserAccountDeletionService>();
      await Future.wait<void>([
        deletion.deleteCurrentUserAccount(),
        Future<void>.delayed(_deleteMinDisplay),
      ]);

      await AppLoader.hideWithMinimumVisibleDuration(_deleteMinDisplay);
      goRouter.go(loginRoute);
    } on UserAccountDeletionException catch (e) {
      await AppLoader.hideWithMinimumVisibleDuration(_deleteMinDisplay);
      setSigningState(signingOut: false, freeze: null);
      final root = rootNavigatorKey.currentContext;
      if (root != null && root.mounted) {
        AppSnackBar.showError(root, e.message);
      }
    } catch (e, st) {
      await AppLoader.hideWithMinimumVisibleDuration(_deleteMinDisplay);
      await recordCrashlyticsError(
        e,
        StackTrace.current,
        st,
        reason: 'account deletion',
      );
      setSigningState(signingOut: false, freeze: null);
      final root = rootNavigatorKey.currentContext;
      if (root != null && root.mounted) {
        AppSnackBar.showError(
          root,
          'Could not delete your account. Please try again.',
        );
      }
    }
  }
}
