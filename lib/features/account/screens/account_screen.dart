import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:daily_water_tracker/generated/locale_keys.g.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:daily_water_tracker/common/di/injector_module.dart';
import 'package:daily_water_tracker/common/widgets/app_bottom_nav_bar.dart';
import 'package:daily_water_tracker/common/widgets/app_loader.dart';
import 'package:daily_water_tracker/common/widgets/app_notification_settings_dialog.dart';
import 'package:daily_water_tracker/common/widgets/app_snackbar.dart';
import 'package:daily_water_tracker/features/account/cubit/account_cubit.dart';
import 'package:daily_water_tracker/features/account/cubit/account_state.dart';
import 'package:daily_water_tracker/features/account/screens/account_screen_delegate.dart';
import 'package:daily_water_tracker/features/account/widgets/account_app_bar.dart';
import 'package:daily_water_tracker/features/account/widgets/account_logout_footer.dart';
import 'package:daily_water_tracker/features/account/widgets/account_logout_ui_freeze.dart';
import 'package:daily_water_tracker/features/account/widgets/account_menu_section.dart';
import 'package:daily_water_tracker/features/account/widgets/account_user_info_section.dart';
import 'package:daily_water_tracker/firebase/services/auth_service.dart';
import 'package:daily_water_tracker/firebase/services/firestore_service.dart';
import 'package:daily_water_tracker/firebase/services/local_notifications_service.dart';
import 'package:daily_water_tracker/firebase/services/messaging_service.dart';
import 'package:daily_water_tracker/firebase/services/reminder_scheduler_service.dart';
import 'package:daily_water_tracker/firebase/services/storage_service.dart';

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
        localNotifications: InjectorModule.locator<LocalNotificationsService>(),
      ),
      child: const AccountScreenView(),
    );
  }
}

class AccountScreenView extends StatefulWidget {
  const AccountScreenView({super.key});

  @override
  State<AccountScreenView> createState() => AccountScreenViewState();
}

class AccountScreenViewState extends State<AccountScreenView>
    with WidgetsBindingObserver {
  bool _signingOut = false;
  AccountLogoutUiFreeze? _logoutUiFreeze;
  late final AccountScreenDelegate _delegate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _delegate = AccountScreenDelegate(
      isSigningOut: () => _signingOut,
      setSigningState: ({required signingOut, freeze}) {
        if (!mounted) return;
        setState(() {
          _signingOut = signingOut;
          _logoutUiFreeze = freeze;
        });
      },
    );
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
    return BlocListener<AccountCubit, AccountState>(
      listenWhen: (prev, next) {
        if (prev.feedback != next.feedback &&
            next.feedback != AccountFeedback.none) {
          return true;
        }
        return prev.isPhotoBusy != next.isPhotoBusy;
      },
      listener: (context, state) {
        if (_signingOut) return;

        if (state.isPhotoBusy) {
          AppLoader.show(context, message: LocaleKeys.loader_updating_photo.tr());
          return;
        }

        if (AppLoader.isShowing) AppLoader.hide();

        if (!state.hasFeedback) return;

        final cubit = context.read<AccountCubit>();
        switch (state.feedback) {
          case AccountFeedback.success:
            AppSnackBar.showInfo(
              context,
              title: LocaleKeys.account_success_title.tr(),
              message: state.localizedFeedbackMessage(),
            );
          case AccountFeedback.error:
            AppSnackBar.showError(context, state.localizedFeedbackMessage());
          case AccountFeedback.none:
            break;
        }
        cubit.clearFeedback();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                      const AccountAppBar(),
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
                              AccountUserInfoSection(
                                signingOut: _signingOut,
                                logoutFreeze: _logoutUiFreeze,
                              ),
                              const SizedBox(height: 16),
                              AccountMenuSection(
                                onNotificationsToggle: _onNotificationsToggle,
                                onShareProgress:
                                    AccountScreenDelegate.onShareProgressTap,
                                onComingSoon: AccountScreenDelegate.comingSoon,
                              ),
                              const SizedBox(height: 18),
                              AccountLogoutFooter(
                                onDeletePressed: () =>
                                    _delegate.deleteAccount(context),
                                onLogOutPressed: () =>
                                    _delegate.logOut(context),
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
}
