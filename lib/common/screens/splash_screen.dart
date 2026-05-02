import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/assets.dart';
import 'package:flutter_bloc_project_starter/common/di/injector_module.dart';
import 'package:flutter_bloc_project_starter/features/splash/cubit/splash_cubit.dart';
import 'package:flutter_bloc_project_starter/features/splash/cubit/splash_state.dart';
import 'package:flutter_bloc_project_starter/features/theme/theme_info.dart';
import 'package:flutter_bloc_project_starter/firebase/services/firestore_service.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:go_router/go_router.dart';

import '../router.dart';

const splashLoginHeroTag = 'splashLoginHeroTag';
// Match native LaunchScreen placement
const _wordmarkVerticalBias = 0.40;
const _fadeBackgroundDuration = Duration(milliseconds: 220);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showLaunchBackground = Platform.isIOS;
  bool _navigating = false;

  Future<void> _navigateAfterBackgroundFade(VoidCallback navigate) async {
    if (_navigating) return;
    _navigating = true;

    FlutterNativeSplash.remove();
    if (!Platform.isIOS) {
      if (mounted) navigate();
      return;
    }

    if (mounted) setState(() => _showLaunchBackground = false);
    await Future<void>.delayed(_fadeBackgroundDuration);

    if (mounted) navigate();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashCubit(
        firestoreService: InjectorModule.locator<FirestoreService>(),
      )..initializeApp(),
      child: BlocListener<SplashCubit, SplashState>(
        listener: (context, state) {
          if (state is SplashNavigateToLogin) {
            _navigateAfterBackgroundFade(() => context.pushReplacement(loginRoute));
          } else if (state is SplashNavigateToHome) {
            _navigateAfterBackgroundFade(() => context.go(homeRoute));
          }
        },
        child: Scaffold(
          backgroundColor: appBackground,
          body: Stack(
            fit: StackFit.expand,
            children: [
              if (Platform.isIOS)
                AnimatedOpacity(
                  opacity: _showLaunchBackground ? 1 : 0,
                  duration: _fadeBackgroundDuration,
                  curve: Curves.easeOut,
                  child: const Image(
                    image: AssetImage(splashLaunchBackground),
                    fit: BoxFit.cover,
                  ),
                ),
              SafeArea(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Align(
                      alignment: const Alignment(0, _wordmarkVerticalBias),
                      child: Platform.isIOS
                          ? const Hero(
                              tag: splashLoginHeroTag,
                              child: Image(
                                image: AssetImage(splashWordmark),
                                fit: BoxFit.contain,
                              ),
                            )
                          : const Image(
                              image: AssetImage(splashWordmark),
                              fit: BoxFit.contain,
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
