import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:base_app/features/home/presentation/home_page.dart';
import 'package:base_app/features/splash/presentation/splash_page.dart';

/// Application routes
class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
}

/// GoRouter provider
final routerProvider = Provider<GoRouter>(
  (ref) {
    return GoRouter(
      initialLocation: AppRoutes.splash,
      debugLogDiagnostics: true,
      redirect: (BuildContext context, GoRouterState state) {
        final isOnSplashPage = state.matchedLocation == AppRoutes.splash;

        // Navigate from splash to home after initialization
        if (isOnSplashPage) {
          return AppRoutes.home;
        }

        return null; // No redirect needed
      },
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          name: 'splash',
          builder: (BuildContext context, GoRouterState state) {
            return const SplashPage();
          },
        ),
        GoRoute(
          path: AppRoutes.home,
          name: 'home',
          builder: (BuildContext context, GoRouterState state) {
            return const HomePage();
          },
        ),
      ],
      errorBuilder: (BuildContext context, GoRouterState state) {
        return Scaffold(
          body: Center(
            child: Text('Page not found: ${state.uri}'),
          ),
        );
      },
    );
  },
);
