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
import 'package:flutter_bloc_project_starter/features/auth/cubit/signup_cubit.dart';
import 'package:flutter_bloc_project_starter/features/auth/cubit/signup_state.dart';
import 'package:flutter_bloc_project_starter/features/auth/widgets/widgets.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';
import 'package:flutter_bloc_project_starter/firebase/services/auth_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_bloc_project_starter/firebase/services/messaging_service.dart';
import 'package:go_router/go_router.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignUpCubit(
        authService: InjectorModule.locator<AuthService>(),
        firestoreService: InjectorModule.locator<FirestoreService>(),
      ),
      child: BlocListener<SignUpCubit, SignUpState>(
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
              child: AuthCard(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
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
                            child: const Icon(
                              Icons.water_drop,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Sign Up',
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Create an account to continue',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.65),
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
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
                          if (!value.contains('@'))
                            return 'Enter a valid email.';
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
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          filled: true,
                          fillColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.55),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: 0.85),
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
                            onPressed: () => setState(
                              () => _isPasswordVisible = !_isPasswordVisible,
                            ),
                            icon: Icon(
                              _isPasswordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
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
                          if (value != _passwordController.text)
                            return 'Passwords do not match.';
                          return null;
                        },
                        onFieldSubmitted: (_) => _onSignUpPressed(context),
                        decoration: InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          filled: true,
                          fillColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.55),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outlineVariant
                                  .withValues(alpha: 0.85),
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
                            onPressed: () => setState(
                              () => _isConfirmPasswordVisible =
                                  !_isConfirmPasswordVisible,
                            ),
                            icon: Icon(
                              _isConfirmPasswordVisible
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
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
                          final showApple =
                              defaultTargetPlatform == TargetPlatform.iOS;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (showApple) ...[
                                SocialAuthButton(
                                  brand: SocialBrand.apple,
                                  onPressed: () => context
                                      .read<SignUpCubit>()
                                      .signInWithApple(),
                                ),
                                const SizedBox(height: 10),
                              ],
                              SocialAuthButton(
                                brand: SocialBrand.google,
                                onPressed: () => context
                                    .read<SignUpCubit>()
                                    .signInWithGoogle(),
                              ),
                              if (flutterFlavor.isDev) ...[
                                const SizedBox(height: 10),
                                SocialAuthButton(
                                  brand: SocialBrand.facebook,
                                  onPressed: () => context
                                      .read<SignUpCubit>()
                                      .signInWithFacebook(),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 6),
                      TextButton(
                        onPressed: () => context.go(loginRoute),
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Already have an account? ',
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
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
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSignUpPressed(BuildContext context) {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    context.read<SignUpCubit>().signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }
}
