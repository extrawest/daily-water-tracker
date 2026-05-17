import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_bottom_nav_bar.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_loader.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_notification_settings_dialog.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/features/account/cubit/account_cubit.dart';
import 'package:flutter_bloc_project_starter/features/account/cubit/account_state.dart';
import 'package:flutter_bloc_project_starter/features/account/screens/account_screen_delegate.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_app_bar.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_logout_footer.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_logout_ui_freeze.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_menu_section.dart';
import 'package:flutter_bloc_project_starter/features/account/widgets/account_user_info_section.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/local_notifications_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/reminder_scheduler_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/storage_service.dart';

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
                                    AccountScreenDelegate.confirmDeleteAccount(
                                      context,
                                    ),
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
