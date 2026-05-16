import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/common/router.dart';
import 'package:flutter_bloc_project_starter/common/screens/splash_screen.dart';
import 'package:flutter_bloc_project_starter/common/services/app_bootstrapper.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_loader.dart';
import 'package:flutter_bloc_project_starter/common/widgets/app_snackbar.dart';
import 'package:flutter_bloc_project_starter/common/widgets/delayed_entrance.dart';
import 'package:flutter_bloc_project_starter/features/auth/cubit/login_cubit.dart';
import 'package:flutter_bloc_project_starter/features/auth/cubit/login_state.dart';
import 'package:flutter_bloc_project_starter/features/auth/cubit/signup_cubit.dart';
import 'package:flutter_bloc_project_starter/features/auth/cubit/signup_state.dart';
import 'package:flutter_bloc_project_starter/features/auth/widgets/widgets.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';
import 'package:go_router/go_router.dart';

/// Single auth screen: fixed header, Sign In / Sign Up cards swap in place.
class AuthGatewayScreen extends StatefulWidget {
  const AuthGatewayScreen({super.key, this.initialSignUp = false});

  final bool initialSignUp;

  @override
  State<AuthGatewayScreen> createState() => _AuthGatewayScreenState();
}

class _AuthGatewayScreenState extends State<AuthGatewayScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _loginFormKey = GlobalKey<FormState>();
  final _signUpFormKey = GlobalKey<FormState>();

  late bool _isSignUp;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _isSignUp = widget.initialSignUp;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _goToSignUp() {
    if (_isSignUp) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSignUp = true);
  }

  void _goToSignIn() {
    if (!_isSignUp) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSignUp = false);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => LoginCubit(
            authService: InjectorModule.locator<AuthService>(),
            firestoreService: InjectorModule.locator<FirestoreService>(),
          ),
        ),
        BlocProvider(
          create: (_) => SignUpCubit(
            authService: InjectorModule.locator<AuthService>(),
            firestoreService: InjectorModule.locator<FirestoreService>(),
          ),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<LoginCubit, LoginState>(
            listener: (context, state) {
              if (state is LoginLoading) {
                AppLoader.show(context, message: 'Signing in…');
              } else {
                if (AppLoader.isShowing) AppLoader.hide();
              }

              if (state is LoginSuccess) {
                final pending = InjectorModule.locator<MessagingService>()
                    .consumePendingRoute();
                if ((pending ?? '').trim() == 'account') {
                  context.go(accountRoute);
                } else {
                  context.go(homeRoute);
                }
              } else if (state is LoginFailure) {
                AppSnackBar.showError(context, state.message);
              }
            },
          ),
          BlocListener<SignUpCubit, SignUpState>(
            listener: (context, state) {
              if (state is SignUpLoading) {
                AppLoader.show(context, message: 'Creating account…');
              } else {
                if (AppLoader.isShowing) AppLoader.hide();
              }

              if (state is SignUpSuccess) {
                final pending = InjectorModule.locator<MessagingService>()
                    .consumePendingRoute();
                if ((pending ?? '').trim() == 'account') {
                  context.go(accountRoute);
                } else {
                  context.go(homeRoute);
                }
              } else if (state is SignUpFailure) {
                AppSnackBar.showError(context, state.message);
              }
            },
          ),
        ],
        child: AuthScaffold(
          header: const Column(
            children: [
              Hero(
                tag: splashLoginHeroTag,
                child: Image(
                  image: AssetImage(splashWordmark),
                  width: 360,
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
          child: DelayedEntrance(
            delay: const Duration(milliseconds: 220),
            duration: const Duration(milliseconds: 260),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              clipBehavior: Clip.none,
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  AuthCardSwitcher(
                    showSignUp: _isSignUp,
                    signInBuilder: _buildSignInCard,
                    signUpBuilder: _buildSignUpCard,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSignInCard(BuildContext context) {
    return AuthCard(
      child: Form(
        key: _loginFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildAuthHeader(
              context,
              title: 'Sign In',
              subtitle: 'Please sign in to continue',
            ),
            const SizedBox(height: 18),
            AuthTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.mail_outline),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return 'Email is required.';
                if (!value.contains('@')) return 'Enter a valid email.';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              textInputAction: TextInputAction.done,
              obscureText: !_isPasswordVisible,
              validator: (v) {
                final value = v ?? '';
                if (value.isEmpty) return 'Password is required.';
                return null;
              },
              onFieldSubmitted: (_) => _onSignInPressed(context),
              decoration: _passwordDecoration(
                context,
                label: 'Password',
                visible: _isPasswordVisible,
                onToggleVisibility: () => setState(
                  () => _isPasswordVisible = !_isPasswordVisible,
                ),
              ),
            ),
            const SizedBox(height: 16),
            BlocBuilder<LoginCubit, LoginState>(
              builder: (context, state) {
                return FilledButton(
                  onPressed: () => _onSignInPressed(context),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Sign In',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            const AuthDivider(label: 'or'),
            const SizedBox(height: 14),
            BlocBuilder<LoginCubit, LoginState>(
              builder: (context, state) {
                return _buildSocialButtons(
                  context,
                  onApple: () => context.read<LoginCubit>().signInWithApple(),
                  onGoogle: () => context.read<LoginCubit>().signInWithGoogle(),
                  onFacebook: () =>
                      context.read<LoginCubit>().signInWithFacebook(),
                );
              },
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _goToSignUp,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Don't have an account? ",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const TextSpan(
                      text: 'Sign Up',
                      style: TextStyle(
                        color: brandBlue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignUpCard(BuildContext context) {
    return AuthCard(
      child: Form(
        key: _signUpFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildAuthHeader(
              context,
              title: 'Sign Up',
              subtitle: 'Create an account to continue',
            ),
            const SizedBox(height: 18),
            AuthTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'name@example.com',
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.mail_outline),
              validator: (v) {
                final value = (v ?? '').trim();
                if (value.isEmpty) return 'Email is required.';
                if (!value.contains('@')) return 'Enter a valid email.';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              textInputAction: TextInputAction.next,
              obscureText: !_isPasswordVisible,
              validator: (v) {
                final value = v ?? '';
                if (value.isEmpty) return 'Password is required.';
                if (value.length < 6) return 'At least 6 characters.';
                return null;
              },
              decoration: _passwordDecoration(
                context,
                label: 'Password',
                visible: _isPasswordVisible,
                onToggleVisibility: () => setState(
                  () => _isPasswordVisible = !_isPasswordVisible,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _confirmPasswordController,
              textInputAction: TextInputAction.done,
              obscureText: !_isConfirmPasswordVisible,
              validator: (v) {
                final value = v ?? '';
                if (value.isEmpty) return 'Confirm your password.';
                if (value != _passwordController.text) {
                  return 'Passwords do not match.';
                }
                return null;
              },
              onFieldSubmitted: (_) => _onSignUpPressed(context),
              decoration: _passwordDecoration(
                context,
                label: 'Confirm password',
                visible: _isConfirmPasswordVisible,
                onToggleVisibility: () => setState(
                  () => _isConfirmPasswordVisible = !_isConfirmPasswordVisible,
                ),
              ),
            ),
            const SizedBox(height: 16),
            BlocBuilder<SignUpCubit, SignUpState>(
              builder: (context, state) {
                return FilledButton(
                  onPressed: () => _onSignUpPressed(context),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    'Create account',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            const AuthDivider(label: 'or'),
            const SizedBox(height: 14),
            BlocBuilder<SignUpCubit, SignUpState>(
              builder: (context, state) {
                return _buildSocialButtons(
                  context,
                  onApple: () => context.read<SignUpCubit>().signInWithApple(),
                  onGoogle: () =>
                      context.read<SignUpCubit>().signInWithGoogle(),
                  onFacebook: () =>
                      context.read<SignUpCubit>().signInWithFacebook(),
                );
              },
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _goToSignIn,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Already have an account? ',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const TextSpan(
                      text: 'Sign In',
                      style: TextStyle(
                        color: brandBlue,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthHeader(
    BuildContext context, {
    required String title,
    required String subtitle,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [brandBlue, Color(0xFF76A9C2)],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x3312A0E6),
                blurRadius: 18,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.water_drop, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialButtons(
    BuildContext context, {
    required VoidCallback onApple,
    required VoidCallback onGoogle,
    required VoidCallback onFacebook,
  }) {
    final showApple = defaultTargetPlatform == TargetPlatform.iOS;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showApple) ...[
          SocialAuthButton(brand: SocialBrand.apple, onPressed: onApple),
          const SizedBox(height: 10),
        ],
        SocialAuthButton(brand: SocialBrand.google, onPressed: onGoogle),
        if (flutterFlavor.isDev) ...[
          const SizedBox(height: 10),
          SocialAuthButton(brand: SocialBrand.facebook, onPressed: onFacebook),
        ],
      ],
    );
  }

  InputDecoration _passwordDecoration(
    BuildContext context, {
    required String label,
    required bool visible,
    required VoidCallback onToggleVisibility,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: const Icon(Icons.lock_outline),
      filled: true,
      fillColor: Theme.of(
        context,
      ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: 0.85),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.primary,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.error,
          width: 1.2,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: Theme.of(context).colorScheme.error,
          width: 1.4,
        ),
      ),
      suffixIcon: IconButton(
        onPressed: onToggleVisibility,
        icon: Icon(visible ? Icons.visibility_off : Icons.visibility),
      ),
    );
  }

  void _onSignInPressed(BuildContext context) {
    final isValid = _loginFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    context.read<LoginCubit>().signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  void _onSignUpPressed(BuildContext context) {
    final isValid = _signUpFormKey.currentState?.validate() ?? false;
    if (!isValid) return;

    context.read<SignUpCubit>().signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }
}
