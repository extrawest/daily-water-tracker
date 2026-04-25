import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc_project_starter/common/widgets/loading_indicator.dart';
import 'package:flutter_bloc_project_starter/features/splash/cubit/splash_cubit.dart';
import 'package:flutter_bloc_project_starter/features/splash/cubit/splash_state.dart';
import 'package:go_router/go_router.dart';

import '../router.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashCubit()..initializeApp(),
      child: BlocListener<SplashCubit, SplashState>(
        listener: (context, state) {
          if (state is SplashNavigateToLogin) {
            context.go(loginRoute);
          } else if (state is SplashNavigateToHome) {
            context.go(homeRoute);
          }
        },
        child: const Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.water_drop,
                  size: 80,
                  color: Colors.blueAccent,
                ),
                SizedBox(height: 24),
                LoadingIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
