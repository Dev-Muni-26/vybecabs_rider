import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vybecabs_rider/main.dart';


class AppRouter {
  const AppRouter._();

  // Routes
  static const splashScreen = '/';
  static const loginScreen = '/login-screen';
  static const signupScreen = '/signup-screen';
  static const homeScreen = '/home-screen';

  static const findingDriverScreen = '/finding-driver';
  static const trackingScreen = '/tracking';
  static const tripCompletedScreen = '/trip-completed';
  static const historyScreen = '/history';

  static GoRouter buildRouter(AuthBloc authBloc) {
    return GoRouter(
      navigatorKey: GlobalContext.navigatorKey,
      initialLocation: splashScreen,

      refreshListenable: _AuthBlocRefreshStream(
        authBloc.stream,
      ),

      redirect: (context, state) {
        final status = authBloc.state.status;

        final location = state.matchedLocation;

        final isSplash = location == splashScreen;
        final isLogin = location == loginScreen;

        // Still checking authentication
        if (status == AuthStatus.unknown) {
          return isSplash ? null : splashScreen;
        }

        // User not logged in
        if (status == AuthStatus.unauthenticated) {
          return isLogin ? null : loginScreen;
        }

        // User logged in
        if (status == AuthStatus.authenticated) {
          if (isSplash || isLogin) {
            return homeScreen;
          }

          return null;
        }

        return null;
      },

      routes: [
        // Splash
        GoRoute(
          path: splashScreen,
          name: splashScreen,
          builder: (context, state) {
            return const SplashScreen();
          },
        ),

        // Login
        GoRoute(
          path: loginScreen,
          name: loginScreen,
          builder: (context, state) {
            return const LoginScreen();
          },
        ),

        // Signup (uncomment when screen is available)
        /*
        GoRoute(
          path: signupScreen,
          name: signupScreen,
          builder: (context, state) {
            return const SignupScreen();
          },
        ),
        */

        // Home
        GoRoute(
          path: homeScreen,
          name: homeScreen,
          builder: (context, state) {
            return const HomeScreen();
          },
        ),

        // Finding Driver
        GoRoute(
          path: findingDriverScreen,
          name: findingDriverScreen,
          builder: (context, state) {
            return const FindingDriverScreen();
          },
        ),

        // Live Tracking
        GoRoute(
          path: trackingScreen,
          name: trackingScreen,
          builder: (context, state) {
            return const LiveTrackingScreen();
          },
        ),

        // Trip Completed
        GoRoute(
          path: tripCompletedScreen,
          name: tripCompletedScreen,
          builder: (context, state) {
            return const TripCompletedScreen();
          },
        ),

        // Ride History Placeholder
        GoRoute(
          path: historyScreen,
          name: historyScreen,
        builder: (context, state) {
            return const RideHistoryScreen();
          },
        ),
      ],
    );
  }
}

class _AuthBlocRefreshStream extends ChangeNotifier {
  late final StreamSubscription<AuthState> _subscription;

  _AuthBlocRefreshStream(Stream<AuthState> stream) {
    _subscription = stream.listen(
      (_) {
        notifyListeners();
      },
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}