import 'package:flutter/material.dart';
import 'package:flutter_bloc_project_starter/common/screens/open_source_licenses_screen.dart';
import 'package:flutter_bloc_project_starter/common/screens/splash_screen.dart';
import 'package:flutter_bloc_project_starter/features/app_update/screens/app_update_required_screen.dart';
import 'package:flutter_bloc_project_starter/features/auth/screens/login_screen.dart';
import 'package:flutter_bloc_project_starter/features/auth/screens/sign_up_screen.dart';
import 'package:flutter_bloc_project_starter/features/posts/posts.dart';
import 'package:go_router/go_router.dart';

import 'screens/screens.dart';
import 'widgets/page_widget.dart';

/* * * * * * * * * * * *
*
* /home
* /pages
*     /pages/1
*     /pages/2
*     ...
*     /pages/test
*
* * * * * * * * * * * */
const String homeRoute = '/';
const String splashRoute = '/splash';
const String loginRoute = '/login';
const String signUpRoute = '/signup';
const String pagesRoute = '/pages';
const String postsRoute = '/posts';
const String pagesDynamicRoute = ':id';
const String firstPageRoute = '/pages/1';
const String openSourceLicensesPageRoute = '/open-source-licenses';
const String appUpdateRequiredRoute = '/app-update-required-route';

final goRouter = GoRouter(
  initialLocation: splashRoute,
  errorBuilder: (context, state) => ErrorScreen(state.error),
  routes: [
    GoRoute(
      path: homeRoute,
      pageBuilder: (context, state) => _TransitionPage(
        key: state.pageKey,
        child: const HomeScreen(),
      ),
    ),
    GoRoute(
      path: splashRoute,
      pageBuilder: (context, state) => _TransitionPage(
        key: state.pageKey,
        child: const SplashScreen(),
      ),
    ),
    GoRoute(
      path: loginRoute,
      pageBuilder: (context, state) => _TransitionPage(
        key: state.pageKey,
        child: const LoginScreen(),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
      ),
    ),
    GoRoute(
      path: signUpRoute,
      pageBuilder: (context, state) => _TransitionPage(
        key: state.pageKey,
        child: const SignUpScreen(),
      ),
    ),
    GoRoute(
      path: postsRoute,
      pageBuilder: (context, state) => _TransitionPage(
        key: state.pageKey,
        child: const PostsScreen(),
      ),
      routes: <RouteBase>[
        GoRoute(
          path: pagesDynamicRoute,
          // builder: (BuildContext context, GoRouterState state) {
          //   return const PageWidget();
          // },
          pageBuilder: (context, state) => _TransitionPage(
            key: state.pageKey,
            child: const PageWidget(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: pagesRoute,
      pageBuilder: (context, state) => _TransitionPage(
        key: state.pageKey,
        child: const PagesListScreen(),
      ),
      routes: <RouteBase>[
        GoRoute(
          path: pagesDynamicRoute,
          // builder: (BuildContext context, GoRouterState state) {
          //   return const PageWidget();
          // },
          pageBuilder: (context, state) => _TransitionPage(
            key: state.pageKey,
            child: const PageWidget(),
          ),
        ),
      ],
    ),
    GoRoute(
      path: openSourceLicensesPageRoute,
      pageBuilder: (context, state) => _TransitionPage(
        key: state.pageKey,
        child: const OpenSourceLicensesScreen(),
      ),
    ),
    GoRoute(
      path: appUpdateRequiredRoute,
      pageBuilder: (context, state) => _TransitionPage(
        key: state.pageKey,
        child: const AppUpdateRequiredScreen(),
      ),
    ),
  ],
);

class _TransitionPage extends CustomTransitionPage<dynamic> {
  _TransitionPage({
    super.key,
    required super.child,
    this.duration = const Duration(milliseconds: 300),
    this.curve = Curves.easeOut,
  })
      : super(
          transitionDuration: duration,
          reverseTransitionDuration: duration,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(parent: animation, curve: curve);
            return FadeTransition(opacity: curved, child: child);
          },
          // create your own or use an existing one
          // ScaleTransition(scale: animation, child: child),
        );

  final Duration duration;
  final Curve curve;
}
